import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/calm_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final reminders = ref.watch(remindersEnabledProvider);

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
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      color: AppColors.lavenderDeep,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.spa_rounded,
                      size: 30,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('CalmCampus', style: textTheme.titleLarge),
                      const SizedBox(height: 3),
                      Text(
                        'Your quiet corner of campus',
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ],
              ),
            ),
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
                    title: Text('Gentle reminders', style: textTheme.titleMedium),
                    subtitle: Text(
                      'A nudge to pause between lectures',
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
                    title: Text('Lavender & mint', style: textTheme.titleMedium),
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
