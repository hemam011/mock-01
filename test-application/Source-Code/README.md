# Source-Code/

The Flutter application lives here. All `flutter` commands run from this folder.

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
flutter run            # Android device / emulator
flutter build apk --release
```

## Privacy and counsellor demo access

The app stores mood entries, journal notes, booking IDs, appointment details,
and optional student display information on the device. Booking requires
explicit consent. The Profile screen explains confidentiality limits and
provides a delete-local-data action.

Counsellor sign-in is a **local demo gate, not real authentication**. To enable
it for a local development build, pass a throwaway code:

```powershell
flutter run --dart-define=CALMCAMPUS_DEMO_COUNSELLOR_CODE=your-local-demo-code
```

The code is embedded in the compiled application and can be extracted. Do not
use a real password or confidential student records. The counsellor role lasts
only for the current process. The app has no server-side identity provider,
encrypted remote storage, or live counsellor notifications; institutional use
requires those services and a reviewed privacy policy.

## Starting a new project here

If this folder is empty, scaffold the app in place:

```powershell
flutter create . --project-name <your_app> --org com.example --platforms=android,web
```

