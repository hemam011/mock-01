import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../state/calm_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';
import 'mood_checkin_screen.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _minutes = [12, 18, 15, 24, 20, 8, 16];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final checkIns = ref.watch(moodCheckInsProvider);
    final mood = checkIns.isNotEmpty
        ? checkIns.first.mood
        : (ref.watch(selectedMoodProvider) ?? 'not checked in yet');
    final latest = checkIns.isNotEmpty ? checkIns.first : null;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Insights', style: textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'A gentle look at your calm moments.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: AppCard(
                    color: AppColors.blueSoft,
                    borderColor: AppColors.lightBlue,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const IconBadge(
                          icon: Icons.schedule_rounded,
                          background: AppColors.white,
                          foreground: AppColors.blueAccent,
                          size: 38,
                          iconSize: 20,
                          radius: 12,
                        ),
                        const SizedBox(height: 14),
                        Text('113 min', style: textTheme.titleLarge),
                        const SizedBox(height: 2),
                        Text('Calm this week', style: textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppCard(
                    color: AppColors.mintSoft,
                    borderColor: AppColors.mint,
                    padding: const EdgeInsets.all(18),
                    onTap: () => context.push('/mood-history'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const IconBadge(
                          icon: Icons.favorite_rounded,
                          background: AppColors.white,
                          foreground: AppColors.mintDeep,
                          size: 38,
                          iconSize: 20,
                          radius: 12,
                        ),
                        const SizedBox(height: 14),
                        Text('${checkIns.length}', style: textTheme.titleLarge),
                        const SizedBox(height: 2),
                        Text('Private check-ins', style: textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SectionHeading(
              title: 'Weekly calm minutes',
              subtitle: 'Design preview – sample data',
            ),
            const SizedBox(height: 14),
            AppCard(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
              child: SizedBox(
                height: 210,
                child: BarChart(
                  BarChartData(
                    maxY: 30,
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: 10,
                      getDrawingHorizontalLine: (value) => const FlLine(
                        color: AppColors.border,
                        strokeWidth: 1,
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 30,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index < 0 || index >= _days.length) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                _days[index],
                                style: textTheme.labelMedium,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: [
                      for (var i = 0; i < _minutes.length; i++)
                        BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: _minutes[i].toDouble(),
                              width: 20,
                              color: i == 3
                                  ? AppColors.mintDeep
                                  : AppColors.lavender,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            AppCard(
              color: AppColors.lavenderSoft,
              borderColor: AppColors.lavender.withValues(alpha: 0.35),
              onTap: () => context.push('/mood-history'),
              child: Row(
                children: [
                  IconBadge(
                    icon: latest == null
                        ? Icons.mood_rounded
                        : moodOptionFor(latest.mood).icon,
                    background: AppColors.white,
                    foreground: AppColors.lavenderDeep,
                    size: 44,
                    iconSize: 22,
                    radius: 14,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Latest check-in', style: textTheme.titleMedium),
                        const SizedBox(height: 3),
                        Text(
                          latest == null
                              ? 'You selected: $mood'
                              : 'You selected: ${latest.mood}${latest.hasJournal ? ' (journal saved privately)' : ''}',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: AppColors.lavenderDeep),
                ],
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('open-mood-history'),
              onPressed: () => context.push('/mood-history'),
              icon: const Icon(Icons.insights_rounded, size: 18),
              label: const Text('View mood history (weekly & monthly)'),
            ),
          ],
        ),
      ),
    );
  }
}
