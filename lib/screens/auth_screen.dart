import 'package:flutter/material.dart';
import '../state/neurobloom_controller.dart';
import '../theme/sakura_theme.dart';

enum AuthMode { login, signUp, forgotPassword, resetPassword }

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.controller,
    required this.initialMode,
    required this.onBack,
  });

  final NeuroBloomController controller;
  final AuthMode initialMode;
  final VoidCallback onBack;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late AuthMode _mode;
  bool _verifyingOtp = false;
  bool _setPasswordAfterOtp = false;
  bool _pending = false;
  String? _error;
  String? _success;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  String get _title => switch (_mode) {
        AuthMode.login => 'Welcome back',
        AuthMode.signUp => 'Start learning',
        AuthMode.forgotPassword => 'Sign in with a code',
        AuthMode.resetPassword => 'Choose a new password',
      };

  String get _description => switch (_mode) {
        AuthMode.login => 'Sign in to pick up where you left off.',
        AuthMode.signUp => 'Create an account to save progress and study with a friend.',
        AuthMode.forgotPassword =>
          'Forgot your password? Enter your email to get a one-time sign-in code.',
        AuthMode.resetPassword => 'Use at least eight characters to secure your account.',
      };

  Future<void> _submit() async {
    setState(() {
      _pending = true;
      _error = null;
      _success = null;
    });
    try {
      final ctrl = widget.controller;
      if (_mode == AuthMode.forgotPassword) {
        final email = _emailCtrl.text.trim();
        if (!email.contains('@')) {
          throw Exception('Enter a valid email address.');
        }
        if (!_verifyingOtp) {
          await ctrl.sendOtp(email);
          setState(() {
            _verifyingOtp = true;
            _success = 'Email sent to $email. Enter the 6-digit code below.';
          });
        } else {
          final code = _codeCtrl.text.trim();
          if (code.length < 4) {
            throw Exception('Enter the verification code from your email.');
          }
          await ctrl.verifyOtp(email, code);
          if (_setPasswordAfterOtp) {
            setState(() {
              _mode = AuthMode.resetPassword;
              _verifyingOtp = false;
              _success = 'Signed in. Choose your new password below.';
            });
          } else if (mounted) {
            widget.onBack();
          }
        }
        return;
      }

      if (_mode == AuthMode.resetPassword) {
        final pw = _passwordCtrl.text;
        if (pw.length < 8 || pw.length > 128 || pw != _confirmCtrl.text) {
          throw Exception('Enter matching passwords of at least 8 characters.');
        }
        await ctrl.updatePassword(pw);
        if (mounted) widget.onBack();
        return;
      }

      final email = _emailCtrl.text.trim();
      final pw = _passwordCtrl.text;
      if (!email.contains('@') || pw.length < 8 || pw.length > 128) {
        throw Exception('Enter a valid email and a password between 8 and 128 characters.');
      }

      if (_mode == AuthMode.signUp) {
        final name = _nameCtrl.text.trim();
        if (name.isEmpty) {
          throw Exception('Enter your display name.');
        }
        final signedIn = await ctrl.signUp(name, email, pw);
        if (!signedIn) {
          setState(() {
            _success = 'Check your inbox for a link to confirm your email.';
          });
        } else if (mounted) {
          widget.onBack();
        }
        return;
      }

      await ctrl.signIn(email, pw);
      if (mounted) widget.onBack();
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final configured = widget.controller.isSupabaseConfigured;
    return Scaffold(
      body: SakuraBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: widget.onBack,
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        const SizedBox(width: 4),
                        const SakuraBlossomGlyph(size: 20),
                        const SizedBox(width: 8),
                        Text('NeuroBloom', style: sakuraDisplayStyle(fontSize: 20)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    GlassCard(
                      variant: GlassVariant.sakura,
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(_title, style: sakuraDisplayStyle(fontSize: 25)),
                          const SizedBox(height: 4),
                          Text(
                            _description,
                            style: const TextStyle(color: SakuraColors.muted, fontSize: 13.5),
                          ),
                          if (!configured) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: SakuraColors.roseSoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Account access needs SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY via --dart-define. You can use Guest Preview anytime.',
                                style: TextStyle(color: SakuraColors.roseDark, fontSize: 12.5),
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          if (_mode == AuthMode.signUp) ...[
                            TextField(
                              controller: _nameCtrl,
                              decoration: const InputDecoration(labelText: 'Display name'),
                            ),
                            const SizedBox(height: 12),
                          ],
                          if (_mode != AuthMode.resetPassword) ...[
                            TextField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(labelText: 'Email address'),
                            ),
                            const SizedBox(height: 12),
                          ],
                          if (_mode == AuthMode.forgotPassword && _verifyingOtp) ...[
                            TextField(
                              controller: _codeCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: '6-digit code'),
                            ),
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              value: _setPasswordAfterOtp,
                              onChanged: (v) =>
                                  setState(() => _setPasswordAfterOtp = v ?? false),
                              title: const Text(
                                'Set a new password after signing in',
                                style: TextStyle(fontSize: 13),
                              ),
                            ),
                          ],
                          if (_mode != AuthMode.forgotPassword) ...[
                            TextField(
                              controller: _passwordCtrl,
                              obscureText: true,
                              decoration: InputDecoration(
                                labelText: _mode == AuthMode.resetPassword
                                    ? 'New password'
                                    : 'Password',
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          if (_mode == AuthMode.resetPassword) ...[
                            TextField(
                              controller: _confirmCtrl,
                              obscureText: true,
                              decoration: const InputDecoration(labelText: 'Confirm password'),
                            ),
                            const SizedBox(height: 12),
                          ],
                          if (_error != null) ...[
                            Text(
                              _error!,
                              style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                            ),
                            const SizedBox(height: 10),
                          ],
                          if (_success != null) ...[
                            Text(
                              _success!,
                              style: const TextStyle(color: SakuraColors.sage, fontSize: 13),
                            ),
                            const SizedBox(height: 10),
                          ],
                          FilledButton(
                            onPressed: _pending ? null : _submit,
                            child: Text(
                              _pending
                                  ? 'Please wait…'
                                  : _mode == AuthMode.forgotPassword
                                      ? (_verifyingOtp
                                          ? 'Verify code & sign in'
                                          : 'Send sign-in code')
                                      : _mode == AuthMode.signUp
                                          ? 'Create account'
                                          : _mode == AuthMode.resetPassword
                                              ? 'Update password'
                                              : 'Sign in',
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            children: [
                              if (_mode == AuthMode.login) ...[
                                TextButton(
                                  onPressed: () => setState(() {
                                    _mode = AuthMode.forgotPassword;
                                    _verifyingOtp = false;
                                    _error = null;
                                  }),
                                  child: const Text('Forgot password? Use code'),
                                ),
                                TextButton(
                                  onPressed: () => setState(() {
                                    _mode = AuthMode.signUp;
                                    _error = null;
                                  }),
                                  child: const Text('Create account'),
                                ),
                              ] else
                                TextButton(
                                  onPressed: () => setState(() {
                                    _mode = AuthMode.login;
                                    _error = null;
                                  }),
                                  child: const Text('Back to sign in'),
                                ),
                            ],
                          ),
                          const Divider(),
                          TextButton(
                            onPressed: () async {
                              await widget.controller.enterGuestPreview();
                              if (context.mounted) widget.onBack();
                            },
                            child: const Text('Explore dashboard preview'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
