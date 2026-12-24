import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/calm_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';

class BreatheScreen extends ConsumerWidget {
  const BreatheScreen({super.key});

  static const _durations = [1, 3, 5];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final minutes = ref.watch(breatheMinutesProvider);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Breathe', style: textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'A quiet minute, wherever you are on campus.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 22),
            AppCard(
              color: AppColors.lavenderSoft,
              borderColor: AppColors.lavender.withValues(alpha: 0.35),
              padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 210,
                        height: 210,
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.55),
                          shape: BoxShape.circle,
                        ),
                      ),
                      Container(
                        width: 164,
                        height: 164,
                        decoration: BoxDecoration(
                          color: AppColors.mint.withValues(alpha: 0.65),
                          shape: BoxShape.circle,
                        ),
                      ),
                      Container(
                        width: 118,
                        height: 118,
                        decoration: const BoxDecoration(
                          color: AppColors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.air_rounded,
                          size: 48,
                          color: AppColors.lavenderDeep,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  Text('Breathe in gently', style: textTheme.titleLarge),
                  const SizedBox(height: 6),
                  Text(
                    'Inhale for 4 · Hold for 4 · Exhale for 6',
                    style: textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '$minutes-minute breathing session — design preview',
                        ),
                        behavior: SnackBarBehavior.floating,
                      ),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text('Start $minutes minute session'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SectionHeading(
              title: 'Session length',
              subtitle: 'Pick what feels comfortable',
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                for (final value in _durations) ...[
                  Expanded(
                    child: AppCard(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      color: minutes == value
                          ? AppColors.blueSoft
                          : AppColors.white,
                      borderColor: minutes == value
                          ? AppColors.blueAccent
                          : AppColors.border,
                      onTap: () => ref
                          .read(breatheMinutesProvider.notifier)
                          .select(value),
                      child: Center(
                        child: Text(
                          '$value min',
                          style: textTheme.titleMedium?.copyWith(
                            color: minutes == value
                                ? AppColors.blueAccent
                                : AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (value != _durations.last) const SizedBox(width: 12),
                ],
              ],
            ),
            const SizedBox(height: 24),
            AppCard(
              color: AppColors.mintSoft,
              borderColor: AppColors.mint.withValues(alpha: 0.6),
              child: Row(
                children: [
                  const IconBadge(
                    icon: Icons.lightbulb_rounded,
                    background: AppColors.white,
                    foreground: AppColors.mintDeep,
                    size: 44,
                    iconSize: 22,
                    radius: 14,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('A gentle reminder', style: textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Relax your shoulders and let your exhale be a little longer than your inhale.',
                          style: textTheme.bodyMedium,
                        ),
                      ],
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
