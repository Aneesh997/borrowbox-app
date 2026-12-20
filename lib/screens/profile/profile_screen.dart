import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../services/auth_service.dart';
import '../../services/borrowbox_service.dart';
import '../../ui/borrowbox_ui.dart';
import '../admin/admin_dashboard_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  // Builds the user's profile, account details, and profile actions.
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser!;
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots(),
        builder: (context, s) {
          if (s.hasError) {
            return Center(child: Text('Could not load profile: ${s.error}'));
          }
          if (!s.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = s.data!.data() ?? {};
          final fullName =
              (data['fullName'] ?? user.displayName ?? 'BorrowBox member')
                  .toString();
          final email = (data['email'] ?? user.email ?? '').toString();
          final community = (data['community'] ?? 'Not set').toString();
          final initial =
              fullName.isNotEmpty ? fullName.characters.first.toUpperCase() : 'U';

          return ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
              children: [
                FadeSlideIn(
                  child: SoftPanel(
                    gradient: BorrowBoxUi.heroGradient,
                    borderColor: Colors.transparent,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.22),
                            border: Border.all(
                                color: Colors.white.withValues(alpha: 0.5),
                                width: 2.5),
                          ),
                          child: Center(
                            child: Text(
                              initial,
                              style: const TextStyle(
                                fontSize: 32,
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          fullName,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          email,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFE0FBF1),
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.location_on_rounded,
                                  color: Colors.white, size: 15),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  community,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FadeSlideIn(
                  delay: 70,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final cardWidth = (constraints.maxWidth - 10) / 2;
                      return Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          SizedBox(
                            width: cardWidth,
                            child: _StatTile(
                              icon: Icons.star_rounded,
                              label: 'Average rating',
                              value: '${data['averageRating'] ?? 0} / 5',
                              bg: const Color(0xFFFEF3C7),
                              fg: const Color(0xFFD97706),
                            ),
                          ),
                          SizedBox(
                            width: cardWidth,
                            child: _StatTile(
                              icon: Icons.verified_user_rounded,
                              label: 'Reliability',
                              value: '${data['reliabilityScore'] ?? 100} / 100',
                              bg: const Color(0xFFDDF6EC),
                              fg: BorrowBoxUi.primary,
                            ),
                          ),
                          SizedBox(
                            width: cardWidth,
                            child: _StatTile(
                              icon: Icons.volunteer_activism_rounded,
                              label: 'Shared items',
                              value:
                                  '${data['successfulLendingTransactions'] ?? 0}',
                              bg: const Color(0xFFFFEAE3),
                              fg: BorrowBoxUi.secondary,
                            ),
                          ),
                          SizedBox(
                            width: cardWidth,
                            child: _StatTile(
                              icon: Icons.location_city_rounded,
                              label: 'Community',
                              value: community,
                              bg: const Color(0xFFE0F2FE),
                              fg: const Color(0xFF0284C7),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                FadeSlideIn(
                  delay: 120,
                  child: GradientButton(
                    onPressed: () => _edit(context, data),
                    icon: Icons.edit_outlined,
                    label: 'Edit profile',
                  ),
                ),
                FutureBuilder<bool>(
                    future: AdminService.instance.currentUserIsAdmin(),
                    builder: (context, adminSnapshot) {
                      if (adminSnapshot.data == true) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: BorrowBoxUi.tertiary,
                              side: const BorderSide(color: Color(0xFFC9C0FB)),
                            ),
                            onPressed: () => Navigator.push(context,
                                borrowBoxRoute(const AdminDashboardScreen())),
                            icon:
                                const Icon(Icons.admin_panel_settings_outlined),
                            label: const Text('Open admin controls'),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    }),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFC83A32),
                      side: const BorderSide(color: Color(0xFFF3C4C1)),
                    ),
                    onPressed: () => AuthService.instance.signOut(),
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Sign out')),
              ]);
        });
  }

  // Opens an edit form and saves profile changes to the user's account.
  Future<void> _edit(BuildContext context, Map<String, dynamic> data) async {
    final name = TextEditingController(text: data['fullName'] ?? '');
    final community = TextEditingController(text: data['community'] ?? '');
    final phone = TextEditingController(text: data['phoneNumber'] ?? '');
    final form = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
                title: const Text('Edit profile',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                content: Form(
                    key: form,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      TextFormField(
                          controller: name,
                          decoration:
                              const InputDecoration(labelText: 'Full name'),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Enter your name'
                              : null),
                      const SizedBox(height: 12),
                      TextFormField(
                          controller: community,
                          decoration:
                              const InputDecoration(labelText: 'Community')),
                      const SizedBox(height: 12),
                      TextFormField(
                          controller: phone,
                          decoration: const InputDecoration(
                              labelText: 'Phone (optional)', hintText: '+1…')),
                    ])),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () =>
                          Navigator.pop(c, form.currentState!.validate()),
                      child: const Text('Save')),
                ]));
    if (ok == true) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(BorrowBoxService.instance.uid)
            .update({
          'fullName': name.text.trim(),
          'community': community.text.trim(),
          'phoneNumber': phone.text.trim()
        });
        await AuthService.instance.currentUser!
            .updateDisplayName(name.text.trim());
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(e.toString())));
        }
      }
    }
    name.dispose();
    community.dispose();
    phone.dispose();
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.bg,
    required this.fg,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color bg;
  final Color fg;

  @override
  // Builds a reusable row displaying one profile statistic.
  Widget build(BuildContext context) => SoftPanel(
        padding: const EdgeInsets.all(14),
        borderColor: bg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: fg, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: BorrowBoxUi.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: BorrowBoxUi.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
}
