import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/counsellor_view.dart';
import '../state/calm_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';

/// Counsellor-only session management: scheduled/completed sessions, status
/// updates and weekly availability. Uses the identity-free [CounsellorBooking]
/// projection exclusively.
class CounsellorSessionsScreen extends ConsumerStatefulWidget {
  const CounsellorSessionsScreen({super.key});

  @override
  ConsumerState<CounsellorSessionsScreen> createState() =>
      _CounsellorSessionsScreenState();
}

class _CounsellorSessionsScreenState
    extends ConsumerState<CounsellorSessionsScreen> {
  AppointmentStatus _tab = AppointmentStatus.confirmed;
  late int _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now().weekday;
  }

  Future<void> _updateStatus(
    String id,
    AppointmentStatus status,
    String message,
  ) async {
    try {
      await ref
          .read(appointmentsProvider.notifier)
          .updateStatusAsCounsellor(id, status);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Local demo notification: $message No backend notification was sent.',
          ),
        ),
      );
    } on StateError catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Counsellor authorisation required.'),
          backgroundColor: AppColors.lavenderDeep,
        ),
      );
    }
  }

  Future<void> _setAccepting(bool value) async {
    try {
      await ref
          .read(counsellorAvailabilityProvider.notifier)
          .setAcceptingRequests(value);
    } on StateError catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Counsellor authorisation required.'),
          backgroundColor: AppColors.lavenderDeep,
        ),
      );
    }
  }

  Future<void> _toggleSlot(int weekday, String slot) async {
    try {
      await ref
          .read(counsellorAvailabilityProvider.notifier)
          .toggleSlot(weekday, slot);
    } on StateError catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Counsellor authorisation required.'),
          backgroundColor: AppColors.lavenderDeep,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bookings = counsellorBookingsFrom(ref.watch(appointmentsProvider));
    final availability = ref.watch(counsellorAvailabilityProvider);
    final visible = bookings.where((b) => b.status == _tab).toList();
    final selectedDayName = counsellorDays[_selectedDay - 1];

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    key: const Key('counsellor-sessions-back'),
                    onPressed: () => context.go('/counsellor'),
                    icon: const Icon(Icons.arrow_back_rounded),
                    tooltip: 'Back to workspace',
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Session management',
                      style: textTheme.headlineMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'Update session status and set your available hours.',
                  style: textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: 14),
              AppCard(
                color: AppColors.mintSoft.withValues(alpha: 0.55),
                borderColor: AppColors.mint,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(
                      Icons.shield_rounded,
                      size: 18,
                      color: AppColors.mintDeep,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Anonymous by default. Only private booking IDs and session logistics are visible here.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              SectionHeading(
                title: 'Sessions',
                subtitle: 'Choose a status to manage',
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  _StatusChip(
                    key: const Key('counsellor-sessions-tab-scheduled'),
                    label:
                        'Scheduled (${bookings.where((b) => b.status == AppointmentStatus.confirmed).length})',
                    selected: _tab == AppointmentStatus.confirmed,
                    selectedColor: AppColors.mintSoft,
                    selectedTextColor: AppColors.mintDeep,
                    onTap: () =>
                        setState(() => _tab = AppointmentStatus.confirmed),
                  ),
                  _StatusChip(
                    key: const Key('counsellor-sessions-tab-completed'),
                    label:
                        'Completed (${bookings.where((b) => b.status == AppointmentStatus.completed).length})',
                    selected: _tab == AppointmentStatus.completed,
                    selectedColor: AppColors.blueSoft,
                    selectedTextColor: AppColors.blueAccent,
                    onTap: () =>
                        setState(() => _tab = AppointmentStatus.completed),
                  ),
                  _StatusChip(
                    key: const Key('counsellor-sessions-tab-cancelled'),
                    label:
                        'Cancelled (${bookings.where((b) => b.status == AppointmentStatus.cancelled).length})',
                    selected: _tab == AppointmentStatus.cancelled,
                    selectedColor: AppColors.lavenderSoft,
                    selectedTextColor: AppColors.lavenderDeep,
                    onTap: () =>
                        setState(() => _tab = AppointmentStatus.cancelled),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (visible.isEmpty)
                AppCard(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      IconBadge(
                        icon: Icons.event_outlined,
                        background: AppColors.blueSoft,
                        foreground: AppColors.blueAccent,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No ${_tab.name} sessions',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Session status changes appear here immediately.',
                        style: textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                for (final booking in visible) ...[
                  _SessionCard(
                    key: Key('counsellor-session-${booking.id}'),
                    booking: booking,
                    onComplete: () => _updateStatus(
                      booking.id,
                      AppointmentStatus.completed,
                      'Session marked completed for ${booking.bookingId}.',
                    ),
                    onCancel: () => _updateStatus(
                      booking.id,
                      AppointmentStatus.cancelled,
                      'Session cancelled for ${booking.bookingId}.',
                    ),
                    onReopen: () => _updateStatus(
                      booking.id,
                      AppointmentStatus.confirmed,
                      'Session restored to scheduled for ${booking.bookingId}.',
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              const SizedBox(height: 24),
              const Divider(height: 1),
              const SizedBox(height: 18),
              SectionHeading(
                title: 'Your availability',
                subtitle: 'Controls which slots anonymous booking offers',
              ),
              const SizedBox(height: 12),
              AppCard(
                key: const Key('counsellor-availability-card'),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Accepting new requests',
                                style: textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                availability.acceptingRequests
                                    ? 'Students can book available slots'
                                    : 'Booking is paused until you turn this on',
                                style: textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          key: const Key('availability-accepting'),
                          activeThumbColor: AppColors.mintDeep,
                          activeTrackColor: AppColors.mint,
                          value: availability.acceptingRequests,
                          onChanged: _setAccepting,
                        ),
                      ],
                    ),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    Text('Choose a day', style: textTheme.titleMedium),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var day = 1; day <= 7; day++)
                          ChoiceChip(
                            key: Key('availability-day-$day'),
                            label: Text(counsellorDays[day - 1]),
                            selected: _selectedDay == day,
                            selectedColor: AppColors.lavenderSoft,
                            onSelected: (_) =>
                                setState(() => _selectedDay = day),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Available slots on $selectedDayName',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap to toggle. Disabled slots are hidden from booking.',
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (var i = 0; i < counsellorSlots.length; i++)
                          ChoiceChip(
                            key: Key('availability-slot-$i'),
                            label: Text(counsellorSlots[i]),
                            selected: availability.enabledSlots.contains(
                              availabilityKey(_selectedDay, counsellorSlots[i]),
                            ),
                            selectedColor: AppColors.mintSoft,
                            onSelected: (_) =>
                                _toggleSlot(_selectedDay, counsellorSlots[i]),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    super.key,
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.selectedTextColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color selectedColor;
  final Color selectedTextColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ChoiceChip(
      key: key,
      label: Text(
        label,
        style: textTheme.labelMedium?.copyWith(
          color: selected ? selectedTextColor : AppColors.ink,
        ),
      ),
      selected: selected,
      selectedColor: selectedColor,
      showCheckmark: false,
      onSelected: (_) => onTap(),
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({
    super.key,
    required this.booking,
    required this.onComplete,
    required this.onCancel,
    required this.onReopen,
  });

  final CounsellorBooking booking;
  final VoidCallback onComplete;
  final VoidCallback onCancel;
  final VoidCallback onReopen;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (Color color, Color soft, String label) = switch (booking.status) {
      AppointmentStatus.confirmed => (
        AppColors.mintDeep,
        AppColors.mintSoft,
        'Scheduled',
      ),
      AppointmentStatus.completed => (
        AppColors.blueAccent,
        AppColors.blueSoft,
        'Completed',
      ),
      AppointmentStatus.cancelled => (
        AppColors.lavenderDeep,
        AppColors.lavenderSoft,
        'Cancelled',
      ),
      _ => (AppColors.lavenderDeep, AppColors.lavenderSoft, 'Pending'),
    };

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(
                icon: Icons.event_available_rounded,
                background: soft,
                foreground: color,
                size: 42,
                iconSize: 21,
                radius: 14,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Anonymous counselling', style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      booking.bookingId,
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: soft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  label,
                  style: textTheme.labelMedium?.copyWith(color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          _DetailRow('Support type', booking.counsellorType, textTheme),
          const SizedBox(height: 8),
          _DetailRow('When', booking.whenLabel, textTheme),
          const SizedBox(height: 8),
          _DetailRow('Channel', booking.channel, textTheme),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (booking.status == AppointmentStatus.confirmed) ...[
                FilledButton.icon(
                  key: Key('counsellor-mark-completed-${booking.id}'),
                  onPressed: onComplete,
                  icon: const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 17,
                  ),
                  label: const Text('Mark completed'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.mintDeep,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                ),
                OutlinedButton(
                  key: Key('counsellor-mark-cancelled-${booking.id}'),
                  onPressed: onCancel,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.muted,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: const Text('Cancel session'),
                ),
              ] else
                OutlinedButton.icon(
                  key: Key('counsellor-reopen-${booking.id}'),
                  onPressed: onReopen,
                  icon: const Icon(Icons.restore_rounded, size: 17),
                  label: const Text('Restore to scheduled'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.mintDeep,
                    side: const BorderSide(color: AppColors.mint),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Identity: anonymous • only this private ID is shared',
            style: textTheme.labelMedium?.copyWith(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value, this.textTheme);

  final String label;
  final String value;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
        ),
        Expanded(
          child: Text(
            value,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
