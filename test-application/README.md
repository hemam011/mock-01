# CalmCampus

CalmCampus is an anonymous-first campus wellbeing demo for mood check-ins,
breathing exercises, wellness resources, and private-ID appointment tracking.
Student and counsellor screens share an on-device SQLite database; anonymous
booking and mood records do not contain student identity fields.

## Features

- Anonymous mood check-ins, optional journal notes, and mood history.
- Booking IDs for tracking appointments without a name or student number.
- Student-side cancellation/rescheduling requests and a local counsellor demo
  workflow for accepting, rejecting, and changing appointment status.
- Consent before booking, privacy/confidentiality disclosures, and a confirmed
  action to delete local mood, booking, settings, and saved sign-in data.
- In-app appointment notices and reminders, explicitly labeled as local demo
  feedback.
- Responsive layouts, accessible navigation, breathing exercises, and wellness
  resources.

## Build and install

The release APK is [`apk/CalmCampus-1.0.0.apk`](apk/CalmCampus-1.0.0.apk).
Build from the Flutter project directory:

```powershell
cd Source-Code
flutter pub get
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\CalmCampus-1.0.0.apk
```

Install on a connected Android device with:

```powershell
adb install -r ..\apk\CalmCampus-1.0.0.apk
```

The APK was built and its package metadata/signature were verified locally.
No Android phone or emulator was connected in the build environment, so
installation and on-device behavior still need verification on a phone.

## Important limitations

- This build is a local demo, not a live counselling or clinical service.
  Requests are not sent to counsellors.
- Counsellor sign-in is a local demo gate, not secure identity verification.
  The checked APK has no demo code configured, so counsellor sign-in is disabled
  in this binary. Do not put a real secret or confidential student data into
  this app.
- All booking reminders and confirmation/cancellation notices are in-app only.
  There are no background, remote push, or server notifications.
- Local SQLite/preferences are not encrypted by this app. Anyone with access to
  an unlocked device may be able to view locally saved data.
- The APK currently uses the Android debug signing key and example application
  ID `com.example.calm_campus`; configure a production application ID and
  keystore before distribution.

See [`Source-Code/README.md`](Source-Code/README.md) for Flutter commands and
the demo counsellor-code configuration.
