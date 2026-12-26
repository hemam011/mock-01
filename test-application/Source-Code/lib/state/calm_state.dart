import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/app_database.dart';
import 'session_state.dart';

/// Local preferences and counsellor service metadata backed by the SQLite
/// `app_settings` and `counsellor_details` tables (mirrored to SharedPreferences
/// for immediate restoration on the first frame).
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

final counsellorAvailabilityProvider =
    NotifierProvider<CounsellorAvailabilityNotifier, CounsellorAvailability>(
      CounsellorAvailabilityNotifier.new,
    );

final counsellorProfilesProvider =
    NotifierProvider<CounsellorProfilesNotifier, List<CounsellorProfile>>(
      CounsellorProfilesNotifier.new,
    );

/// Shared guard for every counsellor-only state mutation.
void _requireAuthorisedCounsellor() {
  if (!isAuthorisedCounsellor) {
    throw StateError('Only authorised counsellors can perform this action');
  }
}

const _selectedMoodKey = 'calm_campus_selected_mood';
const _breatheMinutesKey = 'calm_campus_breathe_minutes';
const _remindersEnabledKey = 'calm_campus_reminders_enabled';

void _persistSetting(String key, String value) {
  unawaited(
    AppDatabase.instance.database
        .then((_) => AppDatabase.instance.setSetting(key, value))
        .catchError((e) => debugPrint('SQLite setting save failed: $e')),
  );
  unawaited(
    SharedPreferences.getInstance()
        .then((prefs) async {
          await prefs.setString(key, value);
          return true;
        })
        .catchError((e) {
          debugPrint('Prefs setting save failed: $e');
          return false;
        }),
  );
}

class SelectedMoodNotifier extends Notifier<String?> {
  @override
  String? build() {
    unawaited(_load());
    return null;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.getString(_selectedMoodKey);
      if (value != null && value.isNotEmpty && ref.mounted) state = value;
    } catch (_) {}
  }

  void select(String? mood) {
    state = mood;
    if (mood == null) {
      _persistSetting(_selectedMoodKey, '');
    } else {
      _persistSetting(_selectedMoodKey, mood);
    }
  }

  void clearLocalData() => state = null;
}

class BreatheMinutesNotifier extends Notifier<int> {
  @override
  int build() {
    unawaited(_load());
    return 3;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final minutes = int.tryParse(prefs.getString(_breatheMinutesKey) ?? '');
      if (minutes != null && ref.mounted) state = minutes.clamp(1, 10);
    } catch (_) {}
  }

  void select(int minutes) {
    state = minutes.clamp(1, 10);
    _persistSetting(_breatheMinutesKey, '$state');
  }
}

class RemindersEnabledNotifier extends Notifier<bool> {
  @override
  bool build() {
    unawaited(_load());
    return true;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_remindersEnabledKey);
      if (saved != null && ref.mounted) state = saved == '1';
    } catch (_) {}
  }

  void toggle(bool enabled) {
    state = enabled;
    _persistSetting(_remindersEnabledKey, enabled ? '1' : '0');
  }
}

/// Non-identifying counsellor service profile from `counsellor_details`.
class CounsellorProfile {
  const CounsellorProfile({
    required this.id,
    required this.role,
    required this.speciality,
  });

  final String id;
  final String role;
  final String speciality;
}

/// Connects the booking form to the SQLite `counsellor_details` table.
class CounsellorProfilesNotifier extends Notifier<List<CounsellorProfile>> {
  @override
  List<CounsellorProfile> build() {
    _load();
    return const [
      CounsellorProfile(
        id: 'c-general',
        role: 'General counsellor',
        speciality: 'Everyday stress, studies, and campus life.',
      ),
      CounsellorProfile(
        id: 'c-academic',
        role: 'Academic counsellor',
        speciality: 'Study pressure, focus, and workload balance.',
      ),
      CounsellorProfile(
        id: 'c-wellness',
        role: 'Wellness coach',
        speciality: 'Sleep, routines, and calming habits.',
      ),
      CounsellorProfile(
        id: 'c-peer',
        role: 'Peer listener',
        speciality: 'A friendly, understanding ear from a trained peer.',
      ),
    ];
  }

  Future<void> _load() async {
    try {
      final rows = await AppDatabase.instance.listCounsellors();
      if (rows.isEmpty || !ref.mounted) return;
      final items = rows
          .map(
            (r) => CounsellorProfile(
              id: (r['id'] ?? '').toString(),
              role: (r['role'] ?? '').toString(),
              speciality: (r['speciality'] ?? '').toString(),
            ),
          )
          .where((p) => p.role.isNotEmpty)
          .toList();
      if (items.isNotEmpty) state = items;
    } catch (e) {
      debugPrint('Failed to load counsellor profiles: $e');
    }
  }
}

enum AppointmentType { counselling, wellness }

enum AppointmentStatus { pending, confirmed, completed, rejected, cancelled }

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

  Map<String, Object?> toDbRow() => {
    'id': id,
    'booking_id': bookingId,
    'type': type.name,
    'title': title,
    'subtitle': subtitle,
    'counsellor_type': counsellorType,
    'when_label': whenLabel,
    'scheduled_at': scheduledAt?.toIso8601String(),
    'time_slot': timeSlot,
    'channel': channel,
    'anonymous': anonymous ? 1 : 0,
    'status': status.name,
    'cancel_requested': cancelRequested ? 1 : 0,
    'reschedule_requested': rescheduleRequested ? 1 : 0,
    'requested_when_label': requestedWhenLabel,
    'suggested_when_label': suggestedWhenLabel,
    'decision': decision,
    'created_at': DateTime.now().toIso8601String(),
  };

  static Appointment fromDb(Map<String, Object?> map) {
    AppointmentType parseType(String? v) =>
        AppointmentType.values.where((e) => e.name == v).firstOrNull ??
        AppointmentType.counselling;
    AppointmentStatus parseStatus(String? v) =>
        AppointmentStatus.values.where((e) => e.name == v).firstOrNull ??
        AppointmentStatus.pending;
    return Appointment(
      id: (map['id'] ?? '').toString(),
      type: parseType(map['type'] as String?),
      title: (map['title'] ?? '').toString(),
      subtitle: (map['subtitle'] ?? '').toString(),
      whenLabel: (map['when_label'] ?? '').toString(),
      channel: (map['channel'] ?? 'Private chat').toString(),
      anonymous: (map['anonymous'] as int? ?? 1) == 1,
      bookingId: map['booking_id'] as String?,
      counsellorType: map['counsellor_type'] as String?,
      scheduledAt: map['scheduled_at'] is String
          ? DateTime.tryParse(map['scheduled_at'] as String)
          : null,
      timeSlot: map['time_slot'] as String?,
      status: parseStatus(map['status'] as String?),
      cancelRequested: (map['cancel_requested'] as int? ?? 0) == 1,
      rescheduleRequested: (map['reschedule_requested'] as int? ?? 0) == 1,
      requestedWhenLabel: map['requested_when_label'] as String?,
      suggestedWhenLabel: map['suggested_when_label'] as String?,
      decision: map['decision'] as String?,
    );
  }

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
      if (prefs.getString('calm_campus_data_cleared_v1') == '1') {
        if (ref.mounted) state = const [];
        return;
      }
      final raw = prefs.getString(_appointmentsKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          final items = decoded
              .whereType<Map>()
              .map((e) => Appointment.fromJson(Map<String, dynamic>.from(e)))
              .whereType<Appointment>()
              .toList();
          if (items.isNotEmpty) {
            state = items;
            await _persist(items);
            return;
          }
        }
      }
    } catch (_) {}
    // No prefs copy: prefer SQLite (authoritative) and only seed demo
    // defaults when the database is genuinely empty.
    try {
      final rows = await AppDatabase.instance.listAppointments();
      if (rows.isNotEmpty) {
        final items = rows.map(Appointment.fromDb).toList();
        if (ref.mounted) state = items;
        await _persist(items);
        return;
      }
    } catch (e) {
      debugPrint('Failed to load appointments from SQLite: $e');
    }
    await _persist(state);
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

  void clearLocalData() => state = const [];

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

  /// Accepts an anonymous counselling request and confirms the booking.
  Future<void> acceptRequest(String id) async {
    _requireAuthorisedCounsellor();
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
    _requireAuthorisedCounsellor();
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
    _requireAuthorisedCounsellor();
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

  /// Updates a session's status from the counsellor session management page.
  Future<void> updateStatusAsCounsellor(
    String id,
    AppointmentStatus status,
  ) async {
    _requireAuthorisedCounsellor();
    final next = state
        .map(
          (a) => a.id == id
              ? a.copyWith(
                  status: status,
                  decision: switch (status) {
                    AppointmentStatus.confirmed => 'accepted',
                    AppointmentStatus.completed => 'completed',
                    AppointmentStatus.cancelled => 'cancelled',
                    _ => a.decision,
                  },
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

  Future<void> _persist(List<Appointment> items) async {
    final db = AppDatabase.instance;
    final rows = items.map((e) => e.toDbRow()).toList();
    if (AppDatabase.useInMemoryForTests) {
      // Flutter widget tests use fake async, which cannot complete FFI futures
      // while a gesture callback is awaiting them. Database tests explicitly
      // settle this write; production always awaits it before reporting success.
      unawaited(db.database.then((_) => db.replaceAppointments(rows)));
    } else {
      await db.database;
      await db.replaceAppointments(rows);
    }

    // Keep a compatibility copy for existing installs and older app versions.
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _appointmentsKey,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );
      if (items.isNotEmpty) {
        await prefs.remove('calm_campus_data_cleared_v1');
      }
    } catch (e) {
      debugPrint('Failed to mirror appointments to preferences: $e');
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

  void clearLocalData() {
    state = const [];
    ref.read(selectedMoodProvider.notifier).clearLocalData();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_moodCheckInsKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          final items =
              decoded
                  .whereType<Map>()
                  .map(
                    (e) => MoodCheckIn.fromJson(Map<String, dynamic>.from(e)),
                  )
                  .whereType<MoodCheckIn>()
                  .toList()
                ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          if (items.isNotEmpty) {
            state = items;
            ref.read(selectedMoodProvider.notifier).select(items.first.mood);
            await _persist(items);
            return;
          }
        }
      }
    } catch (_) {}
    try {
      final rows = await AppDatabase.instance.listMoodRecords();
      if (rows.isEmpty) return;
      final items =
          rows
              .map(
                (r) => MoodCheckIn(
                  id: (r['id'] ?? '').toString(),
                  mood: (r['mood'] ?? 'Okay').toString(),
                  journal: (r['journal'] ?? '').toString(),
                  createdAt:
                      DateTime.tryParse((r['created_at'] ?? '').toString()) ??
                      DateTime.now(),
                ),
              )
              .toList()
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
      unawaited(
        AppDatabase.instance.database
            .then((_) async {
              final db = AppDatabase.instance;
              if (items.isNotEmpty) {
                await db.setSetting('user_data_cleared', '0');
              }
              await db.clearMoodRecords();
              for (final item in items) {
                await db.insertMoodRecord({
                  'id': item.id,
                  'mood': item.mood,
                  'journal': item.journal,
                  'created_at': item.createdAt.toIso8601String(),
                });
              }
            })
            .catchError((e) => debugPrint('SQLite mood save failed: $e')),
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _moodCheckInsKey,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );
      if (items.isNotEmpty) {
        await prefs.remove('calm_campus_data_cleared_v1');
      }
    } catch (e) {
      debugPrint('Failed to save mood check-ins: $e');
    }
  }
}

/// Weekly availability options for authorised counsellors. No personal data.
const List<String> counsellorDays = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> counsellorSlots = [
  '9:00 AM',
  '10:00 AM',
  '11:30 AM',
  '2:00 PM',
  '3:30 PM',
  '4:30 PM',
];

String availabilityKey(int weekday, String slot) => '$weekday-$slot';

class CounsellorAvailability {
  const CounsellorAvailability({
    this.acceptingRequests = true,
    this.enabledSlots = const {},
  });

  final bool acceptingRequests;

  /// Keys are `"<DateTime.weekday>-<slot>"` (1 = Monday ... 7 = Sunday).
  final Set<String> enabledSlots;

  bool isSlotAvailable(DateTime date, String slot) =>
      acceptingRequests &&
      enabledSlots.contains(availabilityKey(date.weekday, slot));

  bool hasAvailabilityOn(DateTime date) =>
      acceptingRequests &&
      counsellorSlots.any(
        (s) => enabledSlots.contains(availabilityKey(date.weekday, s)),
      );

  CounsellorAvailability copyWith({
    bool? acceptingRequests,
    Set<String>? enabledSlots,
  }) => CounsellorAvailability(
    acceptingRequests: acceptingRequests ?? this.acceptingRequests,
    enabledSlots: enabledSlots ?? this.enabledSlots,
  );

  static CounsellorAvailability allEnabled() => CounsellorAvailability(
    acceptingRequests: true,
    enabledSlots: {
      for (var day = 1; day <= 7; day++)
        for (final slot in counsellorSlots) availabilityKey(day, slot),
    },
  );

  Map<String, dynamic> toJson() => {
    'acceptingRequests': acceptingRequests,
    'enabledSlots': enabledSlots.toList()..sort(),
  };

  static CounsellorAvailability fromJson(dynamic value) {
    if (value is! Map) return CounsellorAvailability.allEnabled();
    final map = Map<String, dynamic>.from(value);
    final slots = map['enabledSlots'];
    return CounsellorAvailability(
      acceptingRequests: map['acceptingRequests'] != false,
      enabledSlots: slots is List
          ? slots.whereType<String>().toSet()
          : CounsellorAvailability.allEnabled().enabledSlots,
    );
  }
}

const _availabilityKey = 'calm_campus_counsellor_availability_v1';

/// Stores counsellor availability locally, scoped to authorised counsellors.
class CounsellorAvailabilityNotifier extends Notifier<CounsellorAvailability> {
  @override
  CounsellorAvailability build() {
    _load();
    return CounsellorAvailability.allEnabled();
  }

  Future<void> _load() async {
    try {
      final db = AppDatabase.instance;
      final initialized =
          await db.getSetting('availability_initialized') == '1';
      if (initialized) {
        final loaded = await db.getAvailability();
        final empty = await db.getSetting('availability_empty') == '1';
        state = CounsellorAvailability(
          acceptingRequests: loaded.accepting,
          enabledSlots: empty ? <String>{} : loaded.slots,
        );
        return;
      }
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_availabilityKey);
      if (raw == null || raw.isEmpty) return;
      final parsed = CounsellorAvailability.fromJson(jsonDecode(raw));
      state = parsed;
      await _persist(parsed);
    } catch (e) {
      debugPrint('Failed to load counsellor availability: $e');
    }
  }

  Future<void> setAcceptingRequests(bool accepting) async {
    _requireAuthorisedCounsellor();
    final next = state.copyWith(acceptingRequests: accepting);
    state = next;
    await _persist(next);
  }

  Future<void> toggleSlot(int weekday, String slot) async {
    _requireAuthorisedCounsellor();
    final key = availabilityKey(weekday, slot);
    final slots = Set<String>.from(state.enabledSlots);
    if (!slots.remove(key)) slots.add(key);
    final next = state.copyWith(enabledSlots: slots);
    state = next;
    await _persist(next);
  }

  Future<void> _persist(CounsellorAvailability value) async {
    try {
      unawaited(
        AppDatabase.instance.database
            .then((_) async {
              final db = AppDatabase.instance;
              await db.setAvailability(
                acceptingRequests: value.acceptingRequests,
                enabledSlots: value.enabledSlots,
              );
              await db.setSetting('availability_initialized', '1');
              await db.setSetting(
                'availability_empty',
                value.enabledSlots.isEmpty ? '1' : '0',
              );
            })
            .catchError(
              (e) => debugPrint('SQLite availability save failed: $e'),
            ),
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_availabilityKey, jsonEncode(value.toJson()));
    } catch (e) {
      debugPrint('Failed to save counsellor availability: $e');
    }
  }
}
