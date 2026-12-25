import 'package:flutter_riverpod/flutter_riverpod.dart';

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

class SelectedMoodNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String mood) => state = mood;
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
