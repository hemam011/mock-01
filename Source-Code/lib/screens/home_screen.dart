import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../state/calm_state.dart';
import '../state/session_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';
import 'mood_checkin_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const _resources = [
    (
      title: 'Guided breathing',
      subtitle: '2â€“5 minute resets',
      icon: Icons.air_rounded,
      bg: AppColors.mintSoft,
      fg: AppColors.mintDeep,
      route: '/breathe',
      cta: 'Open',
    ),
    (
      title: 'Mood insights',
      subtitle: 'Notice gentle patterns',
      icon: Icons.insights_rounded,
      bg: AppColors.blueSoft,
      fg: AppColors.blueAccent,
      route: '/insights',
      cta: 'View',
    ),
    (
      title: 'Quiet campus spaces',
      subtitle: 'Find a place to pause',
      icon: Icons.park_rounded,
      bg: AppColors.lavenderSoft,
      fg: AppColors.lavenderDeep,
      route: '/profile',
      cta: 'Explore',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final selectedMood = ref.watch(selectedMoodProvider);
    final appointments = ref.watch(appointmentsProvider);
    final checkIns = ref.watch(moodCheckInsProvider);
    final latest = checkIns.isNotEmpty ? checkIns.first : null;
    final session = sessionProfile.value ??
        const SessionProfile(role: SessionRole.anonymous);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _HeroBanner(textTheme: textTheme, session: session),
            const SizedBox(height: 24),
            SectionHeading(
              title: 'Mood check-in',
              subtitle: 'How are you feeling right now? No right answer.',
              action: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: () => context.push('/mood-history'),
                    child: const Text('History'),
                  ),
                  TextButton(
                    onPressed: () => context.push('/mood-checkin'),
                    child: const Text('Open'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AppCard(
              padding: const EdgeInsets.all(16),
              onTap: () => context.push('/mood-checkin'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final option in moodOptions)
                        _MoodChip(
                          option: option,
                          selected: (latest?.mood ?? selectedMood) == option.label,
                          onTap: () => context.push(
                            '/mood-checkin?mood=${Uri.encodeComponent(option.label)}',
                          ),
                        ),
                    ],
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: latest == null
                        ? Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Row(
                              children: [
                                const Icon(Icons.lock_outline_rounded,
                                    size: 16, color: AppColors.muted),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Tap a mood to check in privately â€” saved only on this device.',
                                    key: const ValueKey('mood-empty'),
                                    style: textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Container(
                            key: ValueKey(latest.id),
                            margin: const EdgeInsets.only(top: 14),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.mintSoft,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.mint),
                            ),
                            child: Row(
                              children: [
                                Text(moodOptionFor(latest.mood).emoji,
                                    style: const TextStyle(fontSize: 20)),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Checked in as ${latest.mood}.${latest.hasJournal ? ' Journal saved privately.' : ''}',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: AppColors.mintDeep,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => context.go('/insights'),
                                  child: const Text('See insights'),
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            SectionHeading(
              title: 'Anonymous counselling',
              subtitle: 'Book a private conversation â€” no name needed',
              action: TextButton.icon(
                onPressed: () => _openBookingSheet(context, ref),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Book'),
              ),
            ),
            const SizedBox(height: 14),
            AppCard(
              color: AppColors.lavenderSoft,
              borderColor: AppColors.lavender.withValues(alpha: 0.45),
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const IconBadge(
                    icon: Icons.lock_rounded,
                    background: AppColors.white,
                    foreground: AppColors.lavenderDeep,
                    size: 52,
                    iconSize: 24,
                    radius: 17,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('A safe, anonymous space',
                            style: textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Talk with a campus counsellor by private chat or in person. Your identity stays yours.',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const Key('book-counselling'),
              onPressed: () => _openBookingSheet(context, ref),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.lavenderDeep,
                foregroundColor: AppColors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.event_available_rounded),
              label: const Text('Book anonymous counselling'),
            ),
            const SizedBox(height: 26),
            SectionHeading(
              title: 'Wellness resources',
              subtitle: 'Small tools you can use anytime',
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < _resources.length; i++) ...[
              _ResourceTile(
                title: _resources[i].title,
                subtitle: _resources[i].subtitle,
                icon: _resources[i].icon,
                background: _resources[i].bg,
                foreground: _resources[i].fg,
                cta: _resources[i].cta,
                onTap: () => context.go(_resources[i].route),
              ),
              if (i != _resources.length - 1) const SizedBox(height: 12),
            ],
            const SizedBox(height: 26),
            SectionHeading(
              title: 'Your appointments',
              subtitle: 'Upcoming support and wellbeing moments',
              action: TextButton(
                onPressed: () => _openBookingSheet(context, ref),
                child: const Text('Add'),
              ),
            ),
            const SizedBox(height: 14),
            if (appointments.isEmpty)
              AppCard(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    const IconBadge(
                      icon: Icons.event_note_rounded,
                      background: AppColors.blueSoft,
                      foreground: AppColors.blueAccent,
                    ),
                    const SizedBox(height: 12),
                    Text('No appointments yet', style: textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Book an anonymous counselling or wellness session when you\'re ready.',
                      style: textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ...[
                for (final appt in appointments) ...[
                  _AppointmentCard(
                    appointment: appt,
                    onCancel: () => ref
                        .read(appointmentsProvider.notifier)
                        .remove(appt.id),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
          ],
        ),
      ),
    );
  }

  void _openBookingSheet(BuildContext context, WidgetRef ref) {
    final messenger = ScaffoldMessenger.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => _BookingSheet(
        onBooked: (appointment) {
          ref.read(appointmentsProvider.notifier).add(appointment);
          Navigator.of(sheetContext).pop();
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                appointment.type == AppointmentType.counselling
                    ? 'Anonymous counselling booked for ${appointment.whenLabel}.'
                    : 'Wellness session booked for ${appointment.whenLabel}.',
              ),
              backgroundColor: AppColors.lavenderDeep,
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.textTheme, required this.session});

  final TextTheme textTheme;
  final SessionProfile session;

  @override
  Widget build(BuildContext context) {
    final greeting = session.isAnonymous
        ? 'Welcome, friend'
        : 'Welcome${session.displayName?.trim().isNotEmpty == true ? ', ${session.displayName!.trim().split(' ').first}' : ''}';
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        session.isAnonymous
                            ? 'ANONYMOUS & PRIVATE'
                            : session.isCounsellor
                                ? 'COUNSELLOR SPACE'
                                : 'STUDENT SPACE',
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.white,
                          fontSize: 10.5,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(greeting, style: textTheme.displayLarge?.copyWith(fontSize: 30)),
                    const SizedBox(height: 8),
                    Text(
                      'Check in, find support, and take a calm moment â€” on your terms.',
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

class _MoodChip extends StatelessWidget {
  const _MoodChip({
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
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? option.soft : AppColors.canvas,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? option.color : AppColors.border,
              width: selected ? 1.4 : 0.8,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(option.emoji, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 7),
              Text(
                option.label,
                style: textTheme.titleMedium?.copyWith(
                  fontSize: 13.5,
                  color: selected ? option.color : AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResourceTile extends StatelessWidget {
  const _ResourceTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.cta,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color background;
  final Color foreground;
  final String cta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      onTap: onTap,
      child: Row(
        children: [
          IconBadge(
            icon: icon,
            background: background,
            foreground: foreground,
            size: 46,
            iconSize: 22,
            radius: 15,
          ),
          const SizedBox(width: 14),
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              cta,
              style: textTheme.labelMedium?.copyWith(color: foreground),
            ),
          ),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right_rounded, color: foreground),
        ],
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({required this.appointment, required this.onCancel});

  final Appointment appointment;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isCounselling = appointment.type == AppointmentType.counselling;
    final color = isCounselling ? AppColors.lavenderDeep : AppColors.mintDeep;
    final soft = isCounselling ? AppColors.lavenderSoft : AppColors.mintSoft;
    final icon =
        isCounselling ? Icons.chat_bubble_rounded : Icons.spa_rounded;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(
                icon: icon,
                background: soft,
                foreground: color,
                size: 44,
                iconSize: 21,
                radius: 14,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(appointment.title, style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(appointment.subtitle, style: textTheme.bodyMedium),
                  ],
                ),
              ),
              if (appointment.anonymous)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.mintSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.lock_rounded,
                          size: 11, color: AppColors.mintDeep),
                      const SizedBox(width: 4),
                      Text(
                        'Anonymous',
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.mintDeep,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.schedule_rounded, size: 16, color: color),
                  const SizedBox(width: 6),
                  Text(
                    appointment.whenLabel,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.place_rounded,
                      size: 16, color: AppColors.blueAccent),
                  const SizedBox(width: 4),
                  Text(appointment.channel, style: textTheme.bodyMedium),
                ],
              ),
              TextButton(
                onPressed: onCancel,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.muted,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BookingSheet extends StatefulWidget {
  const _BookingSheet({required this.onBooked});

  final ValueChanged<Appointment> onBooked;

  @override
  State<_BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<_BookingSheet> {
  AppointmentType _type = AppointmentType.counselling;
  int _slotIndex = 0;
  int _channelIndex = 0;

  static const _counsellingSlots = [
    'Today, 4:30 PM',
    'Tomorrow, 10:00 AM',
    'Tomorrow, 2:00 PM',
    'Fri, 11:30 AM',
  ];
  static const _wellnessSlots = [
    'Today, 5:00 PM',
    'Tomorrow, 8:30 AM',
    'Tomorrow, 1:00 PM',
    'Fri, 3:00 PM',
  ];
  static const _counsellingChannels = [
    (Icons.chat_bubble_rounded, 'Private chat'),
    (Icons.videocam_rounded, 'Video (camera off)'),
    (Icons.meeting_room_rounded, 'In-person, private room'),
  ];
  static const _wellnessChannels = [
    (Icons.self_improvement_rounded, 'Guided session'),
    (Icons.meeting_room_rounded, 'Quiet room B'),
    (Icons.park_rounded, 'Outdoor walk'),
  ];

  List<String> get _slots =>
      _type == AppointmentType.counselling ? _counsellingSlots : _wellnessSlots;
  List<(IconData, String)> get _channels => _type == AppointmentType.counselling
      ? _counsellingChannels
      : _wellnessChannels;

  void _book() {
    final isCounselling = _type == AppointmentType.counselling;
    final appt = Appointment(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: _type,
      title: isCounselling ? 'Anonymous counselling' : 'Wellness session',
      subtitle: isCounselling
          ? 'Private support conversation'
          : 'Time to recharge and reset',
      whenLabel: _slots[_slotIndex.clamp(0, _slots.length - 1)],
      channel: _channels[_channelIndex.clamp(0, _channels.length - 1)].$2,
      anonymous: true,
    );
    widget.onBooked(appt);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final isCounselling = _type == AppointmentType.counselling;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Book a session', style: textTheme.headlineMedium?.copyWith(fontSize: 22)),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.lock_rounded, size: 14, color: AppColors.mintDeep),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Anonymous by default — no personal identification required.',
                    style: textTheme.bodyMedium?.copyWith(color: AppColors.mintDeep),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text('What do you need?', style: textTheme.titleMedium),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _ChoiceCard(
                    key: const Key('booking-type-counselling'),
                    selected: isCounselling,
                    icon: Icons.chat_bubble_rounded,
                    label: 'Anonymous counselling',
                    color: AppColors.lavenderDeep,
                    soft: AppColors.lavenderSoft,
                    onTap: () => setState(() {
                      _type = AppointmentType.counselling;
                      _slotIndex = 0;
                      _channelIndex = 0;
                    }),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ChoiceCard(
                    key: const Key('booking-type-wellness'),
                    selected: !isCounselling,
                    icon: Icons.spa_rounded,
                    label: 'Wellness session',
                    color: AppColors.mintDeep,
                    soft: AppColors.mintSoft,
                    onTap: () => setState(() {
                      _type = AppointmentType.wellness;
                      _slotIndex = 0;
                      _channelIndex = 0;
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text('Choose a time', style: textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _slots.length; i++)
                  ChoiceChip(
                    key: Key('booking-slot-$i'),
                    label: Text(_slots[i]),
                    selected: _slotIndex == i,
                    onSelected: (_) => setState(() => _slotIndex = i),
                    selectedColor: isCounselling
                        ? AppColors.lavenderSoft
                        : AppColors.mintSoft,
                    labelStyle: TextStyle(
                      color: _slotIndex == i
                          ? (isCounselling
                              ? AppColors.lavenderDeep
                              : AppColors.mintDeep)
                          : AppColors.ink,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                    side: BorderSide(
                      color: _slotIndex == i
                          ? (isCounselling ? AppColors.lavender : AppColors.mint)
                          : AppColors.border,
                    ),
                    backgroundColor: AppColors.canvas,
                    showCheckmark: false,
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text(isCounselling ? 'How would you like to talk?' : 'Session format',
                style: textTheme.titleMedium),
            const SizedBox(height: 10),
            for (var i = 0; i < _channels.length; i++) ...[
              _ChannelOption(
                key: Key('booking-channel-$i'),
                icon: _channels[i].$1,
                label: _channels[i].$2,
                selected: _channelIndex == i,
                accent: isCounselling ? AppColors.lavenderDeep : AppColors.mintDeep,
                soft: isCounselling ? AppColors.lavenderSoft : AppColors.mintSoft,
                onTap: () => setState(() => _channelIndex = i),
              ),
              if (i != _channels.length - 1) const SizedBox(height: 8),
            ],
            const SizedBox(height: 22),
            FilledButton.icon(
              key: const Key('booking-confirm'),
              onPressed: _book,
              style: FilledButton.styleFrom(
                backgroundColor:
                    isCounselling ? AppColors.lavenderDeep : AppColors.mintDeep,
                foregroundColor: AppColors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.check_circle_rounded),
              label: Text(isCounselling
                  ? 'Confirm anonymous booking'
                  : 'Confirm wellness session'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    super.key,
    required this.selected,
    required this.icon,
    required this.label,
    required this.color,
    required this.soft,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final Color color;
  final Color soft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? soft : AppColors.canvas,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? color : AppColors.border,
              width: selected ? 1.4 : 0.8,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? color : AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChannelOption extends StatelessWidget {
  const _ChannelOption({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.accent,
    required this.soft,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Color accent;
  final Color soft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? soft : AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? accent : AppColors.border),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: accent),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: AppColors.ink,
                  ),
                ),
              ),
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                size: 20,
                color: selected ? accent : AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}


