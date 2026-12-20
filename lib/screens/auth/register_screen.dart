import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../ui/borrowbox_ui.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _community = TextEditingController();
  bool _busy = false;
  bool _obscure = true;

  @override
  // Releases the text controllers when the registration screen closes.
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _community.dispose();
    super.dispose();
  }

  // Validates the registration form and creates the new user account.
  Future<void> _submit() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await AuthService.instance.register(
          name: _name.text,
          email: _email.text,
          password: _password.text,
          community: _community.text);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', ''))));
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  // Builds the registration form and its animated layout.
  Widget build(BuildContext context) {
    return ColorfulBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _key,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FadeSlideIn(
                      child: SoftPanel(
                        gradient: BorrowBoxUi.heroGradient,
                        borderColor: Colors.transparent,
                        child: Row(children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(Icons.group_add_rounded,
                                color: Colors.white, size: 28),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Join your community',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800)),
                                SizedBox(height: 4),
                                Text(
                                    'Share useful things with people nearby.',
                                    style: TextStyle(
                                        fontSize: 12.5,
                                        color: Color(0xFFE0FBF1))),
                              ],
                            ),
                          ),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 22),
                    FadeSlideIn(
                      delay: 70,
                      child: SoftPanel(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text('Your details',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                            const Text(
                                'A few details help your neighbours recognise you.',
                                style: TextStyle(
                                    color: BorrowBoxUi.muted, fontSize: 13)),
                            const SizedBox(height: 18),
                            TextFormField(
                                controller: _name,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(
                                    labelText: 'Full name',
                                    prefixIcon: Icon(Icons.person_outline,
                                        color: BorrowBoxUi.primary)),
                                validator: (v) =>
                                    v == null || v.trim().length < 2
                                        ? 'Enter your full name'
                                        : null),
                            const SizedBox(height: 12),
                            TextFormField(
                                controller: _email,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(
                                    labelText: 'Email address',
                                    prefixIcon: Icon(Icons.mail_outline,
                                        color: BorrowBoxUi.sky)),
                                validator: (v) =>
                                    v == null || !v.contains('@')
                                        ? 'Enter a valid email address'
                                        : null),
                            const SizedBox(height: 12),
                            TextFormField(
                                controller: _community,
                                decoration: const InputDecoration(
                                    labelText: 'Community or location',
                                    prefixIcon: Icon(Icons.location_on_outlined,
                                        color: BorrowBoxUi.secondary)),
                                validator: (v) => v == null || v.trim().isEmpty
                                    ? 'Enter your community or location'
                                    : null),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _password,
                              obscureText: _obscure,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline,
                                    color: BorrowBoxUi.tertiary),
                                suffixIcon: IconButton(
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                    icon: Icon(_obscure
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined)),
                              ),
                              validator: (v) => v == null || v.length < 6
                                  ? 'Use at least 6 characters'
                                  : null,
                            ),
                            const SizedBox(height: 22),
                            GradientButton(
                              onPressed: _submit,
                              busy: _busy,
                              icon: Icons.check_circle_outline_rounded,
                              label: 'Create account',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}
