import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _onboardingKey = 'calm_campus_onboarding_completed';

/// Whether the launch splash has finished for this app run.
final ValueNotifier<bool> splashCompleted = ValueNotifier<bool>(false);

/// Whether the user has finished onboarding (persisted across launches).
final ValueNotifier<bool> onboardingCompleted = ValueNotifier<bool>(false);

Future<void> loadOnboardingCompleted() async {
  final prefs = await SharedPreferences.getInstance();
  onboardingCompleted.value = prefs.getBool(_onboardingKey) ?? false;
}

Future<void> completeOnboarding() async {
  onboardingCompleted.value = true;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_onboardingKey, true);
}
