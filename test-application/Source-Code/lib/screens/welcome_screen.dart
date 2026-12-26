import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../state/session_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';
import '../widgets/calm_campus_logo.dart';

/// Anonymous-first entry point: the full basic experience is available without
/// any personal identification, while student and counsellor logins remain
/// optional and separate.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  Future<void> _continueAnonymously(BuildContext context) async {
    await startAnonymousSession();
    if (context.mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const CalmCampusLogo(size: 38),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'CalmCampus',
                              style: textTheme.titleMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.mintSoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.lock_rounded,
                                  size: 13,
                                  color: AppColors.mintDeep,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'On-device demo',
                                  style: textTheme.labelMedium?.copyWith(
                                    color: AppColors.mintDeep,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _WelcomeHero(textTheme: textTheme),
                      const SizedBox(height: 26),
                      Text(
                        'Welcome to CalmCampus',
                        style: textTheme.headlineMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your Space. Your Wellbeing.',
                        style: textTheme.titleMedium?.copyWith(
                          color: AppColors.lavenderDeep,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Breathe, check in with your mood and explore campus calm without giving a name, an email or creating an account. All basic features are open.',
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 14,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      FilledButton.icon(
                        key: const Key('welcome-anonymous'),
                        onPressed: () => _continueAnonymously(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.lavenderDeep,
                          foregroundColor: AppColors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        icon: const Icon(Icons.spa_rounded, size: 21),
                        label: const Text('Continue anonymously'),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.verified_user_rounded,
                            size: 14,
                            color: AppColors.mintDeep,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'No personal details required',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.mintDeep,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'or sign in (optional)',
                              style: textTheme.labelMedium,
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _AccessOption(
                        key: const Key('welcome-student'),
                        icon: Icons.school_rounded,
                        background: AppColors.blueSoft,
                        foreground: AppColors.blueAccent,
                        borderColor: AppColors.lightBlue,
                        title: 'Student login',
                        subtitle: 'Optional · save your preferences on this device',
                        onTap: () => context.go('/login/student'),
                      ),
                      const SizedBox(height: 12),
                      _AccessOption(
                        key: const Key('welcome-counsellor'),
                        icon: Icons.volunteer_activism_rounded,
                        background: AppColors.mintSoft,
                        foreground: AppColors.mintDeep,
                        borderColor: AppColors.mint,
                        title: 'Counsellor login',
                        subtitle: 'Separate sign-in for campus counsellors',
                        onTap: () => context.go('/login/counsellor'),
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

class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero({required this.textTheme});

  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 185,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 185,
            height: 185,
            decoration: BoxDecoration(
              color: AppColors.lavenderSoft,
              shape: BoxShape.circle,
            ),
          ),
          Positioned(
            right: 66,
            top: 18,
            child: Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                color: AppColors.mint,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: 62,
            bottom: 24,
            child: Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                color: AppColors.lightBlue,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const CalmCampusLogo(size: 108),
          Positioned(
            right: 52,
            bottom: 22,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: AppColors.mint, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.mintDeep.withValues(alpha: 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.visibility_off_rounded,
                size: 19,
                color: AppColors.mintDeep,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccessOption extends StatelessWidget {
  const _AccessOption({
    super.key,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.borderColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final Color borderColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      borderColor: borderColor,
      onTap: onTap,
      child: Row(
        children: [
          IconBadge(
            icon: icon,
            background: background,
            foreground: foreground,
            size: 42,
            iconSize: 21,
            radius: 14,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(subtitle, style: textTheme.bodyMedium),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: foreground),
        ],
      ),
    );
  }
}
