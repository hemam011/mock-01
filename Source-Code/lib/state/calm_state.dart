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
