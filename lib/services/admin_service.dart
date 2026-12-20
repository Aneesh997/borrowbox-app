import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminService {
  AdminService._();
  static final instance = AdminService._();
  final _db = FirebaseFirestore.instance;

  // Checks the signed-in user's Firebase admin claim.
  Future<bool> currentUserIsAdmin({bool forceRefresh = false}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    final token = await user.getIdTokenResult(forceRefresh);
    return token.claims?['admin'] == true;
  }

  // Suspends or restores a user and records the admin action.
  Future<void> setUserDisabled(String uid, bool disabled) async {
    final actorUid = FirebaseAuth.instance.currentUser!.uid;
    if (uid == actorUid)
      throw Exception('You cannot suspend your own admin session.');
    final batch = _db.batch();
    batch.update(_db.collection('users').doc(uid), {
      'isDisabled': disabled,
      'moderationUpdatedAt': FieldValue.serverTimestamp(),
    });
    final audit = _db.collection('admin_audit_logs').doc();
    batch.set(audit, {
      'actorUid': actorUid,
      'action': disabled ? 'suspend_user' : 'restore_user',
      'targetUid': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  // Removes a listing when it has no active borrowing and logs the action.
  Future<void> removeListing(String itemId) async {
    final requests = await _db
        .collection('borrow_requests')
        .where('itemId', isEqualTo: itemId)
        .get();
    final active = requests.docs
        .where((doc) => ['Approved', 'Active'].contains(doc.data()['status']));
    if (active.isNotEmpty) {
      throw Exception(
          'This listing has an approved or active borrowing. Resolve it before removal.');
    }
    final batch = _db.batch();
    for (final request in requests.docs) {
      if (request.data()['status'] == 'Pending') {
        batch.update(request.reference, {
          'status': 'Rejected',
          'updatedAt': FieldValue.serverTimestamp(),
          'adminModerated': true,
        });
      }
    }
    batch.delete(_db.collection('items').doc(itemId));
    final audit = _db.collection('admin_audit_logs').doc();
    batch.set(audit, {
      'actorUid': FirebaseAuth.instance.currentUser!.uid,
      'action': 'remove_listing',
      'targetUid': itemId,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }
}
