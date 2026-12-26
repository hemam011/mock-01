import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/counsellor_view.dart';
import '../state/calm_state.dart';
import '../state/session_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';

/// Secure workspace for authorised campus counsellors.
/// Shows only the minimum operational fields from [CounsellorBooking].
class CounsellorDashboardScreen extends ConsumerStatefulWidget {
  const CounsellorDashboardScreen({super.key, this.preview = false});

  final bool preview;

  @override
  ConsumerState<CounsellorDashboardScreen> createState() =>
      _CounsellorDashboardScreenState();
}

class _CounsellorDashboardScreenState
    extends ConsumerState<CounsellorDashboardScreen> {
  static const _slots = [
    '9:00 AM',
    '10:00 AM',
    '11:30 AM',
    '2:00 PM',
    '3:30 PM',
    '4:30 PM',
  ];

  void _goBack(BuildContext context) =>
      context.go(sessionProfile.value?.isCounsellor == true ? '/profile' : '/');

  Future<void> _accept(CounsellorBooking booking) async {
    try {
      await ref.read(appointmentsProvider.notifier).acceptRequest(booking.id);
      _notify(
        'Local demo notification: request accepted. Status is Confirmed; no backend notification was sent.',
      );
    } on StateError catch (_) {
      _notify('Counsellor authorisation required.', error: true);
    }
  }

  Future<void> _reject(CounsellorBooking booking) async {
    try {
      await ref.read(appointmentsProvider.notifier).rejectRequest(booking.id);
      _notify(
        'Local demo notification: request declined. No backend notification was sent.',
      );
    } on StateError catch (_) {
      _notify('Counsellor authorisation required.', error: true);
    }
  }

  void _notify(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? AppColors.lavenderDeep : null,
      ),
    );
  }

  Future<void> _suggestAlternative(CounsellorBooking booking) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dates = List.generate(7, (i) => today.add(Duration(days: i)));
    int dateIndex = 1;
    int slotIndex = 0;

    final chosen = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) {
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
                  Text(
                    'Suggest another time',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Propose a slot for ${booking.bookingId}. The student can accept it using their private ID.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  const SectionHeading(
                    title: 'Available date',
                    subtitle: 'Next 7 days',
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
                          key: Key('alt-date-$i'),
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
                  const SectionHeading(title: 'Time slot'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (var i = 0; i < _slots.length; i++)
                        ChoiceChip(
                          key: Key('alt-slot-$i'),
                          label: Text(_slots[i]),
                          selected: slotIndex == i,
                          onSelected: (_) => setSheetState(() => slotIndex = i),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    key: const Key('alt-confirm'),
                    onPressed: () => Navigator.of(sheetContext).pop(
                      '${_dateLabel(dates[dateIndex])}, ${_slots[slotIndex]}',
                    ),
                    icon: const Icon(Icons.schedule_send_rounded, size: 18),
                    label: const Text('Send suggested time'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (chosen == null || !mounted) return;
    try {
      await ref
          .read(appointmentsProvider.notifier)
          .suggestAlternative(booking.id, whenLabel: chosen);
      _notify(
        'Local demo notification: suggested $chosen for ${booking.bookingId}. No backend notification was sent.',
      );
    } on StateError catch (_) {
      _notify('Counsellor authorisation required.', error: true);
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
    final bookings = counsellorBookingsFrom(ref.watch(appointmentsProvider));
    final requests = bookings.where((b) => b.isCounsellingRequest).toList();
    final upcoming = bookings.where((b) => b.isUpcoming).toList();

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
                    key: const Key('counsellor-back'),
                    onPressed: () => _goBack(context),
                    icon: const Icon(Icons.arrow_back_rounded),
                    tooltip: 'Back',
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Counsellor workspace',
                      style: textTheme.headlineMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'Anonymous counselling requests and upcoming sessions.',
                  style: textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: 14),
              AppCard(
                key: const Key('counsellor-privacy-banner'),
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
                        'This demo shows private booking IDs and session logistics only—no names, emails, student IDs, journals, or mood data. Data is local, and this screen is not protected by server authentication.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _SummaryTile(
                      key: const Key('counsellor-summary-pending'),
                      label: 'Pending',
                      count: requests.length,
                      icon: Icons.hourglass_top_rounded,
                      color: AppColors.lavenderDeep,
                      soft: AppColors.lavenderSoft,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SummaryTile(
                      key: const Key('counsellor-summary-upcoming'),
                      label: 'Upcoming',
                      count: upcoming.length,
                      icon: Icons.event_available_rounded,
                      color: AppColors.mintDeep,
                      soft: AppColors.mintSoft,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                key: const Key('counsellor-manage-sessions'),
                onPressed: () => context.go('/counsellor/sessions'),
                icon: const Icon(Icons.event_repeat_rounded, size: 18),
                label: const Text('Manage sessions & availability'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.lavenderDeep,
                  side: const BorderSide(color: AppColors.lavender),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
              ),
              const SizedBox(height: 22),
              SectionHeading(
                title: 'Anonymous requests',
                subtitle: 'Awaiting review • no student identity attached',
              ),
              const SizedBox(height: 12),
              if (requests.isEmpty)
                const _EmptyCard(
                  key: Key('counsellor-no-requests'),
                  icon: Icons.check_circle_outline_rounded,
                  title: 'No pending requests',
                  subtitle: 'New anonymous requests will appear here.',
                )
              else
                for (final booking in requests) ...[
                  _CounsellorBookingCard(
                    key: Key('counsellor-request-${booking.id}'),
                    booking: booking,
                    isRequest: true,
                    onAccept: () => _accept(booking),
                    onReject: () => _reject(booking),
                    onSuggestAlternative: () => _suggestAlternative(booking),
                  ),
                  const SizedBox(height: 12),
                ],
              const SizedBox(height: 22),
              SectionHeading(
                title: 'Upcoming appointments',
                subtitle: 'Confirmed sessions',
              ),
              const SizedBox(height: 12),
              if (upcoming.isEmpty)
                const _EmptyCard(
                  key: Key('counsellor-no-upcoming'),
                  icon: Icons.event_outlined,
                  title: 'No upcoming sessions',
                  subtitle: 'Accepted requests move here automatically.',
                )
              else
                for (final booking in upcoming) ...[
                  _CounsellorBookingCard(
                    key: Key('counsellor-upcoming-${booking.id}'),
                    booking: booking,
                    isRequest: false,
                    onAccept: () {},
                    onReject: () {},
                    onSuggestAlternative: () {},
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    super.key,
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
    required this.soft,
  });

  final String label;
  final int count;
  final IconData icon;
  final Color color;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          IconBadge(
            icon: icon,
            background: soft,
            foreground: color,
            size: 38,
            iconSize: 19,
            radius: 12,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: textTheme.headlineMedium?.copyWith(color: color),
                ),
                Text(
                  label,
                  style: textTheme.labelMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          IconBadge(
            icon: icon,
            background: AppColors.blueSoft,
            foreground: AppColors.blueAccent,
          ),
          const SizedBox(height: 10),
          Text(title, style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _CounsellorBookingCard extends StatelessWidget {
  const _CounsellorBookingCard({
    super.key,
    required this.booking,
    required this.isRequest,
    required this.onAccept,
    required this.onReject,
    required this.onSuggestAlternative,
  });

  final CounsellorBooking booking;
  final bool isRequest;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onSuggestAlternative;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = isRequest ? AppColors.lavenderDeep : AppColors.mintDeep;
    final soft = isRequest ? AppColors.lavenderSoft : AppColors.mintSoft;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(
                icon: isRequest
                    ? Icons.mark_email_unread_outlined
                    : Icons.event_available_rounded,
                background: soft,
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
                  isRequest ? 'Pending' : 'Confirmed',
                  style: textTheme.labelMedium?.copyWith(color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          _DetailRow(
            icon: Icons.category_outlined,
            label: 'Support type',
            value: booking.counsellorType,
            textTheme: textTheme,
          ),
          const SizedBox(height: 8),
          _DetailRow(
            icon: Icons.schedule_rounded,
            label: 'When',
            value: booking.whenLabel,
            textTheme: textTheme,
          ),
          const SizedBox(height: 8),
          _DetailRow(
            icon: Icons.place_rounded,
            label: 'Channel',
            value: booking.channel,
            textTheme: textTheme,
          ),
          if (booking.hasPendingRequest) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.blueSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                booking.cancelRequested
                    ? 'Student requested cancellation — awaiting review'
                    : 'Student requested a new time: ${booking.requestedWhenLabel}',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.blueAccent,
                ),
              ),
            ),
          ],
          if (booking.suggestedWhenLabel != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.mintSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Alternative time sent: ${booking.suggestedWhenLabel} — awaiting student response',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.mintDeep,
                ),
              ),
            ),
          ],
          if (isRequest) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                FilledButton.icon(
                  key: Key('counsellor-accept-${booking.id}'),
                  onPressed: onAccept,
                  icon: const Icon(Icons.check_rounded, size: 17),
                  label: const Text('Accept'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.mintDeep,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                ),
                OutlinedButton.icon(
                  key: Key('counsellor-suggest-${booking.id}'),
                  onPressed: onSuggestAlternative,
                  icon: const Icon(Icons.schedule_rounded, size: 17),
                  label: const Text('Suggest time'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.lavenderDeep,
                    side: const BorderSide(color: AppColors.lavender),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                ),
                TextButton(
                  key: Key('counsellor-reject-${booking.id}'),
                  onPressed: onReject,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.muted,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 36),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Reject'),
                ),
              ],
            ),
          ],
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
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.textTheme,
  });

  final IconData icon;
  final String label;
  final String value;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.lavenderDeep),
        const SizedBox(width: 8),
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
