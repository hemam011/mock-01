import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _roleKey = 'calm_campus_session_role';
const _nameKey = 'calm_campus_session_name';
const _emailKey = 'calm_campus_session_email';

/// How the visitor entered CalmCampus.
enum SessionRole { anonymous, student, counsellor }

/// Local session identity. Anonymous sessions carry no personal details.
class SessionProfile {
  const SessionProfile({required this.role, this.displayName, this.email});

  final SessionRole role;
  final String? displayName;
  final String? email;

  bool get isAnonymous => role == SessionRole.anonymous;
  bool get isCounsellor => role == SessionRole.counsellor;

  String get title => switch (role) {
    SessionRole.anonymous => 'Anonymous explorer',
    SessionRole.student =>
      displayName?.trim().isNotEmpty == true ? displayName!.trim() : 'Student',
    SessionRole.counsellor => 'Campus counsellor',
  };

  String get subtitle => switch (role) {
    SessionRole.anonymous =>
      'No name, no email, no sign-in. All basic features are open.',
    SessionRole.student =>
      email != null ? 'Student account · $email' : 'Signed in as a student',
    SessionRole.counsellor =>
      email != null
          ? 'Local counsellor demo · $email'
          : 'Local counsellor demo session',
  };
}

/// Null until the visitor chooses how to enter. No identification is required
/// to use the app: "Continue anonymously" creates an anonymous session.
final ValueNotifier<SessionProfile?> sessionProfile =
    ValueNotifier<SessionProfile?>(null);

SessionRole? _roleFromString(String? value) => switch (value) {
  'anonymous' => SessionRole.anonymous,
  'student' => SessionRole.student,
  'counsellor' => SessionRole.counsellor,
  _ => null,
};

String _roleToString(SessionRole role) => switch (role) {
  SessionRole.anonymous => 'anonymous',
  SessionRole.student => 'student',
  SessionRole.counsellor => 'counsellor',
};

Future<void> loadSession() async {
  final prefs = await SharedPreferences.getInstance();
  final role = _roleFromString(prefs.getString(_roleKey));
  if (role == SessionRole.counsellor) {
    await clearSession();
    return;
  }
  sessionProfile.value = role == null
      ? null
      : SessionProfile(
          role: role,
          displayName: role == SessionRole.anonymous
              ? null
              : prefs.getString(_nameKey),
          email: role == SessionRole.anonymous
              ? null
              : prefs.getString(_emailKey),
        );
}

Future<void> _saveSession(SessionProfile profile) async {
  sessionProfile.value = profile;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_roleKey, _roleToString(profile.role));
  if (profile.isAnonymous) {
    await prefs.remove(_nameKey);
    await prefs.remove(_emailKey);
  } else {
    if (profile.displayName != null) {
      await prefs.setString(_nameKey, profile.displayName!);
    } else {
      await prefs.remove(_nameKey);
    }
    if (profile.email != null) {
      await prefs.setString(_emailKey, profile.email!);
    } else {
      await prefs.remove(_emailKey);
    }
  }
}

Future<void> startAnonymousSession() =>
    _saveSession(const SessionProfile(role: SessionRole.anonymous));

Future<void> startStudentSession({
  required String email,
  String? displayName,
}) => _saveSession(
  SessionProfile(
    role: SessionRole.student,
    displayName: displayName?.trim(),
    email: email.trim(),
  ),
);

/// Optional local demo credential. This is not a production authentication
/// mechanism; values compiled into an app can be extracted from its binary.
const _demoCounsellorCode = String.fromEnvironment(
  'CALMCAMPUS_DEMO_COUNSELLOR_CODE',
);

@visibleForTesting
String? counsellorDemoCodeOverride;

bool get isCounsellorDemoAccessConfigured =>
    (counsellorDemoCodeOverride ?? _demoCounsellorCode).trim().isNotEmpty;

bool verifyCounsellorAccessCode(String? code) {
  final configured = counsellorDemoCodeOverride ?? _demoCounsellorCode;
  return configured.trim().isNotEmpty &&
      code?.trim().toUpperCase() == configured.trim().toUpperCase();
}

bool get isAuthorisedCounsellor => sessionProfile.value?.isCounsellor ?? false;

/// Counsellor access codes are verified locally and never persisted.
Future<void> startCounsellorSession({
  required String email,
  required String accessCode,
}) async {
  if (!verifyCounsellorAccessCode(accessCode)) {
    throw StateError('Invalid or unconfigured counsellor demo code');
  }
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_roleKey);
  await prefs.remove(_nameKey);
  await prefs.remove(_emailKey);
  sessionProfile.value = SessionProfile(
    role: SessionRole.counsellor,
    email: email.trim(),
  );
}

Future<void> clearSession() async {
  sessionProfile.value = null;
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_roleKey);
  await prefs.remove(_nameKey);
  await prefs.remove(_emailKey);
}
