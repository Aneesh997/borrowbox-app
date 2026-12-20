import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/admin_service.dart';
import 'admin_dashboard_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});
  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _obscure = true;

  @override
  // Releases the admin login text controllers when this screen closes.
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // Signs in the admin and opens the dashboard after checking access.
  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text,
      );
      final allowed =
          await AdminService.instance.currentUserIsAdmin(forceRefresh: true);
      if (!allowed) {
        await FirebaseAuth.instance.signOut();
        throw Exception('This account does not have administrator access.');
      }
      if (mounted) {
        await Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
        );
      }
    } catch (error) {
      if (mounted) {
        final message = error is FirebaseAuthException
            ? error.message ?? error.code
            : error.toString().replaceFirst('Exception: ', '');
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  // Builds the administrator sign-in screen.
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Administrator sign in')),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(Icons.admin_panel_settings_outlined,
                          size: 64, color: Color(0xFF267A68)),
                      const SizedBox(height: 18),
                      Text('BorrowBox Admin',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center),
                      const SizedBox(height: 24),
                      TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                              labelText: 'Admin email',
                              prefixIcon: Icon(Icons.mail_outline)),
                          validator: (v) => v == null || !v.contains('@')
                              ? 'Enter a valid email'
                              : null),
                      const SizedBox(height: 12),
                      TextFormField(
                          controller: _password,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                  onPressed: () =>
                                      setState(() => _obscure = !_obscure),
                                  icon: Icon(_obscure
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined))),
                          validator: (v) => v == null || v.isEmpty
                              ? 'Enter your password'
                              : null),
                      const SizedBox(height: 22),
                      FilledButton.icon(
                          onPressed: _busy ? null : _signIn,
                          icon: const Icon(Icons.login),
                          label: Text(
                              _busy ? 'Checking access…' : 'Sign in as admin')),
                      const SizedBox(height: 12),
                      const Text(
                          'Admin privileges are assigned securely and cannot be enabled from this screen.',
                          textAlign: TextAlign.center),
                    ]),
              ),
            ),
          ),
        ),
      );
}
