import '../state/calm_state.dart';

/// Minimum, explicit projection of a local booking for authorised counsellors.
/// Only operational fields needed to review and run a counselling session are
/// exposed. Student names, emails, IDs, journals, mood entries and personal
/// notes are never part of this model.
class CounsellorBooking {
  const CounsellorBooking({
    required this.id,
    required this.bookingId,
    required this.counsellorType,
    required this.whenLabel,
    required this.channel,
    required this.status,
    required this.cancelRequested,
    required this.rescheduleRequested,
    this.requestedWhenLabel,
    this.suggestedWhenLabel,
    this.decision,
  });

  final String id;

  /// Private tracking reference shared with the student (CC-XXXX-XXXX).
  final String bookingId;
  final String counsellorType;
  final String whenLabel;
  final String channel;
  final AppointmentStatus status;
  final bool cancelRequested;
  final bool rescheduleRequested;
  final String? requestedWhenLabel;
  final String? suggestedWhenLabel;
  final String? decision;

  bool get isCounsellingRequest => status == AppointmentStatus.pending;
  bool get isUpcoming => status == AppointmentStatus.confirmed;
  bool get hasPendingRequest => cancelRequested || rescheduleRequested;

  Map<String, dynamic> toJson() => {
    'id': id,
    'bookingId': bookingId,
    'counsellorType': counsellorType,
    'whenLabel': whenLabel,
    'channel': channel,
    'status': status.name,
    'cancelRequested': cancelRequested,
    'rescheduleRequested': rescheduleRequested,
    'requestedWhenLabel': requestedWhenLabel,
    'suggestedWhenLabel': suggestedWhenLabel,
    'decision': decision,
  };
}

/// Converts stored appointments into the counsellor-safe whitelist.
/// Wellness check-ins and any non-counselling record are excluded.
List<CounsellorBooking> counsellorBookingsFrom(List<Appointment> appointments) {
  return appointments
      .where((a) => a.type == AppointmentType.counselling)
      .map(
        (a) => CounsellorBooking(
          id: a.id,
          bookingId: a.bookingId ?? 'Private request',
          counsellorType: a.counsellorType ?? a.subtitle,
          whenLabel: a.whenLabel,
          channel: a.channel,
          status: a.status,
          cancelRequested: a.cancelRequested,
          rescheduleRequested: a.rescheduleRequested,
          requestedWhenLabel: a.requestedWhenLabel,
          suggestedWhenLabel: a.suggestedWhenLabel,
          decision: a.decision,
        ),
      )
      .toList();
}
