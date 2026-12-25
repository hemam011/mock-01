import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

class Appointment {
  const Appointment({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.whenLabel,
    required this.channel,
    this.anonymous = true,
  });

  final String id;
  final AppointmentType type;
  final String title;
  final String subtitle;
  final String whenLabel;
  final String channel;
  final bool anonymous;
}

class AppointmentsNotifier extends Notifier<List<Appointment>> {
  @override
  List<Appointment> build() => const [
        Appointment(
          id: 'seed-1',
          type: AppointmentType.counselling,
          title: 'Anonymous counselling',
          subtitle: 'A gentle first conversation',
          whenLabel: 'Today, 4:30 PM',
          channel: 'Private chat',
          anonymous: true,
        ),
        Appointment(
          id: 'seed-2',
          type: AppointmentType.wellness,
          title: 'Wellness check-in',
          subtitle: 'Breathing and grounding',
          whenLabel: 'Tomorrow, 10:00 AM',
          channel: 'Quiet room B',
          anonymous: true,
        ),
      ];

  void add(Appointment appointment) {
    state = [appointment, ...state];
  }

  void remove(String id) {
    state = state.where((a) => a.id != id).toList();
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
      final items = decoded
          .map(MoodCheckIn.fromJson)
          .whereType<MoodCheckIn>()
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

  Future<void> addCheckIn({
    required String mood,
    String journal = '',
  }) async {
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
