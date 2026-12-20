import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../ui/borrowbox_ui.dart';
import '../home/home_screen.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.firebaseReady, this.startupError});
  final bool firebaseReady;
  final String? startupError;

  @override
  // Chooses the screen based on Firebase setup and signed-in account state.
  Widget build(BuildContext context) {
    if (!firebaseReady) return _FirebaseSetupScreen(error: startupError);
    return StreamBuilder<User?>(
      stream: AuthService.instance.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScreen();
        }
        final user = snapshot.data;
        if (user == null) return const LoginScreen();
        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .snapshots(),
          builder: (context, profile) {
            if (profile.hasError) {
              return _AccountMessage(
                title: 'Could not verify account access',
                message:
                    'Check your connection and Firestore rules, then try again.',
                onSignOut: AuthService.instance.signOut,
              );
            }
            if (!profile.hasData || !profile.data!.exists) {
              return const _LoadingScreen();
            }
            if (profile.data!.data()?['isDisabled'] == true) {
              return _AccountMessage(
                title: 'BorrowBox access is suspended',
                message:
                    'Contact a BorrowBox administrator if you think this is a mistake.',
                onSignOut: AuthService.instance.signOut,
              );
            }
            return const HomeScreen();
          },
        );
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();
  @override
  // Shows a branded loading screen while authentication state is checked.
  Widget build(BuildContext context) => const ColorfulBackdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppLogo(size: 64),
                SizedBox(height: 18),
                SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(strokeWidth: 2.6),
                ),
              ],
            ),
          ),
        ),
      );
}

class _AccountMessage extends StatelessWidget {
  const _AccountMessage(
      {required this.title, required this.message, required this.onSignOut});
  final String title;
  final String message;
  final Future<void> Function() onSignOut;
  @override
  // Shows an account status message with an option to sign out.
  Widget build(BuildContext context) => ColorfulBackdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: SoftPanel(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFEAE3),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.admin_panel_settings_outlined,
                        size: 32, color: BorrowBoxUi.secondary),
                  ),
                  const SizedBox(height: 18),
                  Text(title,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 10),
                  Text(message,
                      style: const TextStyle(
                          color: BorrowBoxUi.muted, height: 1.4),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  GradientButton(onPressed: onSignOut, label: 'Sign out'),
                ]),
              ),
            ),
          ),
        ),
      ),
      );
}

class _FirebaseSetupScreen extends StatelessWidget {
  const _FirebaseSetupScreen({this.error});
  final String? error;
  @override
  // Explains Firebase startup problems and displays any available error.
  Widget build(BuildContext context) => ColorfulBackdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: SoftPanel(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      color: BorrowBoxUi.mint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.cloud_off_rounded,
                        size: 32, color: BorrowBoxUi.primary),
                  ),
                  const SizedBox(height: 18),
                  Text('Connect your Firebase project',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 10),
                  const Text(
                      'Run the Firebase setup steps in README.md, then launch the app again.',
                      style: TextStyle(color: BorrowBoxUi.muted, height: 1.4),
                      textAlign: TextAlign.center),
                  if (error != null) ...[
                    const SizedBox(height: 12),
                    Text(error!,
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center)
                  ],
                ]),
              ),
            ),
          ),
        ),
      ),
      );
}
