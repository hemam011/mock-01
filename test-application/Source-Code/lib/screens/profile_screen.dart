import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/app_database.dart';
import '../state/calm_state.dart';
import '../state/session_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _deleteLocalData(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete local data?'),
        content: const Text(
          'This permanently removes mood check-ins, journal notes, bookings, '
          'booking IDs, saved preferences, and saved sign-in details from this '
          'device. Counsellor service information will remain.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep data'),
          ),
          FilledButton(
            key: const Key('privacy-delete-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete local data'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await AppDatabase.instance.deleteLocalUserData();
      ref.read(appointmentsProvider.notifier).clearLocalData();
      ref.read(moodCheckInsProvider.notifier).clearLocalData();
      await clearSession();
      if (context.mounted) context.go('/welcome');
    } catch (error) {
      debugPrint('Failed to delete local CalmCampus data: $error');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not delete local data. Try again.'),
          ),
        );
      }
    }
  }

  Future<void> _signOut(BuildContext context) async {
    await clearSession();
    if (context.mounted) context.go('/welcome');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final reminders = ref.watch(remindersEnabledProvider);
    final session =
        sessionProfile.value ??
        const SessionProfile(role: SessionRole.anonymous);
    final sessionIcon = switch (session.role) {
      SessionRole.anonymous => Icons.visibility_off_rounded,
      SessionRole.student => Icons.school_rounded,
      SessionRole.counsellor => Icons.volunteer_activism_rounded,
    };
    final roleChip = switch (session.role) {
      SessionRole.anonymous => 'Anonymous',
      SessionRole.student => 'Student',
      SessionRole.counsellor => 'Counsellor',
    };

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Your space', style: textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'A few gentle preferences for your day.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 22),
            AppCard(
              color: AppColors.lavenderSoft,
              borderColor: AppColors.lavender.withValues(alpha: 0.35),
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: session.isCounsellor
                          ? AppColors.mintDeep
                          : session.role == SessionRole.student
                          ? AppColors.blueAccent
                          : AppColors.lavenderDeep,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(sessionIcon, size: 28, color: AppColors.white),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.title,
                          style: textTheme.titleLarge,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(session.subtitle, style: textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: session.isCounsellor
                      ? AppColors.mintSoft
                      : session.role == SessionRole.student
                      ? AppColors.blueSoft
                      : AppColors.lavenderSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$roleChip session',
                  style: textTheme.labelMedium?.copyWith(
                    color: session.isCounsellor
                        ? AppColors.mintDeep
                        : session.role == SessionRole.student
                        ? AppColors.blueAccent
                        : AppColors.lavenderDeep,
                  ),
                ),
              ),
            ),
            if (session.isCounsellor) ...[
              const SizedBox(height: 16),
              _AccessRow(
                icon: Icons.volunteer_activism_rounded,
                background: AppColors.mintSoft,
                foreground: AppColors.mintDeep,
                title: 'Counsellor workspace',
                subtitle: 'Anonymous requests and upcoming sessions',
                onTap: () => context.go('/counsellor'),
              ),
            ],
            const SizedBox(height: 24),
            SectionHeading(
              title: 'Access & privacy',
              subtitle: session.isAnonymous
                  ? 'Sign in is always optional'
                  : 'Choose how you enter',
            ),
            const SizedBox(height: 14),
            if (session.isAnonymous) ...[
              _AccessRow(
                icon: Icons.school_rounded,
                background: AppColors.blueSoft,
                foreground: AppColors.blueAccent,
                title: 'Student login (optional)',
                subtitle: 'Save your preferences on this device',
                onTap: () => context.go('/login/student'),
              ),
              const SizedBox(height: 12),
              _AccessRow(
                icon: Icons.volunteer_activism_rounded,
                background: AppColors.mintSoft,
                foreground: AppColors.mintDeep,
                title: 'Counsellor login',
                subtitle: 'Separate sign-in for campus counsellors',
                onTap: () => context.go('/login/counsellor'),
              ),
            ] else ...[
              AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Column(
                  children: [
                    Material(
                      color: Colors.transparent,
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: IconBadge(
                          icon: session.isCounsellor
                              ? Icons.school_rounded
                              : Icons.volunteer_activism_rounded,
                          background: AppColors.blueSoft,
                          foreground: AppColors.blueAccent,
                          size: 42,
                          iconSize: 21,
                          radius: 14,
                        ),
                        title: Text(
                          session.isCounsellor
                              ? 'Student login'
                              : 'Counsellor login',
                          style: textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          'Switch to a separate ${session.isCounsellor ? 'student' : 'counsellor'} session',
                          style: textTheme.bodyMedium,
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.go(
                          session.isCounsellor
                              ? '/login/student'
                              : '/login/counsellor',
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    Material(
                      color: Colors.transparent,
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const IconBadge(
                          icon: Icons.logout_rounded,
                          background: AppColors.lavenderSoft,
                          foreground: AppColors.lavenderDeep,
                          size: 42,
                          iconSize: 21,
                          radius: 14,
                        ),
                        title: Text('Sign out', style: textTheme.titleMedium),
                        subtitle: Text(
                          'Return to the welcome screen',
                          style: textTheme.bodyMedium,
                        ),
                        onTap: () => _signOut(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            SectionHeading(title: 'Preferences', subtitle: 'Made for calm'),
            const SizedBox(height: 14),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              child: Column(
                children: [
                  Material(
                    color: Colors.transparent,
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: AppColors.lavenderDeep,
                      activeTrackColor: AppColors.lavender,
                      secondary: const IconBadge(
                        icon: Icons.notifications_active_rounded,
                        background: AppColors.blueSoft,
                        foreground: AppColors.blueAccent,
                        size: 42,
                        iconSize: 21,
                        radius: 14,
                      ),
                      title: Text(
                        'Gentle reminders',
                        style: textTheme.titleMedium,
                      ),
                      subtitle: Text(
                        'Local in-app reminders only; no background or server notifications',
                        style: textTheme.bodyMedium,
                      ),
                      value: reminders,
                      onChanged: (value) => ref
                          .read(remindersEnabledProvider.notifier)
                          .toggle(value),
                    ),
                  ),
                  const Divider(height: 1),
                  Material(
                    color: Colors.transparent,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const IconBadge(
                        icon: Icons.palette_rounded,
                        background: AppColors.mintSoft,
                        foreground: AppColors.mintDeep,
                        size: 42,
                        iconSize: 21,
                        radius: 14,
                      ),
                      title: Text(
                        'Lavender & mint',
                        style: textTheme.titleMedium,
                      ),
                      subtitle: Text(
                        'Current design theme',
                        style: textTheme.bodyMedium,
                      ),
                      trailing: const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.mintDeep,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SectionHeading(
              title: 'Privacy & your data',
              subtitle: 'This demo works on this device',
            ),
            const SizedBox(height: 14),
            AppCard(
              color: AppColors.blueSoft.withValues(alpha: 0.4),
              borderColor: AppColors.lightBlue,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mood check-ins, journal notes, and anonymous booking details '
                    'are stored locally on this device. This demo has no secure '
                    'backend, and counsellors do not receive live requests. '
                    'Anyone with access to your unlocked device may see local data.',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Counselling confidentiality can have safety or legal limits. '
                    'CalmCampus is not an emergency service; for immediate danger, '
                    'contact local emergency services or campus support.',
                    style: textTheme.bodyMedium,
                  ),
                  const Divider(height: 24),
                  Material(
                    color: Colors.transparent,
                    child: ListTile(
                      key: const Key('privacy-delete-local-data'),
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.red,
                      ),
                      title: Text(
                        'Delete local data',
                        style: textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      subtitle: const Text(
                        'Remove saved moods, bookings, and sign-in details',
                      ),
                      onTap: () => _deleteLocalData(context, ref),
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
                    icon: Icons.favorite_rounded,
                    background: AppColors.white,
                    foreground: AppColors.mintDeep,
                    size: 44,
                    iconSize: 22,
                    radius: 14,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Small pauses add up. Be kind to yourself today.',
                      style: textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccessRow extends StatelessWidget {
  const _AccessRow({
    required this.icon,
    required this.background,
    required this.foreground,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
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
