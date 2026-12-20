import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../ui/borrowbox_ui.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  // Creates the login screen widget.
  const LoginScreen({super.key});

  // Connects this screen to its state, which stores form and loading values.
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Lets the Form validate all its input fields.
  final _formKey = GlobalKey<FormState>();

  // Holds the email field's text and lets code read or clear it.
  final _email = TextEditingController();

  // Holds the password field's text and lets code read or clear it.
  final _password = TextEditingController();

  // Tracks whether a sign-in request is currently running.
  bool _busy = false;

  // Hides the password text until the user taps the visibility icon.
  bool _obscure = true;

  // Releases the text controllers when this screen is removed.
  @override
  void dispose() {
    // Free resources used by the email field.
    _email.dispose();
    // Free resources used by the password field.
    _password.dispose();
    // Finish the normal Flutter cleanup for this state object.
    super.dispose();
  }

  // Validates the form and asks AuthService to sign in the user.
  Future<void> _login() async {
    // Stop if the email or password does not pass form validation.
    if (!_formKey.currentState!.validate()) return;
    // Redraw the screen to show that sign-in is in progress.
    setState(() => _busy = true);
    try {
      // Wait for Firebase authentication to complete.
      await AuthService.instance
          .signIn(email: _email.text, password: _password.text);
    } catch (e) {
      // Show a readable error if sign-in fails and this screen still exists.
      if (mounted) _message(_friendlyError(e));
    }
    // Stop showing the loading state if this screen is still active.
    if (mounted) setState(() => _busy = false);
  }

  // Sends a password reset email after checking the entered email address.
  Future<void> _resetPassword() async {
    // Ensure an email was entered and it has a basic email format.
    if (_email.text.trim().isEmpty || !_email.text.contains('@')) {
      // Tell the user what to enter before requesting a reset.
      _message('Enter your email address first.');
      return;
    }
    try {
      // Wait for the authentication service to send the reset email.
      await AuthService.instance.sendPasswordReset(_email.text);
      // Report success only while this screen is still active.
      if (mounted) _message('Password reset email sent.');
    } catch (e) {
      // Display a cleaned-up message if the request fails.
      if (mounted) _message(_friendlyError(e));
    }
  }

  // Displays a short message at the bottom of the screen.
  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  // Removes common technical prefixes from errors before showing them.
  String _friendlyError(Object e) => e
      .toString()
      .replaceFirst('Exception: ', '')
      .replaceFirst('FirebaseAuthException: ', '');

  @override
  // Builds the login page and its responsive, scrollable form layout.
  Widget build(BuildContext context) => ColorfulBackdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Form(
                    key: _formKey,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const FadeSlideIn(
                              child: Center(child: AppLogo(size: 72))),
                          const SizedBox(height: 16),
                          FadeSlideIn(
                              delay: 40,
                              child: Text('BorrowBox',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineLarge
                                      ?.copyWith(
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: -1))),
                          const SizedBox(height: 8),
                          FadeSlideIn(
                            delay: 70,
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: BorrowBoxUi.mint,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: const Text(
                                  'Borrow locally. Share generously.',
                                  style: TextStyle(
                                    color: BorrowBoxUi.primary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 26),
                          FadeSlideIn(
                              delay: 100,
                              child: SoftPanel(
                                  padding: const EdgeInsets.all(22),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              width: 38,
                                              height: 38,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFFFEAE3),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: const Icon(
                                                  Icons.waving_hand_rounded,
                                                  color: BorrowBoxUi.secondary,
                                                  size: 20),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text('Welcome back',
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .titleLarge
                                                          ?.copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w800)),
                                                  const Text(
                                                      'Sign in to explore nearby items.',
                                                      style: TextStyle(
                                                          color:
                                                              BorrowBoxUi.muted,
                                                          fontSize: 13)),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 20),
                                        TextFormField(
                                          controller: _email,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          decoration: const InputDecoration(
                                              labelText: 'Email address',
                                              prefixIcon: Icon(
                                                  Icons.mail_outline_rounded,
                                                  color: BorrowBoxUi.primary)),
                                          validator: (v) => v == null ||
                                                  !v.contains('@')
                                              ? 'Enter a valid email address'
                                              : null,
                                        ),
                                        const SizedBox(height: 14),
                                        TextFormField(
                                          controller: _password,
                                          obscureText: _obscure,
                                          decoration: InputDecoration(
                                              labelText: 'Password',
                                              prefixIcon: const Icon(
                                                  Icons.lock_outline_rounded,
                                                  color: BorrowBoxUi.tertiary),
                                              suffixIcon: IconButton(
                                                  onPressed: () => setState(
                                                      () =>
                                                          _obscure = !_obscure),
                                                  icon: Icon(_obscure
                                                      ? Icons
                                                          .visibility_outlined
                                                      : Icons
                                                          .visibility_off_outlined))),
                                          validator: (v) =>
                                              v == null || v.isEmpty
                                                  ? 'Enter your password'
                                                  : null,
                                          onFieldSubmitted: (_) => _login(),
                                        ),
                                        Align(
                                            alignment: Alignment.centerRight,
                                            child: TextButton(
                                                onPressed: _resetPassword,
                                                child: const Text(
                                                    'Forgot password?'))),
                                        const SizedBox(height: 6),
                                        GradientButton(
                                          onPressed: _login,
                                          busy: _busy,
                                          icon: Icons.login_rounded,
                                          label: 'Sign in',
                                        ),
                                      ]))),
                          const SizedBox(height: 16),
                          FadeSlideIn(
                              delay: 160,
                              child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text('New to BorrowBox?',
                                        style: TextStyle(
                                            color: BorrowBoxUi.muted)),
                                    TextButton(
                                        onPressed: () => Navigator.push(
                                            context,
                                            borrowBoxRoute(
                                                const RegisterScreen())),
                                        child: const Text('Create account',
                                            style: TextStyle(
                                                fontWeight: FontWeight.w800))),
                                  ])),
                        ]),
                  ),
                ),
              ),
            ),
          ),
        ),
      ); // Closes ColorfulBackdrop and completes the login screen layout.
}
