# CalmCampus

**Developer:** M.Hema

## App description

CalmCampus is an anonymous-first campus wellbeing companion. Students can check
in with their mood, keep optional journal notes, practice breathing, read
wellness resources, and request or track counselling appointments using a
private booking ID instead of a name or student number.

The project is a Flutter Android app with a local SQLite database. Student and
counsellor demo screens share appointment state, while anonymous mood and
booking records contain no student identity columns.

## Features and functionality

- Anonymous-first onboarding and optional student profile.
- Mood check-ins, private journal notes, insights, and history.
- Counselling appointments with private IDs, tracking, cancellation and
  reschedule requests.
- Local counsellor demo workflow for reviewing anonymous requests, suggesting
  times, updating status, and setting availability.
- Explicit booking consent, privacy/confidentiality disclosures, and a
  confirmation flow to delete local personal data.
- In-app confirmation/update notices and appointment reminders, clearly marked
  as local demo feedback.
- Responsive layouts, bottom navigation, breathing exercises, and wellness
  resources.

## Outcome

- SQLite-backed anonymous booking, mood, appointment, counsellor service, and
  availability data is implemented.
- The full Flutter suite passes: **51 tests**; `flutter analyze` reports no
  issues.
- Release APK: [`test-application/apk/CalmCampus-1.0.0.apk`](test-application/apk/CalmCampus-1.0.0.apk)
  (56.6 MB, package `com.example.calm_campus`, version 1.0.0, minimum Android
  API 24).

## Important limitations

- This is a local demo, not a live counselling/clinical service. Bookings are
  not delivered to counsellors.
- The shipped APK has no counsellor demo code configured, so counsellor login
  is disabled. A build-time local demo code is not secure staff authentication;
  real verification and server-side authorization require a backend.
- Notices/reminders are in-app only. No remote push or background scheduling
  exists.
- SQLite and preferences are local and not encrypted by this app. Anyone with
  access to an unlocked device may be able to view locally saved data.
- The APK uses the Android debug signing key and example application ID. It was
  not installed on a physical phone; no Android phone or emulator was connected
  for verification.

## Build and test

From `test-application\Source-Code`:

```powershell
flutter pub get
flutter test
flutter analyze
flutter build apk --release
```

See [`test-application/README.md`](test-application/README.md) for APK
installation steps and [`test-application/CHANGELOG.md`](test-application/CHANGELOG.md)
for the activity-by-activity implementation history.
