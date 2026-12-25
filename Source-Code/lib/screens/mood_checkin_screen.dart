import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../state/calm_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';

class MoodOption {
  const MoodOption({
    required this.label,
    required this.emoji,
    required this.icon,
    required this.color,
    required this.soft,
    required this.message,
  });

  final String label;
  final String emoji;
  final IconData icon;
  final Color color;
  final Color soft;
  final String message;
}

const moodOptions = <MoodOption>[
  MoodOption(
    label: 'Very happy',
    emoji: '😄',
    icon: Icons.sentiment_very_satisfied_rounded,
    color: AppColors.mintDeep,
    soft: AppColors.mintSoft,
    message: 'So glad you are feeling bright today.',
  ),
  MoodOption(
    label: 'Happy',
    emoji: '🙂',
    icon: Icons.sentiment_satisfied_alt_rounded,
    color: AppColors.blueAccent,
    soft: AppColors.blueSoft,
    message: 'A good moment is worth noticing.',
  ),
  MoodOption(
    label: 'Neutral',
    emoji: '😐',
    icon: Icons.sentiment_neutral_rounded,
    color: AppColors.lavenderDeep,
    soft: AppColors.lavenderSoft,
    message: 'Just being here is enough.',
  ),
  MoodOption(
    label: 'Sad',
    emoji: '😔',
    icon: Icons.sentiment_dissatisfied_rounded,
    color: Color(0xFF7A8DB8),
    soft: Color(0xFFEDF2FA),
    message: 'It is okay to feel low. Be gentle with yourself.',
  ),
  MoodOption(
    label: 'Stressed',
    emoji: '😣',
    icon: Icons.sentiment_very_dissatisfied_rounded,
    color: Color(0xFFC07A8A),
    soft: Color(0xFFFBEFF2),
    message: 'That sounds heavy. A small pause can help.',
  ),
];

MoodOption moodOptionFor(String label) {
  return moodOptions.firstWhere(
    (m) => m.label == label,
    orElse: () => moodOptions[2],
  );
}

class MoodCheckInScreen extends ConsumerStatefulWidget {
  const MoodCheckInScreen({super.key, this.initialMood});

  final String? initialMood;

  @override
  ConsumerState<MoodCheckInScreen> createState() => _MoodCheckInScreenState();
}

class _MoodCheckInScreenState extends ConsumerState<MoodCheckInScreen> {
  String? _selected;
  final _journalController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialMood;
  }

  @override
  void dispose() {
    _journalController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final mood = _selected;
    if (mood == null || _saving) return;
    setState(() => _saving = true);
    await ref.read(moodCheckInsProvider.notifier).addCheckIn(
          mood: mood,
          journal: _journalController.text,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Check-in saved privately on this device.'),
        backgroundColor: AppColors.lavenderDeep,
        behavior: SnackBarBehavior.floating,
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final recent = ref.watch(moodCheckInsProvider);
    final selectedOption = _selected == null ? null : moodOptionFor(_selected!);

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
                    child: Text('Mood check-in', style: textTheme.headlineMedium),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'How are you feeling right now? There is no right answer.',
                  style: textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: 18),
              AppCard(
                color: AppColors.lavenderSoft,
                borderColor: AppColors.lavender.withValues(alpha: 0.35),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const IconBadge(
                      icon: Icons.lock_rounded,
                      background: AppColors.white,
                      foreground: AppColors.lavenderDeep,
                      size: 42,
                      iconSize: 20,
                      radius: 14,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Private to this device. Your check-ins and notes are saved locally and never shared.',
                        style: textTheme.bodyMedium?.copyWith(color: AppColors.ink),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text('Choose a mood', style: textTheme.titleLarge),
              const SizedBox(height: 12),
              for (final option in moodOptions) ...[
                _MoodOptionTile(
                  option: option,
                  selected: _selected == option.label,
                  onTap: () => setState(() => _selected = option.label),
                ),
                const SizedBox(height: 10),
              ],
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: selectedOption == null
                    ? const SizedBox.shrink()
                    : Container(
                        key: ValueKey(selectedOption.label),
                        margin: const EdgeInsets.only(top: 6, bottom: 4),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: selectedOption.soft,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: selectedOption.color.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(selectedOption.emoji,
                                style: const TextStyle(fontSize: 22)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                selectedOption.message,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 20),
              Text('Journal (optional)', style: textTheme.titleLarge),
              const SizedBox(height: 6),
              Text(
                'Add a few words about what is on your mind. You can leave this blank.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('mood-journal'),
                controller: _journalController,
                minLines: 4,
                maxLines: 7,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'What made you feel this way? (optional)',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('save-checkin'),
                onPressed: _selected == null || _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.lavenderDeep,
                  foregroundColor: AppColors.white,
                  disabledBackgroundColor: AppColors.border,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      )
                    : const Icon(Icons.lock_rounded, size: 18),
                label: Text(_saving ? 'Saving privately...' : 'Save check-in privately'),
              ),
              const SizedBox(height: 26),
              SectionHeading(
                title: 'Recent check-ins',
                subtitle: 'Stored privately on this device',
              ),
              const SizedBox(height: 12),
              if (recent.isEmpty)
                AppCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const IconBadge(
                        icon: Icons.favorite_border_rounded,
                        background: AppColors.blueSoft,
                        foreground: AppColors.blueAccent,
                      ),
                      const SizedBox(height: 10),
                      Text('No check-ins yet', style: textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Your saved moods and notes will appear here.',
                        style: textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                for (final entry in recent.take(10)) ...[
                  _CheckInTile(entry: entry),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MoodOptionTile extends StatelessWidget {
  const _MoodOptionTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final MoodOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key('mood-${option.label.toLowerCase().replaceAll(' ', '-')}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: selected ? option.soft : AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? option.color : AppColors.border,
              width: selected ? 1.4 : 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.lavenderDeep.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: selected ? AppColors.white : option.soft,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(option.emoji, style: const TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  option.label,
                  style: textTheme.titleMedium?.copyWith(
                    color: selected ? option.color : AppColors.ink,
                    fontSize: 16,
                  ),
                ),
              ),
              Icon(
                selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                color: selected ? option.color : AppColors.border,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckInTile extends ConsumerWidget {
  const _CheckInTile({required this.entry});

  final MoodCheckIn entry;

  String _format(DateTime dt) {
    final local = dt.toLocal();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final min = local.minute.toString().padLeft(2, '0');
    final ampm = local.hour >= 12 ? 'PM' : 'AM';
    return '${months[local.month - 1]} ${local.day}, $hour:$min $ampm';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final option = moodOptionFor(entry.mood);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: option.soft,
              borderRadius: BorderRadius.circular(13),
            ),
            alignment: Alignment.center,
            child: Text(option.emoji, style: const TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(entry.mood, style: textTheme.titleMedium),
                    ),
                    Text(_format(entry.createdAt), style: textTheme.labelMedium),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  entry.hasJournal
                      ? entry.journal
                      : 'No journal note — mood saved privately.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: entry.hasJournal ? AppColors.ink : AppColors.muted,
                    fontStyle:
                        entry.hasJournal ? FontStyle.normal : FontStyle.italic,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Delete check-in',
            onPressed: () => ref.read(moodCheckInsProvider.notifier).delete(entry.id),
            icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
