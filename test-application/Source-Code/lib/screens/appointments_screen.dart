import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../state/calm_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';
import '../widgets/upper_case_text_formatter.dart';

/// Private, anonymous view of counselling and wellness sessions.
/// Sessions are grouped by Pending, Confirmed, and Completed status, and can
/// be tracked or managed using only their locally generated private booking ID.
class AppointmentsScreen extends ConsumerStatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  ConsumerState<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends ConsumerState<AppointmentsScreen> {
  static const _slots = [
    '9:00 AM',
    '10:00 AM',
    '11:30 AM',
    '2:00 PM',
    '3:30 PM',
    '4:30 PM',
  ];

  final _trackController = TextEditingController();
  AppointmentStatus _filter = AppointmentStatus.pending;
  Appointment? _tracked;
  String? _trackError;

  @override
  void dispose() {
    _trackController.dispose();
    super.dispose();
  }

  void _trackBooking() {
    final query = _trackController.text.trim().toUpperCase();
    if (query.isEmpty) {
      setState(() {
        _tracked = null;
        _trackError = 'Enter your private booking ID to find a local request.';
      });
      return;
    }
    final match = ref
        .read(appointmentsProvider)
        .cast<Appointment?>()
        .firstWhere(
          (a) => a?.bookingId?.toUpperCase() == query,
          orElse: () => null,
        );
    setState(() {
      _tracked = match;
      _trackError = match == null
          ? 'No request with this ID is saved on this device.'
          : null;
      if (match != null) _filter = match.status;
    });
  }

  void _refreshTracked(String id) {
    if (_tracked?.id != id) return;
    final latest = ref
        .read(appointmentsProvider)
        .cast<Appointment?>()
        .firstWhere((a) => a?.id == id, orElse: () => null);
    setState(() => _tracked = latest);
  }

  Future<void> _requestCancel(Appointment appointment) async {
    await ref.read(appointmentsProvider.notifier).requestCancel(appointment.id);
    _refreshTracked(appointment.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Local demo notification: Cancellation requested${appointment.bookingId != null ? ' for ${appointment.bookingId}' : ''}. '
          'Saved on this device only; no counsellor was notified.',
        ),
      ),
    );
  }

  Future<void> _withdrawRequest(Appointment appointment) async {
    await ref
        .read(appointmentsProvider.notifier)
        .withdrawRequest(appointment.id);
    _refreshTracked(appointment.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Local demo update: request withdrawn on this device.'),
      ),
    );
  }

  Future<void> _acceptSuggested(Appointment appointment) async {
    await ref
        .read(appointmentsProvider.notifier)
        .acceptSuggestedTime(appointment.id);
    _refreshTracked(appointment.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Local demo update: confirmed for ${appointment.suggestedWhenLabel}. Your booking ID stays the same.',
        ),
      ),
    );
  }

  Future<void> _openRescheduleSheet(Appointment appointment) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dates = List.generate(7, (i) => today.add(Duration(days: i)));
    int dateIndex = 0;
    int slotIndex = 1;

    final requestedWhen = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) {
        final textTheme = Theme.of(sheetContext).textTheme;
        return StatefulBuilder(
          builder: (context, setSheetState) => SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 42,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Text('Request a new time', style: textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    'Choose a new date and slot. Your booking ID stays the same.',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  SectionHeading(
                    title: 'Available date',
                    subtitle: 'Next 7 days.',
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 72,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: dates.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 10),
                      itemBuilder: (context, i) {
                        final selected = dateIndex == i;
                        return GestureDetector(
                          key: Key('reschedule-date-$i'),
                          onTap: () => setSheetState(() => dateIndex = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            width: 62,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.lavenderDeep
                                  : AppColors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: selected
                                    ? AppColors.lavenderDeep
                                    : AppColors.border,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              _shortDate(dates[i]),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.35,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? AppColors.white
                                    : AppColors.ink,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 18),
                  SectionHeading(title: 'Time slot'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (var i = 0; i < _slots.length; i++)
                        ChoiceChip(
                          key: Key('reschedule-slot-$i'),
                          label: Text(_slots[i]),
                          selected: slotIndex == i,
                          onSelected: (_) => setSheetState(() => slotIndex = i),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    key: const Key('reschedule-confirm'),
                    onPressed: () => Navigator.of(sheetContext).pop(
                      '${_dateLabel(dates[dateIndex])}, ${_slots[slotIndex]}',
                    ),
                    icon: const Icon(Icons.schedule_rounded, size: 18),
                    label: const Text('Send reschedule request'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (requestedWhen is String && mounted) {
      await ref
          .read(appointmentsProvider.notifier)
          .requestReschedule(appointment.id, whenLabel: requestedWhen);
      _refreshTracked(appointment.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Local demo notification: Reschedule requested for $requestedWhen. No counsellor was notified.',
          ),
        ),
      );
    }
  }

  String _shortDate(DateTime d) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[d.weekday - 1]}\n${d.day}';
  }

  String _dateLabel(DateTime d) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = d.difference(today).inDays;
    final prefix = diff == 0
        ? 'Today'
        : diff == 1
        ? 'Tomorrow'
        : days[d.weekday - 1];
    return '$prefix, ${months[d.month - 1]} ${d.day}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final appointments = ref.watch(appointmentsProvider);
    final remindersEnabled = ref.watch(remindersEnabledProvider);
    final visible = appointments.where((a) => a.status == _filter).toList();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final reminder = remindersEnabled
        ? appointments.cast<Appointment?>().firstWhere((appointment) {
            final date = appointment?.scheduledAt;
            return appointment?.status == AppointmentStatus.confirmed &&
                date != null &&
                !date.isBefore(today) &&
                date.isBefore(today.add(const Duration(days: 2)));
          }, orElse: () => null)
        : null;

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
                    child: Text(
                      'Your appointments',
                      style: textTheme.headlineMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'Track pending, confirmed and completed sessions privately.',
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
                        'Anonymous by default. Use your private booking ID only — no name or student ID needed.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              if (reminder != null) ...[
                AppCard(
                  key: const Key('appointment-local-reminder'),
                  color: AppColors.mintSoft,
                  borderColor: AppColors.mint,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.notifications_active_outlined,
                        color: AppColors.mintDeep,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Local demo reminder: ${reminder.whenLabel}. '
                          'This in-app notice only appears while CalmCampus is open; '
                          'there are no background or server notifications.',
                          key: const Key('appointment-local-reminder-text'),
                          style: textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              AppCard(
                color: AppColors.blueSoft.withValues(alpha: 0.45),
                borderColor: AppColors.lightBlue,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionHeading(
                      title: 'Track with private booking ID',
                      subtitle:
                          'Enter the CC-XXXX-XXXX ID from your confirmation.',
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('appointment-track-id'),
                      controller: _trackController,
                      textCapitalization: TextCapitalization.characters,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(16),
                        const UpperCaseTextFormatter(),
                      ],
                      decoration: InputDecoration(
                        hintText: 'CC-XXXX-XXXX',
                        prefixIcon: const Icon(Icons.search_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        filled: true,
                        fillColor: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      key: const Key('appointment-track-submit'),
                      onPressed: _trackBooking,
                      icon: const Icon(Icons.fact_check_outlined, size: 18),
                      label: const Text('Track booking'),
                    ),
                    if (_trackError != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _trackError!,
                        key: const Key('appointment-track-error'),
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                    if (_tracked != null) ...[
                      const SizedBox(height: 12),
                      _TrackedSummary(
                        appointment: _tracked!,
                        onAcceptSuggested: () => _acceptSuggested(_tracked!),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SectionHeading(
                title: 'Session status',
                subtitle: 'Choose a status to view your requests.',
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  for (final status in AppointmentStatus.values)
                    ChoiceChip(
                      key: Key('appointments-tab-${status.name}'),
                      label: Text(
                        '${_statusLabel(status)} (${appointments.where((a) => a.status == status).length})',
                      ),
                      selected: _filter == status,
                      selectedColor: _statusSoft(status),
                      onSelected: (_) => setState(() => _filter = status),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (visible.isEmpty)
                AppCard(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      IconBadge(
                        icon: _statusIcon(_filter),
                        background: _statusSoft(_filter),
                        foreground: _statusColor(_filter),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No ${_statusLabel(_filter).toLowerCase()} sessions',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Your private requests appear here with no personal identification.',
                        style: textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 14),
                      TextButton.icon(
                        key: const Key('appointments-empty-book'),
                        onPressed: () => context.push('/booking'),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Book anonymous counselling'),
                      ),
                    ],
                  ),
                )
              else
                for (final appointment in visible) ...[
                  _AppointmentStatusCard(
                    appointment: appointment,
                    highlighted: _tracked?.id == appointment.id,
                    onCancel: () => _requestCancel(appointment),
                    onReschedule: () => _openRescheduleSheet(appointment),
                    onWithdraw: () => _withdrawRequest(appointment),
                    onAcceptSuggested: () => _acceptSuggested(appointment),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        ),
      ),
    );
  }

  static String _statusLabel(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.pending:
        return 'Pending';
      case AppointmentStatus.confirmed:
        return 'Confirmed';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.rejected:
        return 'Rejected';
      case AppointmentStatus.cancelled:
        return 'Cancelled';
    }
  }

  static Color _statusColor(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.pending:
        return AppColors.lavenderDeep;
      case AppointmentStatus.confirmed:
        return AppColors.mintDeep;
      case AppointmentStatus.completed:
        return AppColors.blueAccent;
      case AppointmentStatus.rejected:
        return AppColors.muted;
      case AppointmentStatus.cancelled:
        return AppColors.muted;
    }
  }

  static Color _statusSoft(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.pending:
        return AppColors.lavenderSoft;
      case AppointmentStatus.confirmed:
        return AppColors.mintSoft;
      case AppointmentStatus.completed:
        return AppColors.blueSoft;
      case AppointmentStatus.rejected:
        return AppColors.border;
      case AppointmentStatus.cancelled:
        return AppColors.blueSoft;
    }
  }

  static IconData _statusIcon(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.pending:
        return Icons.hourglass_top_rounded;
      case AppointmentStatus.confirmed:
        return Icons.event_available_rounded;
      case AppointmentStatus.completed:
        return Icons.check_circle_rounded;
      case AppointmentStatus.rejected:
        return Icons.cancel_outlined;
      case AppointmentStatus.cancelled:
        return Icons.event_busy_rounded;
    }
  }
}

class _TrackedSummary extends StatelessWidget {
  const _TrackedSummary({
    required this.appointment,
    required this.onAcceptSuggested,
  });

  final Appointment appointment;
  final VoidCallback onAcceptSuggested;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = _AppointmentsScreenState._statusColor(appointment.status);
    final label = _AppointmentsScreenState._statusLabel(appointment.status);
    return Container(
      key: const Key('appointment-tracked-result'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightBlue),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.lock_rounded,
                size: 15,
                color: AppColors.mintDeep,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Found: ${appointment.bookingId}',
                  style: textTheme.titleMedium?.copyWith(color: AppColors.ink),
                ),
              ),
              Container(
                key: const Key('appointment-tracked-status'),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _AppointmentsScreenState._statusSoft(
                    appointment.status,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  label,
                  style: textTheme.labelMedium?.copyWith(color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${appointment.subtitle} • ${appointment.whenLabel} • ${appointment.channel}',
            style: textTheme.bodyMedium,
          ),
          if (appointment.cancelRequested)
            Text(
              'Cancellation requested — awaiting review',
              style: textTheme.bodyMedium?.copyWith(color: color),
            ),
          if (appointment.rescheduleRequested)
            Text(
              'Reschedule requested for ${appointment.requestedWhenLabel} — awaiting review',
              style: textTheme.bodyMedium?.copyWith(color: color),
            ),
          if (appointment.suggestedWhenLabel != null) ...[
            const SizedBox(height: 8),
            Text(
              'Counsellor suggested: ${appointment.suggestedWhenLabel}',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.mintDeep,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              key: Key('accept-suggested-tracked-${appointment.id}'),
              onPressed: onAcceptSuggested,
              child: const Text('Accept suggested time'),
            ),
          ],
          if (appointment.status == AppointmentStatus.rejected)
            Text(
              'This request was declined. No personal details were shared.',
              style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
            ),
        ],
      ),
    );
  }
}

class _AppointmentStatusCard extends StatelessWidget {
  const _AppointmentStatusCard({
    required this.appointment,
    required this.highlighted,
    required this.onCancel,
    required this.onReschedule,
    required this.onWithdraw,
    required this.onAcceptSuggested,
  });

  final Appointment appointment;
  final bool highlighted;
  final VoidCallback onCancel;
  final VoidCallback onReschedule;
  final VoidCallback onWithdraw;
  final VoidCallback onAcceptSuggested;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = _AppointmentsScreenState._statusColor(appointment.status);
    final label = _AppointmentsScreenState._statusLabel(appointment.status);
    final canManage =
        appointment.status == AppointmentStatus.pending ||
        appointment.status == AppointmentStatus.confirmed;

    return AppCard(
      color: highlighted
          ? AppColors.blueSoft.withValues(alpha: 0.35)
          : AppColors.white,
      borderColor: highlighted ? AppColors.blueAccent : AppColors.border,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(
                icon: _AppointmentsScreenState._statusIcon(appointment.status),
                background: _AppointmentsScreenState._statusSoft(
                  appointment.status,
                ),
                foreground: color,
                size: 44,
                iconSize: 22,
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: _AppointmentsScreenState._statusSoft(
                    appointment.status,
                  ),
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
                  const Icon(
                    Icons.place_rounded,
                    size: 16,
                    color: AppColors.blueAccent,
                  ),
                  const SizedBox(width: 4),
                  Text(appointment.channel, style: textTheme.bodyMedium),
                ],
              ),
            ],
          ),
          if (appointment.cancelRequested) ...[
            const SizedBox(height: 10),
            _RequestNote(
              key: Key('cancel-requested-${appointment.id}'),
              icon: Icons.cancel_outlined,
              text: 'Cancellation requested — awaiting review.',
              color: AppColors.lavenderDeep,
              background: AppColors.lavenderSoft,
              textTheme: textTheme,
            ),
          ],
          if (appointment.rescheduleRequested) ...[
            const SizedBox(height: 10),
            _RequestNote(
              key: Key('reschedule-requested-${appointment.id}'),
              icon: Icons.update_rounded,
              text:
                  'Reschedule requested for ${appointment.requestedWhenLabel} — awaiting review.',
              color: AppColors.blueAccent,
              background: AppColors.blueSoft,
              textTheme: textTheme,
            ),
          ],
          if (appointment.suggestedWhenLabel != null) ...[
            const SizedBox(height: 10),
            _RequestNote(
              key: Key('suggested-time-${appointment.id}'),
              icon: Icons.schedule_send_rounded,
              text: 'Counsellor suggested: ${appointment.suggestedWhenLabel}',
              color: AppColors.mintDeep,
              background: AppColors.mintSoft,
              textTheme: textTheme,
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: Key('accept-suggested-${appointment.id}'),
                onPressed: onAcceptSuggested,
                icon: const Icon(Icons.check_circle_outline_rounded, size: 17),
                label: const Text('Accept suggested time'),
              ),
            ),
          ],
          if (appointment.status == AppointmentStatus.rejected) ...[
            const SizedBox(height: 10),
            _RequestNote(
              key: Key('rejected-${appointment.id}'),
              icon: Icons.cancel_outlined,
              text:
                  'This request was declined. No personal details were shared.',
              color: AppColors.muted,
              background: AppColors.border.withValues(alpha: 0.4),
              textTheme: textTheme,
            ),
          ],
          if (appointment.hasPendingRequest) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                key: Key('withdraw-request-${appointment.id}'),
                onPressed: onWithdraw,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Withdraw request'),
              ),
            ),
          ] else if (canManage) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 4,
              children: [
                TextButton.icon(
                  key: Key('request-reschedule-${appointment.id}'),
                  onPressed: onReschedule,
                  icon: const Icon(Icons.schedule_rounded, size: 17),
                  label: const Text('Reschedule'),
                ),
                TextButton.icon(
                  key: Key('request-cancel-${appointment.id}'),
                  onPressed: onCancel,
                  icon: const Icon(Icons.cancel_outlined, size: 17),
                  label: const Text('Cancel session'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.muted),
                ),
              ],
            ),
          ] else
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'This session is complete. Your privacy remains intact.',
                style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
              ),
            ),
        ],
      ),
    );
  }
}

class _RequestNote extends StatelessWidget {
  const _RequestNote({
    super.key,
    required this.icon,
    required this.text,
    required this.color,
    required this.background,
    required this.textTheme,
  });

  final IconData icon;
  final String text;
  final Color color;
  final Color background;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: textTheme.bodyMedium?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
