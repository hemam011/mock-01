import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../state/session_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';

/// Separate sign-in experiences for optional student accounts and verified
/// campus counsellors. Neither is required to explore CalmCampus.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.role})
    : assert(
        role == SessionRole.student || role == SessionRole.counsellor,
        'LoginScreen is for student and counsellor roles only',
      );

  final SessionRole role;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _secondController;
  String? _error;
  bool _submitting = false;

  bool get _isCounsellor => widget.role == SessionRole.counsellor;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _secondController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _secondController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      if (_isCounsellor) {
        if (!verifyCounsellorAccessCode(_secondController.text)) {
          setState(() {
            _error = isCounsellorDemoAccessConfigured
                ? 'Invalid counsellor demo code.'
                : 'Counsellor demo access is not configured in this build.';
            _submitting = false;
          });
          return;
        }
        await startCounsellorSession(
          email: _emailController.text,
          accessCode: _secondController.text,
        );
      } else {
        await startStudentSession(
          email: _emailController.text,
          displayName: _secondController.text,
        );
      }
      if (mounted) context.go(_isCounsellor ? '/counsellor' : '/');
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Could not sign in right now. Please try again.';
          _submitting = false;
        });
      }
    }
  }

  Future<void> _continueAnonymously() async {
    await startAnonymousSession();
    if (mounted) context.go('/');
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your campus email';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _validateAccessCode(String? value) {
    final code = value?.trim() ?? '';
    if (code.isEmpty) return 'Enter your counsellor access code';
    if (code.length < 4) return 'Access code must be at least 4 characters';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accent = _isCounsellor ? AppColors.mintDeep : AppColors.blueAccent;
    final soft = _isCounsellor ? AppColors.mintSoft : AppColors.blueSoft;
    final border = _isCounsellor ? AppColors.mint : AppColors.lightBlue;
    final icon = _isCounsellor
        ? Icons.volunteer_activism_rounded
        : Icons.school_rounded;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: Text(_isCounsellor ? 'Counsellor login' : 'Student login'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppCard(
                    color: soft,
                    borderColor: border,
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        IconBadge(
                          icon: icon,
                          background: AppColors.white,
                          foreground: accent,
                          size: 52,
                          iconSize: 26,
                          radius: 17,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isCounsellor
                                    ? 'Counsellor space'
                                    : 'Student space',
                                style: textTheme.titleLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _isCounsellor
                                    ? 'Local demo gate only. It does not verify staff identity or protect real records.'
                                    : 'Optional — you can still use every basic feature anonymously.',
                                style: textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          _isCounsellor ? 'Counsellor email' : 'Campus email',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          key: Key(
                            _isCounsellor
                                ? 'counsellor-email'
                                : 'student-email',
                          ),
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          validator: _validateEmail,
                          decoration: InputDecoration(
                            hintText: _isCounsellor
                                ? 'counsellor@campus.edu'
                                : 'you@campus.edu',
                            prefixIcon: const Icon(Icons.mail_outline_rounded),
                            filled: true,
                            fillColor: AppColors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: accent),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          _isCounsellor
                              ? 'Access code'
                              : 'Display name (optional)',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          key: Key(
                            _isCounsellor ? 'counsellor-code' : 'student-name',
                          ),
                          controller: _secondController,
                          obscureText: _isCounsellor,
                          textInputAction: TextInputAction.done,
                          validator: _isCounsellor ? _validateAccessCode : null,
                          onFieldSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            hintText: _isCounsellor
                                ? 'Configured demo code'
                                : 'How should we greet you?',
                            prefixIcon: Icon(
                              _isCounsellor
                                  ? Icons.key_rounded
                                  : Icons.person_outline_rounded,
                            ),
                            filled: true,
                            fillColor: AppColors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: accent),
                            ),
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            _error!,
                            key: const Key('login-error'),
                            style: textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ],
                        const SizedBox(height: 26),
                        FilledButton.icon(
                          key: const Key('login-submit'),
                          onPressed: _submitting ? null : _submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: accent,
                            foregroundColor: AppColors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 17),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: Text(
                            _isCounsellor
                                ? 'Sign in as counsellor'
                                : 'Sign in as student',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  AppCard(
                    color: AppColors.mintSoft,
                    borderColor: AppColors.mint,
                    child: Row(
                      children: [
                        const IconBadge(
                          icon: Icons.shield_rounded,
                          background: AppColors.white,
                          foreground: AppColors.mintDeep,
                          size: 40,
                          iconSize: 20,
                          radius: 13,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _isCounsellor
                                ? 'Demo only: credentials are compiled into the app and are not secure. A real service needs server-side staff verification.'
                                : 'Signing in is optional. Anonymous mode never asks for personal identification.',
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.mintDeep,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_isCounsellor)
                    TextButton(
                      onPressed: () => context.go('/welcome'),
                      child: const Text('Not a counsellor? Back to welcome'),
                    )
                  else
                    TextButton.icon(
                      key: const Key('login-anonymous-fallback'),
                      onPressed: _submitting ? null : _continueAnonymously,
                      icon: const Icon(Icons.visibility_off_rounded, size: 18),
                      label: const Text('Continue anonymously instead'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
