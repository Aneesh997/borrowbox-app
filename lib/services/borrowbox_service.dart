import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BorrowBoxService {
  BorrowBoxService._();
  static final instance = BorrowBoxService._();
  final _db = FirebaseFirestore.instance;
  // Returns the signed-in user's ID for Firestore ownership checks.
  String get uid => FirebaseAuth.instance.currentUser!.uid;

  // Streams available listings, optionally filtered by category or owner.
  Stream<QuerySnapshot<Map<String, dynamic>>> watchItems(
      {String? category, String? search, String? ownerId}) {
    Query<Map<String, dynamic>> query =
        _db.collection('items').where('available', isEqualTo: true);
    if (category != null) query = query.where('category', isEqualTo: category);
    if (ownerId != null)
      query = _db.collection('items').where('ownerId', isEqualTo: ownerId);
    return query.snapshots();
  }

  // Creates or updates a listing in the Firestore items collection.
  Future<void> saveItem(
      {String? id,
      required String name,
      required String category,
      required String description,
      required String condition,
      required String community,
      required bool available}) async {
    final user = FirebaseAuth.instance.currentUser!;
    final userDoc = await _db.collection('users').doc(uid).get();
    final payload = <String, dynamic>{
      'name': name.trim(),
      'nameLower': name.trim().toLowerCase(),
      'category': category,
      'description': description.trim(),
      'condition': condition,
      'community': community.trim(),
      'available': available,
      'ownerId': uid,
      'ownerName':
          userDoc.data()?['fullName'] ?? user.displayName ?? 'BorrowBox user',
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (id == null) {
      payload['bookingRevision'] = 0;
      payload['createdAt'] = FieldValue.serverTimestamp();
      await _db.collection('items').add(payload);
    } else {
      await _db.collection('items').doc(id).update(payload);
    }
  }

  // Deletes a listing only when it has no unresolved borrowing requests.
  Future<void> deleteItem(String id) async {
    final pending = await _db
        .collection('borrow_requests')
        .where('itemId', isEqualTo: id)
        .where('ownerId', isEqualTo: uid)
        .where('status', whereIn: ['Pending', 'Approved', 'Active'])
        .limit(1)
        .get();
    if (pending.docs.isNotEmpty) {
      throw Exception(
          'Resolve the item’s borrowing requests before deleting this listing.');
    }
    await _db.collection('items').doc(id).delete();
  }

  // Creates a pending request to borrow an item for selected dates.
  Future<void> requestItem(
      {required String itemId,
      required Map<String, dynamic> item,
      required DateTime start,
      required DateTime end,
      required String message}) async {
    if (item['ownerId'] == uid)
      throw Exception('You cannot request your own item.');
    if (!end.isAfter(start))
      throw Exception('Return date must be after the start date.');
    await _db.collection('borrow_requests').add({
      'itemId': itemId,
      'itemName': item['name'],
      'ownerId': item['ownerId'],
      'borrowerId': uid,
      'borrowerName':
          FirebaseAuth.instance.currentUser?.displayName ?? 'Borrower',
      'ownerName': item['ownerName'] ?? 'Owner',
      'startAt': Timestamp.fromDate(start),
      'returnAt': Timestamp.fromDate(end),
      'message': message.trim(),
      'status': 'Pending',
      'createdAt': FieldValue.serverTimestamp(),
      'ownerHandoverConfirmed': false,
      'borrowerHandoverConfirmed': false,
      'ownerReturnConfirmed': false,
      'borrowerReturnConfirmed': false,
    });
  }

  // Approves or rejects a request while checking for date conflicts.
  Future<void> decideRequest(String requestId, {required bool approve}) async {
    final ref = _db.collection('borrow_requests').doc(requestId);
    await _db.runTransaction((transaction) async {
      final request = await transaction.get(ref);
      if (!request.exists) throw Exception('Request no longer exists.');
      final data = request.data()!;
      if (data['ownerId'] != uid)
        throw Exception('Only the owner can decide this request.');
      if (data['status'] != 'Pending')
        throw Exception('This request has already been handled.');
      DocumentSnapshot<Map<String, dynamic>>? lockedItem;
      if (approve) {
        final itemRef = _db.collection('items').doc(data['itemId'] as String);
        final itemSnapshot = await transaction.get(itemRef);
        lockedItem = itemSnapshot;
        if (!itemSnapshot.exists || itemSnapshot.data()?['ownerId'] != uid) {
          throw Exception('The listing is no longer available.');
        }
        final conflicts = await _db
            .collection('borrow_requests')
            .where('itemId', isEqualTo: data['itemId'])
            .where('ownerId', isEqualTo: uid)
            .where('status', whereIn: ['Approved', 'Active']).get();
        final start = (data['startAt'] as Timestamp).toDate();
        final end = (data['returnAt'] as Timestamp).toDate();
        for (final conflict in conflicts.docs) {
          final other = conflict.data();
          final otherStart = (other['startAt'] as Timestamp).toDate();
          final otherEnd = (other['returnAt'] as Timestamp).toDate();
          if (start.isBefore(otherEnd) && otherStart.isBefore(end))
            throw Exception(
                'This item is already approved for overlapping dates.');
        }
      }
      transaction.update(ref, {
        'status': approve ? 'Approved' : 'Rejected',
        'updatedAt': FieldValue.serverTimestamp()
      });
      if (approve) {
        final itemRef = _db.collection('items').doc(data['itemId'] as String);
        final revision = (lockedItem?.data()?['bookingRevision'] as int?) ?? 0;
        transaction.update(itemRef, {'bookingRevision': revision + 1});
      }
    });
  }

  // Records a participant's handover confirmation and activates the loan.
  Future<void> confirmHandover(
      String requestId, Map<String, dynamic> data) async {
    final isOwner = data['ownerId'] == uid;
    final key =
        isOwner ? 'ownerHandoverConfirmed' : 'borrowerHandoverConfirmed';
    if (!isOwner && data['borrowerId'] != uid)
      throw Exception('Not a transaction participant.');
    final ref = _db.collection('borrow_requests').doc(requestId);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final current = snap.data()!;
      if (current['status'] != 'Approved')
        throw Exception('This request is not approved.');
      final both = current[isOwner
              ? 'borrowerHandoverConfirmed'
              : 'ownerHandoverConfirmed'] ==
          true;
      tx.update(ref, {
        key: true,
        if (both) 'status': 'Active',
        'updatedAt': FieldValue.serverTimestamp()
      });
      if (both)
        tx.update(_db.collection('items').doc(current['itemId'] as String),
            {'available': false, 'activeRequestId': requestId});
    });
  }

  // Records a return confirmation and closes the loan after both confirm.
  Future<void> confirmReturn(
      String requestId, Map<String, dynamic> data) async {
    final isOwner = data['ownerId'] == uid;
    if (!isOwner && data['borrowerId'] != uid)
      throw Exception('Not a transaction participant.');
    final key = isOwner ? 'ownerReturnConfirmed' : 'borrowerReturnConfirmed';
    final ref = _db.collection('borrow_requests').doc(requestId);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final current = snap.data()!;
      if (current['status'] != 'Active')
        throw Exception('This borrowing is not active.');
      final both = current[
              isOwner ? 'borrowerReturnConfirmed' : 'ownerReturnConfirmed'] ==
          true;
      tx.update(ref, {
        key: true,
        if (both) 'status': 'Returned',
        'updatedAt': FieldValue.serverTimestamp()
      });
      if (both)
        tx.update(_db.collection('items').doc(current['itemId'] as String),
            {'available': true, 'activeRequestId': FieldValue.delete()});
    });
  }
}
