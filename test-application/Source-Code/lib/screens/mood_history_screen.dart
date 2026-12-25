import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../state/calm_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';
import 'mood_checkin_screen.dart';

enum _MoodPeriod { weekly, monthly }

class MoodHistoryScreen extends ConsumerStatefulWidget {
  const MoodHistoryScreen({super.key});

  @override
  ConsumerState<MoodHistoryScreen> createState() => _MoodHistoryScreenState();
}

class _MoodHistoryScreenState extends ConsumerState<MoodHistoryScreen> {
  _MoodPeriod _period = _MoodPeriod.weekly;

  static const _scoreForMood = {
    'Very happy': 5.0,
    'Happy': 4.0,
    'Neutral': 3.0,
    'Sad': 2.0,
    'Stressed': 1.0,
  };

  static const _labelForScore = {
    5: 'Very happy',
    4: 'Happy',
    3: 'Neutral',
    2: 'Sad',
    1: 'Stressed',
  };

  double _score(String mood) => _scoreForMood[mood] ?? 3.0;

  DateTime _dayOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  List<MoodCheckIn> _inPeriod(List<MoodCheckIn> all) {
    final now = DateTime.now();
    final cutoff = _period == _MoodPeriod.weekly
        ? _dayOnly(now).subtract(const Duration(days: 6))
        : _dayOnly(now).subtract(const Duration(days: 29));
    return all.where((e) => !_dayOnly(e.createdAt).isBefore(cutoff)).toList();
  }

  List<_ChartPoint> _weeklyPoints(List<MoodCheckIn> entries) {
    final now = DateTime.now();
    final today = _dayOnly(now);
    final byDay = <DateTime, List<MoodCheckIn>>{};
    for (final e in entries) {
      final day = _dayOnly(e.createdAt);
      byDay.putIfAbsent(day, () => []).add(e);
    }
    return List.generate(7, (i) {
      final day = today.subtract(Duration(days: 6 - i));
      final dayEntries = byDay[day] ?? const [];
      final avg = dayEntries.isEmpty
          ? null
          : dayEntries.map((e) => _score(e.mood)).reduce((a, b) => a + b) /
              dayEntries.length;
      const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return _ChartPoint(
        label: labels[day.weekday - 1],
        value: avg,
        count: dayEntries.length,
      );
    });
  }

  List<_ChartPoint> _monthlyPoints(List<MoodCheckIn> entries) {
    final now = DateTime.now();
    final today = _dayOnly(now);
    // 4 buckets of 7 days, oldest -> newest (last 28 days) + current week partial = 30 days window shown as 4 weeks
    final buckets = List.generate(4, (_) => <MoodCheckIn>[]);
    for (final e in entries) {
      final day = _dayOnly(e.createdAt);
      final diff = today.difference(day).inDays;
      if (diff < 0 || diff > 29) continue;
      final bucketFromEnd = (diff / 7).floor().clamp(0, 3); // 0 = this week
      final index = 3 - bucketFromEnd;
      buckets[index].add(e);
    }
    return List.generate(4, (i) {
      final items = buckets[i];
      final avg = items.isEmpty
          ? null
          : items.map((e) => _score(e.mood)).reduce((a, b) => a + b) /
              items.length;
      final start = today.subtract(Duration(days: 7 * (3 - i) + 6));
      final end = today.subtract(Duration(days: 7 * (3 - i)));
      final label = i == 3 ? 'This week' : '${start.month}/${start.day}';
      return _ChartPoint(label: label, value: avg, count: items.length, rangeEnd: end);
    });
  }

  String? _mostCommonMood(List<MoodCheckIn> entries) {
    if (entries.isEmpty) return null;
    final counts = <String, int>{};
    for (final e in entries) {
      counts[e.mood] = (counts[e.mood] ?? 0) + 1;
    }
    var best = entries.first.mood;
    for (final e in counts.entries) {
      if (e.value > (counts[best] ?? 0)) best = e.key;
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final all = ref.watch(moodCheckInsProvider);
    final periodEntries = _inPeriod(all);
    final points = _period == _MoodPeriod.weekly
        ? _weeklyPoints(periodEntries)
        : _monthlyPoints(periodEntries);
    final mostCommon = _mostCommonMood(periodEntries);
    final mostCommonOption = mostCommon == null ? null : moodOptionFor(mostCommon);
    final avg = periodEntries.isEmpty
        ? null
        : periodEntries.map((e) => _score(e.mood)).reduce((a, b) => a + b) /
            periodEntries.length;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                    tooltip: 'Back',
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text('Mood history', style: textTheme.headlineMedium),
                  ),
                  TextButton.icon(
                    onPressed: () => context.push('/mood-checkin'),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Check in'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'Your private mood patterns, saved only on this device.',
                  style: textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: 16),
              _PeriodToggle(
                period: _period,
                onChanged: (p) => setState(() => _period = p),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      icon: Icons.favorite_rounded,
                      iconBg: AppColors.mintSoft,
                      iconFg: AppColors.mintDeep,
                      value: '${periodEntries.length}',
                      label: _period == _MoodPeriod.weekly
                          ? 'Check-ins this week'
                          : 'Check-ins this month',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryCard(
                      icon: mostCommonOption?.icon ?? Icons.mood_rounded,
                      iconBg: mostCommonOption?.soft ?? AppColors.lavenderSoft,
                      iconFg: mostCommonOption?.color ?? AppColors.lavenderDeep,
                      value: mostCommon ?? '—',
                      label: 'Most common mood',
                      valueFontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SectionHeading(
                title: _period == _MoodPeriod.weekly
                    ? 'Weekly mood chart'
                    : 'Monthly mood chart',
                subtitle: _period == _MoodPeriod.weekly
                    ? 'Last 7 days (average per day)'
                    : 'Last 30 days (average per week)',
              ),
              const SizedBox(height: 12),
              AppCard(
                padding: const EdgeInsets.fromLTRB(14, 20, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 220,
                      child: _MoodChart(points: points),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      children: [
                        _LegendDot(color: AppColors.mintDeep, label: 'Very happy'),
                        _LegendDot(color: AppColors.blueAccent, label: 'Happy'),
                        _LegendDot(color: AppColors.lavender, label: 'Neutral'),
                        _LegendDot(color: const Color(0xFF7A8DB8), label: 'Sad'),
                        _LegendDot(color: const Color(0xFFC07A8A), label: 'Stressed'),
                      ],
                    ),
                    if (avg != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        'Average mood: ${_labelForScore[avg.round()] ?? 'Neutral'}',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.lavenderDeep,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                color: AppColors.blueSoft.withValues(alpha: 0.45),
                borderColor: AppColors.lightBlue,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(Icons.lock_rounded,
                        size: 18, color: AppColors.blueAccent),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Your mood history is private. No name, email, or personal identification is stored or required.',
                        style: textTheme.bodyMedium?.copyWith(color: AppColors.ink),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SectionHeading(
                title: 'Saved check-ins',
                subtitle: periodEntries.isEmpty
                    ? 'No check-ins in this period yet'
                    : '${periodEntries.length} check-in${periodEntries.length == 1 ? '' : 's'} in this ${_period == _MoodPeriod.weekly ? 'week' : 'month'}',
              ),
              const SizedBox(height: 12),
              if (periodEntries.isEmpty)
                AppCard(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      const IconBadge(
                        icon: Icons.history_rounded,
                        background: AppColors.lavenderSoft,
                        foreground: AppColors.lavenderDeep,
                      ),
                      const SizedBox(height: 10),
                      Text('No check-ins yet', style: textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        'When you save a mood check-in, it will appear here privately.',
                        style: textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => context.push('/mood-checkin'),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Do a check-in'),
                      ),
                    ],
                  ),
                )
              else
                for (final entry in periodEntries) ...[
                  _HistoryEntryCard(entry: entry),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ChartPoint {
  const _ChartPoint({
    required this.label,
    required this.value,
    required this.count,
    this.rangeEnd,
  });
  final String label;
  final double? value; // 1-5 or null
  final int count;
  final DateTime? rangeEnd;
}

class _MoodChart extends StatelessWidget {
  const _MoodChart({required this.points});
  final List<_ChartPoint> points;

  static Color _colorFor(double v) {
    if (v >= 4.5) return AppColors.mintDeep;
    if (v >= 3.5) return AppColors.blueAccent;
    if (v >= 2.5) return AppColors.lavender;
    if (v >= 1.5) return const Color(0xFF7A8DB8);
    return const Color(0xFFC07A8A);
  }

  @override
  Widget build(BuildContext context) {
    final spots = <FlSpot>[];
    for (var i = 0; i < points.length; i++) {
      final v = points[i].value;
      if (v != null) spots.add(FlSpot(i.toDouble(), v));
    }

    return LineChart(
      LineChartData(
        minY: 1,
        maxY: 5,
        minX: 0,
        maxX: (points.length - 1).toDouble(),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 1,
          getDrawingHorizontalLine: (value) => const FlLine(
            color: AppColors.border,
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: 1,
              getTitlesWidget: (value, meta) {
                const map = {1: '😣', 2: '😔', 3: '😐', 4: '🙂', 5: '😄'};
                final label = map[value.toInt()];
                if (label == null) return const SizedBox.shrink();
                return Text(label, style: const TextStyle(fontSize: 13));
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= points.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    points[i].label,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppColors.ink,
            getTooltipItems: (touched) => touched.map((t) {
              final p = points[t.x.toInt()];
              final mood = const {1: 'Stressed', 2: 'Sad', 3: 'Neutral', 4: 'Happy', 5: 'Very happy'}[t.y.round()] ?? '';
              return LineTooltipItem(
                '${p.label}\n$mood${p.count > 1 ? ' (${p.count} check-ins)' : ''}',
                const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
              );
            }).toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots.isEmpty ? [const FlSpot(0, 3)] : spots,
            isCurved: true,
            preventCurveOverShooting: true,
            color: AppColors.lavenderDeep,
            barWidth: 3,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
                radius: 4.5,
                color: _colorFor(spot.y),
                strokeWidth: 2,
                strokeColor: AppColors.white,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  AppColors.lavender.withValues(alpha: 0.30),
                  AppColors.mint.withValues(alpha: 0.05),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodToggle extends StatelessWidget {
  const _PeriodToggle({required this.period, required this.onChanged});
  final _MoodPeriod period;
  final ValueChanged<_MoodPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.lavenderSoft.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _toggleItem(context, 'Weekly', _MoodPeriod.weekly, const Key('period-weekly')),
          _toggleItem(context, 'Monthly', _MoodPeriod.monthly, const Key('period-monthly')),
        ],
      ),
    );
  }

  Widget _toggleItem(BuildContext context, String label, _MoodPeriod value, Key key) {
    final selected = period == value;
    return Expanded(
      child: GestureDetector(
        key: key,
        onTap: () => onChanged(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: selected
                ? [BoxShadow(color: AppColors.lavenderDeep.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 2))]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: selected ? AppColors.lavenderDeep : AppColors.muted,
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.value,
    required this.label,
    this.valueFontSize = 22,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String value;
  final String label;
  final double valueFontSize;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(icon: icon, background: iconBg, foreground: iconFg, size: 40, iconSize: 20, radius: 13),
          const SizedBox(height: 12),
          Text(value, style: textTheme.titleLarge?.copyWith(fontSize: valueFontSize), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(label, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _HistoryEntryCard extends StatelessWidget {
  const _HistoryEntryCard({required this.entry});
  final MoodCheckIn entry;

  String _format(DateTime dt) {
    final local = dt.toLocal();
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    const days = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final min = local.minute.toString().padLeft(2, '0');
    final ampm = local.hour >= 12 ? 'PM' : 'AM';
    return '${days[local.weekday - 1]}, ${months[local.month - 1]} ${local.day} · $hour:$min $ampm';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final option = moodOptionFor(entry.mood);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: option.soft, borderRadius: BorderRadius.circular(14)),
            alignment: Alignment.center,
            child: Text(option.emoji, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(entry.mood, style: textTheme.titleMedium?.copyWith(color: option.color))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: AppColors.mintSoft, borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.lock_rounded, size: 10, color: AppColors.mintDeep),
                          const SizedBox(width: 4),
                          Text('Private', style: textTheme.labelMedium?.copyWith(color: AppColors.mintDeep, fontSize: 10)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(_format(entry.createdAt), style: textTheme.labelMedium),
                const SizedBox(height: 6),
                Text(
                  entry.hasJournal ? entry.journal : 'No journal note added.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: entry.hasJournal ? AppColors.ink : AppColors.muted,
                    fontStyle: entry.hasJournal ? FontStyle.normal : FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
