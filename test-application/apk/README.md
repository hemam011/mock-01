# apk/

Release APKs are copied here after a build. Generated artifacts — do not edit by hand.

```powershell
cd ..\Source-Code
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\CalmCampus-1.0.0.apk
```

Install the provided APK on a connected phone with:

```powershell
adb install -r ..\apk\CalmCampus-1.0.0.apk
```

`CalmCampus-1.0.0.apk` is a release-mode build signed with the Android debug key.
It was not installed on a physical phone because no device or emulator was
connected during this build. Configure a production application ID and keystore
before distribution through an app store.
