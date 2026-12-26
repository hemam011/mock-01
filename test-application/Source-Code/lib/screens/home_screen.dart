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
    (
      title: 'Wellness library',
      subtitle: 'Articles for stress, exams & more',
      icon: Icons.library_books_rounded,
      bg: AppColors.blueSoft,
      fg: AppColors.blueAccent,
      route: '/resources',
      cta: 'Read',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final selectedMood = ref.watch(selectedMoodProvider);
    final appointments = ref.watch(appointmentsProvider);
    final checkIns = ref.watch(moodCheckInsProvider);
    final latest = checkIns.isNotEmpty ? checkIns.first : null;
    final session =
        sessionProfile.value ??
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
                          selected:
                              (latest?.mood ?? selectedMood) == option.label,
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
                                const Icon(
                                  Icons.lock_outline_rounded,
                                  size: 16,
                                  color: AppColors.muted,
                                ),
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
                                Text(
                                  moodOptionFor(latest.mood).emoji,
                                  style: const TextStyle(fontSize: 20),
                                ),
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
                        Text(
                          'A safe, anonymous space',
                          style: textTheme.titleMedium,
                        ),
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
              action: TextButton(
                key: const Key('resources-browse-all'),
                onPressed: () => context.push('/resources'),
                child: const Text('Browse all'),
              ),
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
              action: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    key: const Key('appointments-view-all'),
                    onPressed: () => context.push('/appointments'),
                    child: const Text('View all'),
                  ),
                  TextButton(
                    onPressed: () => _openBookingSheet(context, ref),
                    child: const Text('Add'),
                  ),
                ],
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
            else ...[
              for (final appt in appointments) ...[
                _AppointmentCard(
                  appointment: appt,
                  onManage: () => context.push('/appointments'),
                  onCancel: () async {
                    await ref
                        .read(appointmentsProvider.notifier)
                        .requestCancel(appt.id);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Local demo notification: cancellation request saved on this device. No counsellor was notified.',
                        ),
                      ),
                    );
                  },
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
    // Full booking page: counsellor type, date, time slot, private booking ID.
    context.push('/booking');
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
                    Text(
                      greeting,
                      style: textTheme.displayLarge?.copyWith(fontSize: 30),
                    ),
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
  const _AppointmentCard({
    required this.appointment,
    required this.onManage,
    required this.onCancel,
  });

  final Appointment appointment;
  final VoidCallback onManage;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isCounselling = appointment.type == AppointmentType.counselling;
    final color = isCounselling ? AppColors.lavenderDeep : AppColors.mintDeep;
    final soft = isCounselling ? AppColors.lavenderSoft : AppColors.mintSoft;
    final icon = isCounselling ? Icons.chat_bubble_rounded : Icons.spa_rounded;

    return AppCard(
      padding: const EdgeInsets.all(16),
      onTap: onManage,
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
                    Text(
                      appointment.bookingId != null
                          ? '${appointment.subtitle} • ID: ${appointment.bookingId}'
                          : appointment.subtitle,
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              if (appointment.anonymous)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.mintSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.lock_rounded,
                        size: 11,
                        color: AppColors.mintDeep,
                      ),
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
              Wrap(
                spacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Icon(Icons.schedule_rounded, size: 16, color: color),
                  Text(
                    appointment.whenLabel,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Icon(
                    Icons.place_rounded,
                    size: 16,
                    color: AppColors.blueAccent,
                  ),
                  Text(appointment.channel, style: textTheme.bodyMedium),
                ],
              ),
              TextButton(
                key: Key('appointment-manage-${appointment.id}'),
                onPressed: onManage,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.lavenderDeep,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Manage'),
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
