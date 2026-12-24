import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../state/calm_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const _moods = <String, IconData>{
    'Calm': Icons.self_improvement_rounded,
    'Focused': Icons.psychology_alt_rounded,
    'Tired': Icons.nights_stay_rounded,
    'Stressed': Icons.cloud_rounded,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final selectedMood = ref.watch(selectedMoodProvider);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _HeroBanner(textTheme: textTheme),
            const SizedBox(height: 24),
            SectionHeading(
              title: 'Quick calm',
              subtitle: 'Small pauses that fit between classes',
            ),
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.32,
              children: [
                _QuickAction(
                  icon: Icons.air_rounded,
                  title: 'Breathe',
                  subtitle: '2 min reset',
                  background: AppColors.mintSoft,
                  foreground: AppColors.mintDeep,
                  onTap: () => context.go('/breathe'),
                ),
                _QuickAction(
                  icon: Icons.timelapse_rounded,
                  title: 'Focus',
                  subtitle: 'Study rhythm',
                  background: AppColors.blueSoft,
                  foreground: AppColors.blueAccent,
                  onTap: () => context.go('/breathe'),
                ),
                _QuickAction(
                  icon: Icons.mood_rounded,
                  title: 'Check-in',
                  subtitle: 'Name your mood',
                  background: AppColors.lavenderSoft,
                  foreground: AppColors.lavenderDeep,
                  onTap: () => context.go('/insights'),
                ),
                _QuickAction(
                  icon: Icons.school_rounded,
                  title: 'Campus',
                  subtitle: 'Quiet spaces',
                  background: AppColors.mintSoft,
                  foreground: AppColors.mintDeep,
                  onTap: () => context.go('/profile'),
                ),
              ],
            ),
            const SizedBox(height: 26),
            SectionHeading(
              title: 'How are you feeling?',
              subtitle: 'No right answer — just check in',
            ),
            const SizedBox(height: 14),
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final entry in _moods.entries)
                    _MoodChip(
                      label: entry.key,
                      icon: entry.value,
                      selected: selectedMood == entry.key,
                      onTap: () => ref
                          .read(selectedMoodProvider.notifier)
                          .select(entry.key),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            SectionHeading(
              title: 'Today’s gentle plan',
              subtitle: 'Three moments to slow down',
              action: TextButton(
                onPressed: () => context.go('/insights'),
                child: const Text('Insights'),
              ),
            ),
            const SizedBox(height: 14),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Column(
                children: [
                  _PlanTile(
                    time: '08:30',
                    icon: Icons.wb_sunny_rounded,
                    background: AppColors.blueSoft,
                    foreground: AppColors.blueAccent,
                    title: 'Morning reset',
                    subtitle: 'Three slow breaths before class',
                    isLast: false,
                  ),
                  _PlanTile(
                    time: '13:15',
                    icon: Icons.park_rounded,
                    background: AppColors.mintSoft,
                    foreground: AppColors.mintDeep,
                    title: 'Mindful walk',
                    subtitle: 'Step outside without your phone',
                    isLast: false,
                  ),
                  _PlanTile(
                    time: '21:00',
                    icon: Icons.nightlight_round,
                    background: AppColors.lavenderSoft,
                    foreground: AppColors.lavenderDeep,
                    title: 'Evening unwind',
                    subtitle: 'Put the day down gently',
                    isLast: true,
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

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.textTheme});

  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 24, 20, 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [
            AppColors.lavenderDeep,
            AppColors.lavender,
            AppColors.blueAccent,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.lavenderDeep.withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -22,
            top: -26,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: 38,
            bottom: -34,
            child: Container(
              width: 86,
              height: 86,
              decoration: BoxDecoration(
                color: AppColors.mint.withValues(alpha: 0.35),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'A calmer campus day',
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.white.withValues(alpha: 0.88),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('CalmCampus', style: textTheme.displayLarge),
                    const SizedBox(height: 10),
                    Text(
                      'Breathe, focus and find your quiet rhythm between classes.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.white.withValues(alpha: 0.92),
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: AppColors.mint.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.spa_rounded,
                  size: 30,
                  color: AppColors.mintDeep,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconBadge(
            icon: icon,
            background: background,
            foreground: foreground,
            size: 42,
            iconSize: 22,
            radius: 14,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.titleMedium),
              const SizedBox(height: 2),
              Text(subtitle, style: textTheme.bodyMedium),
            ],
          ),
        ],
      ),
    );
  }
}

class _MoodChip extends StatelessWidget {
  const _MoodChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.lavenderSoft : AppColors.canvas,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.lavender : AppColors.border,
              width: selected ? 1.4 : 0.8,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 19,
                color: selected ? AppColors.lavenderDeep : AppColors.blueAccent,
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: textTheme.titleMedium?.copyWith(
                  fontSize: 13.5,
                  color: selected ? AppColors.lavenderDeep : AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.time,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.title,
    required this.subtitle,
    required this.isLast,
  });

  final String time;
  final IconData icon;
  final Color background;
  final Color foreground;
  final String title;
  final String subtitle;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              IconBadge(
                icon: icon,
                background: background,
                foreground: foreground,
                size: 44,
                iconSize: 21,
                radius: 15,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: textTheme.titleMedium),
                    const SizedBox(height: 3),
                    Text(subtitle, style: textTheme.bodyMedium),
                  ],
                ),
              ),
              Text(
                time,
                style: textTheme.labelMedium?.copyWith(
                  color: AppColors.lavenderDeep,
                ),
              ),
            ],
          ),
        ),
        if (!isLast) const Divider(height: 1),
      ],
    );
  }
}
