import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/counsellor_view.dart';
import '../state/calm_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';

/// Secure workspace for authorised campus counsellors.
/// Shows only the minimum operational fields from [CounsellorBooking].
class CounsellorDashboardScreen extends ConsumerWidget {
  const CounsellorDashboardScreen({super.key, this.preview = false});

  final bool preview;

  void _goBack(BuildContext context) => context.go('/');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                        'Confidential by design. Only private booking IDs and session logistics are shown — never names, emails, student IDs, journals or mood data.',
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
  });

  final CounsellorBooking booking;
  final bool isRequest;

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
