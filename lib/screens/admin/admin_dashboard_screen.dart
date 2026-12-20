import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/admin_service.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 4,
        child: Scaffold(
          appBar: AppBar(
            title: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                      color: const Color(0xFFE9E4FF),
                      borderRadius: BorderRadius.circular(11)),
                  child: const Icon(Icons.admin_panel_settings_outlined,
                      size: 19, color: Color(0xFF6956E8))),
              const SizedBox(width: 10),
              const Text('Admin controls'),
            ]),
            actions: [
              IconButton(
                tooltip: 'Sign out',
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                  if (context.mounted)
                    Navigator.of(context).popUntil((route) => route.isFirst);
                },
                icon: const Icon(Icons.logout),
              ),
            ],
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(54),
              child: Padding(
                padding: EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                      color: Color(0xFFEAEFFB),
                      borderRadius: BorderRadius.all(Radius.circular(16))),
                  child: TabBar(
                    isScrollable: true,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.all(Radius.circular(13))),
                    dividerColor: Colors.transparent,
                    tabs: [
                      Tab(
                          icon: Icon(Icons.inventory_2_outlined),
                          text: 'Listings'),
                      Tab(icon: Icon(Icons.people_outline), text: 'Users'),
                      Tab(
                          icon: Icon(Icons.handshake_outlined),
                          text: 'Requests'),
                      Tab(icon: Icon(Icons.history), text: 'Audit log'),
                    ],
                  ),
                ),
              ),
            ),
          ),
          body: const TabBarView(children: [
            _ListingsTab(),
            _UsersTab(),
            _RequestsTab(),
            _AuditTab(),
          ]),
        ),
      );
}

class _ListingsTab extends StatelessWidget {
  const _ListingsTab();
  @override
  Widget build(BuildContext context) => _AdminStreamList(
        stream: FirebaseFirestore.instance.collection('items').snapshots(),
        emptyText: 'No listings to moderate.',
        itemBuilder: (doc) {
          final data = doc.data();
          return ListTile(
            leading:
                const CircleAvatar(child: Icon(Icons.inventory_2_outlined)),
            title: Text(data['name'] ?? 'Unnamed item'),
            subtitle: Text(
                '${data['ownerName'] ?? data['ownerId'] ?? 'Unknown owner'} • ${data['available'] == true ? 'Available' : 'Unavailable'}'),
            trailing: IconButton(
              tooltip: 'Remove listing',
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _confirmRemoveListing(
                  context, doc.id, data['name'] ?? 'this listing'),
            ),
          );
        },
      );

  Future<void> _confirmRemoveListing(
      BuildContext context, String id, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove listing?'),
        content: Text('Remove “$name” from BorrowBox?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Remove')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await AdminService.instance.removeListing(id);
    } catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }
}

class _UsersTab extends StatelessWidget {
  const _UsersTab();
  @override
  Widget build(BuildContext context) => _AdminStreamList(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        emptyText: 'No registered users.',
        itemBuilder: (doc) {
          final data = doc.data();
          final disabled = data['isDisabled'] == true;
          return ListTile(
            leading: CircleAvatar(
                child: Text(
                    ((data['fullName'] ?? '?').toString().characters.first)
                        .toUpperCase())),
            title: Text(data['fullName'] ?? 'BorrowBox user'),
            subtitle: Text(
                '${data['email'] ?? doc.id}\n${disabled ? 'App access suspended' : 'Active'} • UID: ${doc.id}'),
            isThreeLine: true,
            trailing: PopupMenuButton<String>(
              tooltip: 'User controls',
              onSelected: (action) =>
                  _runUserAction(context, doc.id, data, action),
              itemBuilder: (_) => [
                PopupMenuItem(
                    value: disabled ? 'enable' : 'disable',
                    enabled: doc.id != FirebaseAuth.instance.currentUser?.uid,
                    child: Text(disabled
                        ? 'Restore app access'
                        : 'Suspend app access')),
              ],
            ),
          );
        },
      );

  Future<void> _runUserAction(BuildContext context, String uid,
      Map<String, dynamic> data, String action) async {
    try {
      await AdminService.instance.setUserDisabled(uid, action == 'disable');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User access updated.')));
      }
    } catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }
}

class _RequestsTab extends StatelessWidget {
  const _RequestsTab();
  @override
  Widget build(BuildContext context) => _AdminStreamList(
        stream: FirebaseFirestore.instance
            .collection('borrow_requests')
            .snapshots(),
        emptyText: 'No borrowing requests.',
        itemBuilder: (doc) {
          final data = doc.data();
          return ListTile(
            leading: const CircleAvatar(child: Icon(Icons.handshake_outlined)),
            title: Text(data['itemName'] ?? 'Item'),
            subtitle: Text(
                'Borrower: ${data['borrowerName'] ?? data['borrowerId']} • Owner: ${data['ownerName'] ?? data['ownerId']}'),
            trailing: Chip(label: Text(data['status'] ?? 'Unknown')),
          );
        },
      );
}

class _AuditTab extends StatelessWidget {
  const _AuditTab();
  @override
  Widget build(BuildContext context) => _AdminStreamList(
        stream: FirebaseFirestore.instance
            .collection('admin_audit_logs')
            .snapshots(),
        emptyText: 'Admin actions will be recorded here.',
        itemBuilder: (doc) {
          final data = doc.data();
          final time = data['createdAt'] is Timestamp
              ? (data['createdAt'] as Timestamp).toDate().toLocal().toString()
              : 'Just now';
          return ListTile(
            leading: const Icon(Icons.history),
            title: Text((data['action'] ?? 'admin_action')
                .toString()
                .replaceAll('_', ' ')),
            subtitle: Text('Target: ${data['targetUid'] ?? '—'} • $time'),
          );
        },
      );
}

class _AdminStreamList extends StatelessWidget {
  const _AdminStreamList(
      {required this.stream,
      required this.itemBuilder,
      required this.emptyText});
  final Stream<QuerySnapshot<Map<String, dynamic>>> stream;
  final Widget Function(QueryDocumentSnapshot<Map<String, dynamic>>)
      itemBuilder;
  final String emptyText;
  @override
  Widget build(BuildContext context) =>
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return Center(
                child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                        'Could not load admin data. Check that rules and Functions are deployed.\n${snapshot.error}',
                        textAlign: TextAlign.center)));
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          if (snapshot.data!.docs.isEmpty)
            return Center(child: Text(emptyText));
          final docs = snapshot.data!.docs;
          return ListView.separated(
              itemCount: docs.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, index) => itemBuilder(docs[index]));
        },
      );
}

void _showError(BuildContext context, Object error) {
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(error.toString())));
}
