import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'session_state.dart';

/// Lightweight in-memory UI state for the design preview.
/// Swap these notifiers for SQLite-backed repositories as features are built.
final selectedMoodProvider = NotifierProvider<SelectedMoodNotifier, String?>(
  SelectedMoodNotifier.new,
);

final breatheMinutesProvider = NotifierProvider<BreatheMinutesNotifier, int>(
  BreatheMinutesNotifier.new,
);

final remindersEnabledProvider =
    NotifierProvider<RemindersEnabledNotifier, bool>(
      RemindersEnabledNotifier.new,
    );

final appointmentsProvider =
    NotifierProvider<AppointmentsNotifier, List<Appointment>>(
      AppointmentsNotifier.new,
    );

final moodCheckInsProvider =
    NotifierProvider<MoodCheckInsNotifier, List<MoodCheckIn>>(
      MoodCheckInsNotifier.new,
    );

class SelectedMoodNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? mood) => state = mood;
}

class BreatheMinutesNotifier extends Notifier<int> {
  @override
  int build() => 3;

  void select(int minutes) => state = minutes;
}

class RemindersEnabledNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle(bool enabled) => state = enabled;
}

enum AppointmentType { counselling, wellness }

enum AppointmentStatus { pending, confirmed, completed, rejected }

class Appointment {
  const Appointment({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.whenLabel,
    required this.channel,
    this.anonymous = true,
    this.bookingId,
    this.counsellorType,
    this.scheduledAt,
    this.timeSlot,
    this.status = AppointmentStatus.pending,
    this.cancelRequested = false,
    this.rescheduleRequested = false,
    this.requestedWhenLabel,
    this.suggestedWhenLabel,
    this.decision,
  });

  final String id;
  final AppointmentType type;
  final String title;
  final String subtitle;
  final String whenLabel;
  final String channel;
  final bool anonymous;

  /// Private, locally-generated ID for anonymous tracking (no personal info).
  final String? bookingId;
  final String? counsellorType;
  final DateTime? scheduledAt;
  final String? timeSlot;
  final AppointmentStatus status;
  final bool cancelRequested;
  final bool rescheduleRequested;
  final String? requestedWhenLabel;

  /// Alternative time proposed by an authorised counsellor.
  final String? suggestedWhenLabel;

  /// Operational decision code: accepted, rejected, alternativeSuggested.
  final String? decision;

  bool get hasPendingRequest => cancelRequested || rescheduleRequested;

  Appointment copyWith({
    AppointmentStatus? status,
    bool? cancelRequested,
    bool? rescheduleRequested,
    String? requestedWhenLabel,
    bool clearRequestedWhenLabel = false,
    String? suggestedWhenLabel,
    bool clearSuggestedWhenLabel = false,
    String? decision,
    bool clearDecision = false,
    String? whenLabel,
  }) {
    return Appointment(
      id: id,
      type: type,
      title: title,
      subtitle: subtitle,
      whenLabel: whenLabel ?? this.whenLabel,
      channel: channel,
      anonymous: anonymous,
      bookingId: bookingId,
      counsellorType: counsellorType,
      scheduledAt: scheduledAt,
      timeSlot: timeSlot,
      status: status ?? this.status,
      cancelRequested: cancelRequested ?? this.cancelRequested,
      rescheduleRequested: rescheduleRequested ?? this.rescheduleRequested,
      requestedWhenLabel: clearRequestedWhenLabel
          ? null
          : (requestedWhenLabel ?? this.requestedWhenLabel),
      suggestedWhenLabel: clearSuggestedWhenLabel
          ? null
          : (suggestedWhenLabel ?? this.suggestedWhenLabel),
      decision: clearDecision ? null : (decision ?? this.decision),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'title': title,
    'subtitle': subtitle,
    'whenLabel': whenLabel,
    'channel': channel,
    'anonymous': anonymous,
    'bookingId': bookingId,
    'counsellorType': counsellorType,
    'scheduledAt': scheduledAt?.toIso8601String(),
    'timeSlot': timeSlot,
    'status': status.name,
    'cancelRequested': cancelRequested,
    'rescheduleRequested': rescheduleRequested,
    'requestedWhenLabel': requestedWhenLabel,
    'suggestedWhenLabel': suggestedWhenLabel,
    'decision': decision,
  };

  static Appointment? fromJson(dynamic value) {
    if (value is! Map) return null;
    final map = Map<String, dynamic>.from(value);
    final id = map['id'];
    final title = map['title'];
    final subtitle = map['subtitle'];
    final whenLabel = map['whenLabel'];
    final channel = map['channel'];
    if (id is! String ||
        title is! String ||
        subtitle is! String ||
        whenLabel is! String ||
        channel is! String) {
      return null;
    }
    final typeName = map['type'];
    final type =
        AppointmentType.values
            .where((e) => e.name == typeName)
            .cast<AppointmentType?>()
            .firstWhere((_) => true, orElse: () => null) ??
        AppointmentType.counselling;
    final statusName = map['status'];
    final status =
        AppointmentStatus.values
            .where((e) => e.name == statusName)
            .cast<AppointmentStatus?>()
            .firstWhere((_) => true, orElse: () => null) ??
        AppointmentStatus.pending;
    final scheduledAt = map['scheduledAt'] is String
        ? DateTime.tryParse(map['scheduledAt'] as String)
        : null;
    return Appointment(
      id: id,
      type: type,
      title: title,
      subtitle: subtitle,
      whenLabel: whenLabel,
      channel: channel,
      anonymous: map['anonymous'] != false,
      bookingId: map['bookingId'] is String ? map['bookingId'] as String : null,
      counsellorType: map['counsellorType'] is String
          ? map['counsellorType'] as String
          : null,
      scheduledAt: scheduledAt,
      timeSlot: map['timeSlot'] is String ? map['timeSlot'] as String : null,
      status: status,
      cancelRequested: map['cancelRequested'] == true,
      rescheduleRequested: map['rescheduleRequested'] == true,
      requestedWhenLabel: map['requestedWhenLabel'] is String
          ? map['requestedWhenLabel'] as String
          : null,
      suggestedWhenLabel: map['suggestedWhenLabel'] is String
          ? map['suggestedWhenLabel'] as String
          : null,
      decision: map['decision'] is String ? map['decision'] as String : null,
    );
  }
}

const _appointmentsKey = 'calm_campus_appointments_v1';

/// Stores booked sessions privately on this device only.
class AppointmentsNotifier extends Notifier<List<Appointment>> {
  @override
  List<Appointment> build() {
    _load();
    return const [
      Appointment(
        id: 'seed-1',
        type: AppointmentType.counselling,
        title: 'Anonymous counselling',
        subtitle: 'General counsellor',
        whenLabel: 'Today, 4:30 PM',
        channel: 'Private chat',
        anonymous: true,
        bookingId: 'CC-DEMO-0001',
        counsellorType: 'General counsellor',
        timeSlot: '4:30 PM',
        status: AppointmentStatus.confirmed,
      ),
      Appointment(
        id: 'seed-2',
        type: AppointmentType.wellness,
        title: 'Wellness check-in',
        subtitle: 'Breathing and grounding',
        whenLabel: 'Yesterday, 9:00 AM',
        channel: 'Quiet room B',
        anonymous: true,
        status: AppointmentStatus.completed,
      ),
      Appointment(
        id: 'seed-3',
        type: AppointmentType.counselling,
        title: 'Anonymous counselling',
        subtitle: 'Academic counsellor',
        whenLabel: 'Tomorrow, 11:30 AM',
        channel: 'Private chat',
        anonymous: true,
        bookingId: 'CC-DEMO-0002',
        counsellorType: 'Academic counsellor',
        timeSlot: '11:30 AM',
        status: AppointmentStatus.pending,
      ),
    ];
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_appointmentsKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      final items = decoded
          .map(Appointment.fromJson)
          .whereType<Appointment>()
          .toList();
      if (items.isNotEmpty) state = items;
    } catch (e) {
      debugPrint('Failed to load appointments: $e');
    }
  }

  Future<void> add(Appointment appointment) async {
    final next = [appointment, ...state];
    state = next;
    await _persist(next);
  }

  Future<void> remove(String id) async {
    final next = state.where((a) => a.id != id).toList();
    state = next;
    await _persist(next);
  }

  /// Requests cancellation for an anonymous booking, stored locally only.
  Future<void> requestCancel(String id) async {
    final next = state
        .map(
          (a) => a.id == id
              ? a.copyWith(
                  cancelRequested: true,
                  rescheduleRequested: false,
                  clearRequestedWhenLabel: true,
                )
              : a,
        )
        .toList();
    state = next;
    await _persist(next);
  }

  /// Requests a new time for an anonymous booking, stored locally only.
  Future<void> requestReschedule(String id, {required String whenLabel}) async {
    final next = state
        .map(
          (a) => a.id == id
              ? a.copyWith(
                  cancelRequested: false,
                  rescheduleRequested: true,
                  requestedWhenLabel: whenLabel,
                )
              : a,
        )
        .toList();
    state = next;
    await _persist(next);
  }

  /// Withdraws a pending cancellation or reschedule request.
  Future<void> withdrawRequest(String id) async {
    final next = state
        .map(
          (a) => a.id == id
              ? a.copyWith(
                  cancelRequested: false,
                  rescheduleRequested: false,
                  clearRequestedWhenLabel: true,
                )
              : a,
        )
        .toList();
    state = next;
    await _persist(next);
  }

  void _requireCounsellor() {
    if (!isAuthorisedCounsellor) {
      throw StateError('Only authorised counsellors can review requests');
    }
  }

  /// Accepts an anonymous counselling request and confirms the booking.
  Future<void> acceptRequest(String id) async {
    _requireCounsellor();
    final next = state
        .map(
          (a) => a.id == id
              ? a.copyWith(
                  status: AppointmentStatus.confirmed,
                  decision: 'accepted',
                  cancelRequested: false,
                  rescheduleRequested: false,
                  clearRequestedWhenLabel: true,
                  clearSuggestedWhenLabel: true,
                )
              : a,
        )
        .toList();
    state = next;
    await _persist(next);
  }

  /// Declines an anonymous counselling request without exposing any identity.
  Future<void> rejectRequest(String id) async {
    _requireCounsellor();
    final next = state
        .map(
          (a) => a.id == id
              ? a.copyWith(
                  status: AppointmentStatus.rejected,
                  decision: 'rejected',
                  cancelRequested: false,
                  rescheduleRequested: false,
                  clearRequestedWhenLabel: true,
                  clearSuggestedWhenLabel: true,
                )
              : a,
        )
        .toList();
    state = next;
    await _persist(next);
  }

  /// Proposes an alternative time for a pending request. Status stays pending
  /// until the student accepts the suggestion (or the counsellor decides again).
  Future<void> suggestAlternative(
    String id, {
    required String whenLabel,
  }) async {
    _requireCounsellor();
    final next = state
        .map(
          (a) => a.id == id
              ? a.copyWith(
                  status: AppointmentStatus.pending,
                  decision: 'alternativeSuggested',
                  suggestedWhenLabel: whenLabel,
                )
              : a,
        )
        .toList();
    state = next;
    await _persist(next);
  }

  /// Student accepts a counsellor's proposed time from their private booking ID.
  Future<void> acceptSuggestedTime(String id) async {
    final next = state
        .map(
          (a) => a.id == id && a.suggestedWhenLabel != null
              ? a.copyWith(
                  whenLabel: a.suggestedWhenLabel,
                  status: AppointmentStatus.confirmed,
                  decision: 'accepted',
                  cancelRequested: false,
                  rescheduleRequested: false,
                  clearRequestedWhenLabel: true,
                  clearSuggestedWhenLabel: true,
                )
              : a,
        )
        .toList();
    state = next;
    await _persist(next);
  }

  /// Returns true when [whenLabel] matches a counsellor-proposed alternative.
  bool hasSuggestedAlternative(String id) =>
      state.any((a) => a.id == id && a.suggestedWhenLabel != null);

  Future<void> _persist(List<Appointment> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _appointmentsKey,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );
    } catch (e) {
      debugPrint('Failed to save appointments: $e');
    }
  }
}

class MoodCheckIn {
  const MoodCheckIn({
    required this.id,
    required this.mood,
    required this.createdAt,
    this.journal = '',
  });

  final String id;
  final String mood;
  final DateTime createdAt;
  final String journal;

  bool get hasJournal => journal.trim().isNotEmpty;

  Map<String, dynamic> toJson() => {
    'id': id,
    'mood': mood,
    'createdAt': createdAt.toIso8601String(),
    'journal': journal,
  };

  static MoodCheckIn? fromJson(dynamic value) {
    if (value is! Map) return null;
    final map = Map<String, dynamic>.from(value);
    final id = map['id'];
    final mood = map['mood'];
    final createdAt = map['createdAt'];
    if (id is! String || mood is! String || createdAt is! String) return null;
    final parsed = DateTime.tryParse(createdAt);
    if (parsed == null) return null;
    return MoodCheckIn(
      id: id,
      mood: mood,
      createdAt: parsed,
      journal: map['journal'] is String ? map['journal'] as String : '',
    );
  }
}

const _moodCheckInsKey = 'calm_campus_mood_checkins_v1';

/// Stores mood check-ins privately on this device only.
class MoodCheckInsNotifier extends Notifier<List<MoodCheckIn>> {
  @override
  List<MoodCheckIn> build() {
    _load();
    return const [];
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_moodCheckInsKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      final items =
          decoded.map(MoodCheckIn.fromJson).whereType<MoodCheckIn>().toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      state = items;
      if (items.isNotEmpty) {
        ref.read(selectedMoodProvider.notifier).select(items.first.mood);
      }
    } catch (e) {
      debugPrint('Failed to load mood check-ins: $e');
    }
  }

  Future<void> addCheckIn({required String mood, String journal = ''}) async {
    final entry = MoodCheckIn(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      mood: mood,
      createdAt: DateTime.now(),
      journal: journal.trim(),
    );
    final next = [entry, ...state];
    state = next;
    ref.read(selectedMoodProvider.notifier).select(mood);
    await _persist(next);
  }

  Future<void> delete(String id) async {
    final next = state.where((e) => e.id != id).toList();
    state = next;
    ref
        .read(selectedMoodProvider.notifier)
        .select(next.isEmpty ? null : next.first.mood);
    await _persist(next);
  }

  Future<void> _persist(List<MoodCheckIn> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _moodCheckInsKey,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );
    } catch (e) {
      debugPrint('Failed to save mood check-ins: $e');
    }
  }
}
