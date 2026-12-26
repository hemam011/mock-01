# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## Activity 9 — Common project README

- Replaced the outer template README with the CalmCampus app description, features/functionality, outcome, developer name (M.Hema), test/build commands, APK link, and remaining limitations.

---

## Activity 8 — Release APK and delivery documentation

- Built the release-mode APK at `apk/CalmCampus-1.0.0.apk` (56.6 MB). Android package metadata reports `com.example.calm_campus`, version `1.0.0` / code `1`, and API 24 minimum.
- `aapt dump badging` confirmed package/version metadata and `apksigner verify` passed (v2 signature; Android debug certificate).
- The APK was built without a demo counsellor code, so counsellor login is disabled in this binary rather than shipping an extractable demo credential.
- Updated the application README and APK instructions with build/install commands, demo features, privacy and notification limits, signing/application-ID caveats, and the unverified phone-install status.
- No Android device/emulator was connected, so no installation or physical-device interaction test was possible.

---

## Activity 7 — Full regression and Android device checks

- Updated the dashboard-to-booking integration test to provide required informed consent.
- Ran the complete Flutter test suite: **51 passed**. `flutter analyze` reported **no issues**.
- Flutter/ADB detected no Android phone and no configured emulator. Android installation and device-level behavior remain unverified in this environment.

---

## Activity 6 — Responsive app shell and clearer privacy copy

- Constrained routed app content to a centered 760px maximum on wide screens while preserving full-width phone layouts; added viewport tests for 390px and 1280px widths.
- Updated onboarding and welcome labels so demo data handling and the lack of a live counsellor service are explicit instead of promising complete privacy.
- Existing color palette, component patterns, and bottom navigation remain in place.

---

## Activity 5 — Local demo appointment notifications

- Added clearly labeled on-device confirmation/update notices for student bookings, cancellation/reschedule requests, and counsellor decisions.
- Added an in-app reminder banner for confirmed appointments today or tomorrow when reminders are enabled. The reminder preference now explains that it only affects local in-app notices.
- No remote push service, backend delivery, Android background scheduling, or counsellor delivery is configured; notices are demo feedback only and only render while the app is open.

---

## Activity 4 — Demo access boundaries, consent, and privacy controls

- Removed hard-coded counsellor access codes. Local counsellor demo access now requires a build-time `CALMCAMPUS_DEMO_COUNSELLOR_CODE`; the counsellor role is memory-only and old saved counsellor sessions are cleared on launch. Debug-only preview bypasses are disabled in release builds.
- Labeled the counsellor gate as a local demo rather than staff verification. Added an explicit booking-consent checkbox, local-storage details, confidentiality/safety limits, and emergency-support guidance.
- Added a confirmed local-data deletion action for mood/journal data, bookings/IDs, selected settings, booking consent, and saved sign-in details while retaining non-personal counsellor service metadata.
- A local code in a client binary is not secure authentication. Production staff verification, server-enforced authorization, encrypted remote storage, and a reviewed privacy policy require a real backend and institutional deployment.

---

## Activity 3 — Persistent anonymous booking and appointment management

- Made SQLite appointment writes complete before booking, cancellation, rescheduling, or counsellor status actions report success. SQLite persistence errors now propagate instead of being silently treated as a saved booking; the preferences copy remains a logged compatibility mirror.
- Added a reopen regression test that clears the preferences mirror and verifies that the private booking ID and pending reschedule restore from SQLite.
- Existing booking IDs remain unlinked to student identities; booking, tracking, cancellation and rescheduling remain available locally without a backend.

---

## [96ef97d] - 2026-12-26 12:05:00 IST

- **Progression**: `e1b95c0` --> `96ef97d`
- **Old Commit Hash**: `e1b95c0`
- **New Commit Hash**: `96ef97d`
- **Timestamp (IST)**: `2026-12-26 12:05:00 IST`
- **Commit Message**: `feat(integration): connect all screens, navigation and SQLite operations across student and counsellor modules`

### Progression Summary
Activity 2 of the final nine-activity roadmap: connected all CalmCampus screens, navigation buttons and SQLite operations so student and counsellor modules work together on one privacy-first local store.
Added transactional `AppDatabase.replaceAppointments` to synchronise appointments and anonymous booking IDs (including purging deleted rows and orphaned booking tokens while preserving `created_at`), and stable ordering in `listCounsellors()`. Connected preferences (`SelectedMoodNotifier`, `BreatheMinutesNotifier`, `RemindersEnabledNotifier`) and the new `counsellorProfilesProvider` to `app_settings` / `counsellor_details`; the booking form now renders counsellor types directly from SQLite. Cleaned `AppointmentsNotifier._load()` with SQLite-first fallback when no prefs copy exists and a cleared-data flag so privacy deletion does not re-seed demo appointments.
Fixed Home's Cancel action to submit a private cancellation request (`requestCancel`) rather than deleting the appointment, so the counsellor workspace sees the request; counsellor back navigation now returns to `/profile` for counsellor sessions. Added `test/module_integration_test.dart` verifying student booking -> counsellor decision -> cancellation -> status sync -> DB purge, preferences/profiles SQLite round-trip and Home cancellation behaviour. Verified with `flutter analyze` (0 issues), `flutter test` (44/44 passed) and `flutter build web --release --no-wasm-dry-run`.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-26__10-00-00.log (1519 bytes) and 2026-12-26__09-30-54.log (2875 bytes) record Activity 2 (connect all CalmCampus screens, navigation button and database operations; student and counsellor modules work together).

---

## [9594a08] - 2026-12-26 11:35:00 IST

- **Progression**: `7a10798` --> `9594a08`
- **Old Commit Hash**: `7a10798`
- **New Commit Hash**: `9594a08`
- **Timestamp (IST)**: `2026-12-26 11:35:00 IST`
- **Commit Message**: `feat(data): add privacy-first SQLite database for bookings, moods, appointments and counsellors`

### Progression Summary
Activity 1 of the final nine-activity roadmap: introduced `lib/data/app_database.dart`, a structured local SQLite store (`calm_campus.db`, version 1) with tables `booking_ids`, `appointments`, `mood_records`, `counsellor_details`, `counsellor_availability` and `app_settings`, plus indexes on booking ID, status, type and mood timestamp. Anonymous tables deliberately contain no student identity columns (no name, email, student ID, roll number or phone); private booking IDs are stored separately from session logistics, and counsellor records hold only service metadata.
Seeded four non-identifying counsellor service profiles and added a guarded one-time `SharedPreferences` -> SQLite migration (`migrated_from_prefs_v1`) plus `deleteLocalUserData()` for privacy deletion. Wired `AppDatabase.instance` initialisation into `main.dart` (native Android SQLite and WASM-backed web SQLite) and connected `AppointmentsNotifier`, `MoodCheckInsNotifier` and `CounsellorAvailabilityNotifier` in `lib/state/calm_state.dart` to SQLite writes with prefs compatibility.
Added `test/flutter_test_config.dart` (in-memory SQLite FFI for widget tests) and `test/database_test.dart` covering schema, identity-free columns, appointment/booking ID status synchronisation, mood and availability round-trips, legacy migration and local data deletion. Verified with `flutter analyze` (0 issues), `flutter test` (41/41 passed) and `flutter build web --release --no-wasm-dry-run`.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-26__10-00-00.log (1519 bytes) and 2026-12-26__09-30-54.log (2875 bytes) record the nine-activity roadmap request, starting with Activity 1 (SQLite database for Booking IDs, mood records, appointments and counsellor details without linking anonymous records to student identities).
setup/keylogger/Windows/logs/2026-12-26__11-05-01.log is the current empty session log.

---

## [474b417] - 2026-12-26 10:30:05 IST

- **Progression**: `f2c9188` --> `fbde76d` --> `474b417`
- **Old Commit Hash**: `fbde76d`
- **New Commit Hash**: `474b417`
- **Timestamp (IST)**: `2026-12-26 10:30:05 IST`
- **Commit Message**: `feat(counsellor): add session management and availability controls`

### Progression Summary
Added a counsellor-only session management page (`/counsellor/sessions`, `lib/screens/counsellor_sessions_screen.dart`) with Scheduled/Completed/Cancelled tabs, showing only private booking IDs and session logistics (no identity data). Counsellors can mark scheduled sessions completed/cancelled and restore them to scheduled; updates flow through guarded `updateStatusAsCounsellor`.
Added local counsellor availability state (`CounsellorAvailabilityNotifier`, `SharedPreferences` key `calm_campus_counsellor_availability_v1`) with an "Accepting new requests" toggle and per-day slot controls. Anonymous booking now respects availability (disabled slots / paused booking) and confirms using an available slot.
Wired the page from the counsellor dashboard and router guard. Added `test/counsellor_sessions_test.dart`; verified with `flutter analyze` (0 issues), `flutter test` (36/36 passed), `flutter build web --release`, and captured `assets/screenshots/17-counsellor-sessions.png`.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-25__15-08-36.log (2141 bytes), line 2 records the request to create a counsellor session management page showing scheduled and completed sessions, allow authorised counsellors to update appointment status and manage availability.

---

## [f2c9188] - 2026-12-25 15:54:24 IST

- **Progression**: `ff3f675` --> `89c97a4` --> `f2c9188`
- **Old Commit Hash**: `89c97a4`
- **New Commit Hash**: `f2c9188`
- **Timestamp (IST)**: `2026-12-25 15:54:24 IST`
- **Commit Message**: `feat(counsellor): allow accept, reject and alternative time suggestions with confidential status updates`

### Progression Summary
Added counsellor decision actions on pending anonymous requests (`lib/screens/counsellor_dashboard_screen.dart`): Accept (status → Confirmed), Reject (status → Rejected), and Suggest time (7-day date + slot sheet proposing an alternative while preserving privacy).
Extended `Appointment` / `AppointmentsNotifier` (`lib/state/calm_state.dart`) with `suggestedWhenLabel`, `decision`, `AppointmentStatus.rejected`, and counsellor-guarded `acceptRequest`, `rejectRequest`, `suggestAlternative`, plus student-side `acceptSuggestedTime` that confirms the new slot without changing the private booking ID.
Student `appointments_screen.dart` now shows a Rejected status tab, counsellor-suggested times, and an "Accept suggested time" action. Decision methods throw `StateError` for non-counsellor sessions, and the counsellor projection remains identity-free. Added `test/counsellor_decisions_test.dart`; verified with `flutter analyze` (0 issues), `flutter test` (32/32 passed), `flutter build web --release`, and captured `assets/screenshots/16-counsellor-request-review.png`.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-25__15-08-36.log (2141 bytes), line 2 records the request to let counsellors accept, reject or suggest alternative times for counselling requests, update booking statuses and protect student confidentiality.
Later lines also contain subsequent requests that are not part of this commit.

---

## [ff3f675] - 2026-12-25 15:45:03 IST

- **Progression**: `35d2908` --> `aceec56` --> `ff3f675`
- **Old Commit Hash**: `aceec56`
- **New Commit Hash**: `ff3f675`
- **Timestamp (IST)**: `2026-12-25 15:45:03 IST`
- **Commit Message**: `feat(counsellor): add secure counsellor dashboard with minimal anonymous request data`

### Progression Summary
Added an authorised counsellor dashboard (`lib/screens/counsellor_dashboard_screen.dart`, route `/counsellor`) showing pending anonymous counselling requests and upcoming confirmed appointments with counts and student cancellation/reschedule flags.
Introduced a strict whitelist projection (`lib/data/counsellor_view.dart`) that excludes wellness records, names, emails, student IDs, journals and mood data; only private booking IDs, support type, time and channel are visible.
Hardened counsellor access with locally verified access codes (never persisted), a route guard and `CounsellorGuard` widget (`lib/widgets/counsellor_guard.dart`); counsellor sign-in now opens the workspace and the profile tab exposes a workspace link. Added `test/counsellor_dashboard_test.dart`; verified with `flutter analyze` (0 issues), `flutter test` (28/28 passed), `flutter build web --release`, and captured `assets/screenshots/15-counsellor-dashboard.png`.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-25__15-08-36.log (2141 bytes), line 2 records the request to create a secure counsellor dashboard showing anonymous counselling requests and upcoming appointments, displaying only the information authorised counsellors need.
Later lines also contain subsequent requests that are not part of this commit.

---

## [35d2908] - 2026-12-25 15:30:57 IST

- **Progression**: `f0517c1` --> `2ec95d7` --> `35d2908`
- **Old Commit Hash**: `2ec95d7`
- **New Commit Hash**: `35d2908`
- **Timestamp (IST)**: `2026-12-25 15:30:57 IST`
- **Commit Message**: `feat(resources): add anonymous mental wellness article library`

### Progression Summary
Added a mental wellness resource library (`lib/screens/resources_screen.dart`, route `/resources`) covering Stress, Exam anxiety, Relationships and Self-care with eight full articles, category filters, search, and quick links to breathing, mood check-in and counselling.
Added an article reader (`lib/screens/article_screen.dart`, route `/resources/article/:id`) with sections and a "Try this today" checklist; no login, session, or personal identification is required to browse or read (`lib/data/wellness_resources.dart`).
Linked the dashboard "Wellness library" tile and "Browse all" action. Added `test/resources_test.dart`; verified with `flutter analyze` (0 issues), `flutter test` (24/24 passed), `flutter build web --release`, and captured `assets/screenshots/13-wellness-library.png` and `14-article-reader.png`.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-25__15-08-36.log (2139 bytes) records the request to create a mental wellness resource library covering stress, exam anxiety, relationships and self-care, and to let students read articles and explore resources without logging in.
The first line matches this commit; subsequent lines also contain later requests that are not part of this commit.

---

## [f0517c1] - 2026-12-25 15:23:01 IST

- **Progression**: `a739f0e` --> `d97fc9e` --> `f0517c1`
- **Old Commit Hash**: `d97fc9e`
- **New Commit Hash**: `f0517c1`
- **Timestamp (IST)**: `2026-12-25 15:23:01 IST`
- **Commit Message**: `feat(appointments): add status tracking, private ID lookup and cancellation/reschedule requests`

### Progression Summary
Added an appointments page (`lib/screens/appointments_screen.dart`, route `/appointments`) showing sessions grouped as Pending, Confirmed and Completed with counts, private booking IDs, and no personal identification.
Added private booking ID tracking (case-insensitive `CC-XXXX-XXXX` lookup that jumps to the session's status), plus locally-saved cancellation and reschedule request actions with a reschedule date/slot picker and withdraw option (`lib/state/calm_state.dart`).
Linked the dashboard "View all"/"Manage" actions and booking confirmation "View in appointments" to the new page. Added `test/appointments_test.dart`; verified with `flutter analyze` (0 issues), `flutter test` (21/21 passed), `flutter build web --release`, and captured `assets/screenshots/12-appointments.png`.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-25__15-08-36.log (2139 bytes) records the request to create an appointment page showing pending, confirmed and completed sessions, allow tracking by private booking ID, and request cancellation or rescheduling.
The first line of the log matches this commit; later lines also contain further upcoming requests that are not part of this commit.

---

## [a739f0e] - 2026-12-25 15:11:23 IST

- **Progression**: `e49bcc4` --> `7354aa3` --> `a739f0e`
- **Old Commit Hash**: `7354aa3`
- **New Commit Hash**: `a739f0e`
- **Timestamp (IST)**: `2026-12-25 15:11:23 IST`
- **Commit Message**: `feat(booking): add anonymous counselling booking page with private ID`

### Progression Summary
Added a full anonymous counselling booking page (`lib/screens/booking_screen.dart`) with counsellor type, 7 available dates, time slots, and connection channel; dashboard booking actions now open `/booking` instead of a bottom sheet.
Confirming a request generates a private, locally-generated booking ID (`CC-XXXX-XXXX`) with no personal identification, shows a confirmation card, and saves the appointment privately on-device via SharedPreferences (`lib/state/calm_state.dart`).
Added a "Track a request" lookup by private ID and updated/added widget tests (`test/dashboard_test.dart`, `test/booking_test.dart`). Verified with `flutter analyze` (0 issues), `flutter test` (17/17 passed), `flutter build web --release`, and captured `assets/screenshots/11-booking.png`.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-25__14-12-06.log (443 bytes) records the request to create an anonymous counselling booking page with counsellor type, available dates and time slots, and a private booking ID to track requests without mandatory personal identification.
The log matches the new booking page, private ID generation, and ID-based request tracking in this commit. No earlier log in setup/keylogger/Windows/logs/ contains this request.

---

## [e49bcc4] - 2026-12-25 14:48:40 IST

- **Progression**: `38d9ef4` --> `e49bcc4`
- **Old Commit Hash**: `38d9ef4`
- **New Commit Hash**: `e49bcc4`
- **Timestamp (IST)**: `2026-12-25 14:48:40 IST`
- **Commit Message**: `feat(mood): add weekly/monthly mood history charts`

### Progression Summary
Added a Mood history page (`lib/screens/mood_history_screen.dart`) that visualizes saved check-ins with a toggle for Weekly (last 7 days, per-day average) and Monthly (last 30 days, per-week average) charts using `fl_chart`.
The page lists previously saved check-ins for the selected period (mood, date/time, and optional journal note) with a clear "Private" marker, and shows an on-screen note that no name/email/personal identification is stored or required. It reads only the existing local, on-device check-in data (`SharedPreferences`) and adds no identity collection.
Wired navigation: `/mood-history` route added, Home "History" action opens it, and Insights links to mood history. Added `test/mood_history_test.dart` covering weekly/monthly views and saved check-ins without identification.
Verified with `flutter analyze` (0 issues), `flutter test` (15/15 passed), and `flutter build web --release`; captured `assets/screenshots/10-mood-history.png`.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-25__13-06-14.log (1212 bytes at the time of this change) records the request to create a mood history page showing weekly and monthly mood charts and display previously saved check-ins without requiring personal identification.

---

## [9610311] - 2026-12-25 13:44:41 IST

- **Progression**: 7b397b6 --> 9610311
- **Old Commit Hash**: 7b397b6
- **New Commit Hash**: 9610311
- **Timestamp (IST)**: 2026-12-25 13:44:41 IST
- **Commit Message**: eat(mood): add private mood check-in with optional journal

### Progression Summary
Added a dedicated Mood check-in page (lib/screens/mood_checkin_screen.dart) with five options (Very happy, Happy, Neutral, Sad, Stressed), each with clear emoji/icon styling and a gentle supportive message.
Added an optional journal text field (can be left blank) and a "Save check-in privately" action; check-ins (mood + optional note + timestamp) are stored locally on-device via SharedPreferences (lib/state/calm_state.dart) and never sent or tied to identity.
Wired navigation: /mood-checkin route added and the dashboard mood chips/"Open" action open the page; the latest saved check-in is shown on Home and reflected on Insights. Recent private check-ins are listed on the mood page with delete control.
Added 	est/mood_checkin_test.dart and updated dashboard tests to cover the new flow.
Verified with lutter analyze (0 issues), lutter test (14/14 passed), and lutter build web --release; captured ssets/screenshots/09-mood-checkin.png.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-25__13-06-14.log (498 bytes at the time of this change) records the request to create a mood check-in page with Very happy/Happy/Neutral/Sad/Stressed options, allow optional journal entries, and save check-ins privately.

---

## [bb5e9eb] - 2026-12-25 13:17:36 IST

- **Progression**: `383f9b1` --> `bb5e9eb`
- **Old Commit Hash**: `383f9b1`
- **New Commit Hash**: `bb5e9eb`
- **Timestamp (IST)**: `2026-12-25 13:17:36 IST`
- **Commit Message**: `feat(dashboard): add mood check-in, anonymous counselling booking, resources and appointments`

### Progression Summary
Rebuilt lib/screens/home_screen.dart into a beautiful student dashboard: hero welcome (anonymous/student/counsellor context), mood check-in chips with an on-device confirmation and "See insights" link, anonymous counselling booking card/CTA, wellness resources list, and an appointments list with cancel action.
Added an in-app anonymous booking bottom sheet (counselling or wellness, time slot, private channel) that creates appointments without personal identification; appointments are stored in Riverpod state (lib/state/calm_state.dart) with seeded examples.
Made all dashboard navigation functional: bottom nav, mood "See insights", resource tiles (Breathe/Insights/Your space), and booking actions all route to working screens; booking confirms with a snackbar.
Added test/dashboard_test.dart and updated splash/onboarding/welcome/widget tests for the new dashboard copy; captured assets/screenshots/04-home-dashboard.png.
Verified with flutter analyze (0 issues), flutter test (13/13) and flutter build web --release.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-25__13-06-14.log (239 bytes at the time of this change) was the current session log but contained only lock-screen/window-focus events and no typed request text for this change.
The preceding log setup/keylogger/Windows/logs/2026-12-25__12-34-00.log (1014 bytes) records the dashboard request: "Create a beautiful student dashboard with mood check-in, anonymous counselling booking, wellness resources and appointments. Make all navigation buttons functional."

---

## [380a109] - 2026-12-25 12:50:58 IST

- **Progression**: `4596151` --> `380a109`
- **Old Commit Hash**: `4596151`
- **New Commit Hash**: `380a109`
- **Timestamp (IST)**: `2026-12-25 12:50:58 IST`
- **Commit Message**: `feat(auth): add anonymous-first welcome screen with optional student and counsellor login`

### Progression Summary
Added lib/screens/welcome_screen.dart with "Continue anonymously" as the primary action and two optional secondary paths (Student login, separate Counsellor login), clearly stating that no personal details are required and basic features stay open.
Added lib/screens/login_screen.dart with distinct student and counsellor forms: student sign-in accepts an optional display name, counsellor sign-in requires a campus email plus an access code, and the student form offers an anonymous fallback.
Added lib/state/session_state.dart (anonymous/student/counsellor roles persisted locally; anonymous sessions store no personal identifiers) and wired routing in app_router.dart/main.dart so first launch flows splash -> onboarding -> welcome, while saved anonymous/student/counsellor sessions go straight to the app. Your space (profile) now shows the active session and, for anonymous users, optional login entry points.
Updated onboarding/splash/widget tests for the new flow and added test/welcome_test.dart covering anonymous access to all basic tabs, optional student login, separate counsellor login, and sign-out. Captured assets/screenshots/08-welcome.png.
Verified with flutter analyze (0 issues), flutter test (10/10) and flutter build web --release.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-25__12-34-00.log (716 bytes at the time of this change) records the request to create a welcome screen with "Continue anonymously" as the main option, optional student login and separate counsellor login, and to keep basic features usable without mandatory personal identification.
No other session logs were recorded for this welcome-screen change.

---

## [a42c81c] - 2026-12-25 00:06:23 IST

- **Progression**: `a84df4b` --> `a42c81c`
- **Old Commit Hash**: `a84df4b`
- **New Commit Hash**: `a42c81c`
- **Timestamp (IST)**: `2026-12-25 00:06:23 IST`
- **Commit Message**: `feat(onboarding): add three illustrated onboarding screens with Get Started flow`

### Progression Summary
Added lib/widgets/onboarding_illustration.dart with three hand-composed vector illustrations (private counselling chat with lock and shield, mood selector with weekly chart bars, layered wellness resource cards) scaled via FittedBox to avoid overflow on any viewport.
Added lib/screens/onboarding_screen.dart: a paged onboarding flow with a swipeable PageView, animated tappable page indicators, Skip/Back controls and a functional Next/Get Started button that persists completion and navigates to Home. Android back walks to the previous page or finishes onboarding.
Added lib/state/launch_state.dart with splashCompleted/onboardingCompleted notifiers and shared_preferences 2.5.6 persistence; main.dart loads the saved flag before launch, app_router.dart routes splash to /onboarding on first launch and / on subsequent launches, with a /onboarding?preview=1&page=N capture mode.
Set kotlin.incremental=false in android/gradle.properties to avoid Kotlin daemon incremental-cache collisions on Windows with Gradle 9.6 after adding shared_preferences_android.
Added test/onboarding_test.dart and refreshed test/splash_test.dart and test/widget_test.dart for the new launch flow; captured assets/screenshots/01-onboarding-counselling.png, 02-onboarding-mood.png, 03-onboarding-resources.png and renumbered the four main-tab screenshots to 04-home.png through 07-profile.png.
Verified with flutter analyze (0 issues), flutter test (6/6), flutter build web --release and flutter build apk --release (53.5 MB).

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-24__23-16-58.log (836 bytes at the time of this change) records the request "Create three onboarding screens explaining anonymous counselling, mood tracking and wellness resources. Add illustrations, page indicators and a functional Get Started button."
No other session logs were recorded for the onboarding work.

---

## [77cd398] - 2026-12-24 23:50:40 IST

- **Progression**: `3630d21` --> `77cd398`
- **Old Commit Hash**: `3630d21`
- **New Commit Hash**: `77cd398`
- **Timestamp (IST)**: `2026-12-24 23:50:40 IST`
- **Commit Message**: `feat(splash): add smooth loading progress animation and guarded navigation`

### Progression Summary
Added a duration-synced rounded progress bar (white-to-mint gradient, eased over the 2.6-second launch) beneath the CalmCampus tagline alongside the breathing halo and pulsing dots in lib/screens/splash_screen.dart.
Hardened navigation: app_router.dart now exposes createAppRouter() with refreshListenable and a redirect so the splash never replays on browser back/forward once completed; CalmCampusApp is stateful and holds one router instance.
Wrapped SplashScreen in PopScope so an Android back press during launch advances to Home instead of closing the app; _finish() is single-shot and invokes onFinished() before context.go('/').
Expanded test/splash_test.dart to verify mid-animation progress and back/redirect behavior; refreshed assets/screenshots/00-splash.png.
Verified with flutter analyze (0 issues), flutter test (4/4), flutter build web --release and flutter build apk --release (52.5 MB).

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-24__23-16-58.log (613 bytes at the time of this change) records the request to add a smooth loading animation and proper navigation after the splash screen request.
No other session logs were recorded for the animation and navigation work.

---

## [f7911b5] - 2026-12-24 23:43:08 IST

- **Progression**: `2699881` --> `f7911b5`
- **Old Commit Hash**: `2699881`
- **New Commit Hash**: `f7911b5`
- **Timestamp (IST)**: `2026-12-24 23:43:08 IST`
- **Commit Message**: `feat(splash): add branded CalmCampus splash screen, logo and loading animation`

### Progression Summary
Added lib/widgets/calm_campus_logo.dart with the CalmCampus brand mark: a white squircle with a lavender-to-blue circular bloom, white spa emblem and mint sparkle badge.
Added lib/screens/splash_screen.dart showing the logo, a two-tone CalmCampus wordmark and the tagline "Your Space. Your Wellbeing." over the lavender/blue gradient with soft bokeh accents, an entrance fade/slide, a breathing halo and a pulsing three-dot loading animation.
Wired /splash as the go_router initial route; after 2.6 seconds it navigates to the Home tab via context.go('/'), and ?preview=1 holds the screen for design captures. Added test/splash_test.dart and updated test/widget_test.dart for the splash-to-home transition.
Branded the native Android launch screen in drawable/launch_background.xml, values/colors.xml and values-v31/styles.xml with the lavender palette and launcher icon.
Captured assets/screenshots/00-splash.png with headless Chrome against flutter build web --release.
Verified with flutter analyze (0 issues), flutter test (3/3), flutter build web --release and flutter build apk --release (52.5 MB).

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-24__23-16-58.log (613 bytes) records the requests to create a beautiful splash screen with the CalmCampus logo and tagline "Your Space. Your Wellbeing.", add a smooth loading animation and proper navigation, following the modern CalmCampus design request in the same log.
No other session logs were recorded for the splash implementation and verification work.

---

## [4e69241] - 2026-12-24 23:32:31 IST

- **Progression**: `5366523` --> `4e69241`
- **Old Commit Hash**: `5366523`
- **New Commit Hash**: `4e69241`
- **Timestamp (IST)**: `2026-12-24 23:32:31 IST`
- **Commit Message**: `feat(design): build modern CalmCampus UI with lavender, white, light blue and mint green`

### Progression Summary
Replaced the starter counter with a four-tab CalmCampus design: Home, Breathe, Insights and Your space, routed with go_router StatefulShellRoute.indexedStack and themed with flutter_riverpod providers.
Added lib/theme/app_colors.dart and app_theme.dart defining the lavender (#B39DDB / #7E57C2), white, light blue (#D9EEFF / #5B9BD5) and mint green (#B8F2E1 / #2F9E7E) palette plus one consistent type scale, rounded card theme and navigation bar theme.
Added reusable lib/widgets/app_card.dart (AppCard, IconBadge, SectionHeading), lib/state/calm_state.dart and four screens with rounded cards, icon tiles and an fl_chart weekly chart on Insights.
Migrated Material imports to package:material_ui/material_ui.dart to avoid Flutter 3.50 deprecation warnings; resolved null-aware collection element and ListTile Material-ancestor issues found during tests.
Captured real rendered screenshots in assets/screenshots/01-home.png through 04-profile.png with headless Chrome against flutter build web --release.
Verified with flutter analyze (0 issues), flutter test (2/2), flutter build web --release and flutter build apk --release (52.4 MB).

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-24__23-16-58.log (248 bytes) records the request to create a modern CalmCampus design using lavender, white, light blue and mint green, with attractive icons, rounded cards and consistent typography.
It follows the package installation request logged in 2026-12-24__22-20-38.log.
No other session logs were recorded for the design implementation and verification work.

---

## [607a2d1] - 2026-12-24 23:14:39 IST

- **Progression**: `0181ee8` --> `607a2d1`
- **Old Commit Hash**: `0181ee8`
- **New Commit Hash**: `607a2d1`
- **Timestamp (IST)**: `2026-12-24 23:14:39 IST`
- **Commit Message**: `chore(deps): add navigation, database, state management and chart packages`

### Progression Summary
Added go_router 18.2.1 (navigation), sqflite 2.4.8 with path/path_provider and sqflite_common_ffi_web 1.3.2 (offline SQLite on Android and web), flutter_riverpod 3.5.0 (state) and fl_chart 1.3.2 (charts).
Verified compatibility with Dart 3.14.3 / Flutter 3.50.3; hive and isar were ruled out because their latest releases still cap at Dart <3.0.0.
Generated web/sqlite3.wasm and web/sqflite_sw.js and selected the WASM database factory on web in main.dart; added test/dependencies_test.dart.
Verified with flutter analyze (0 issues), flutter test (2/2), flutter build web and flutter build apk --release (46.5 MB).

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-24__22-20-38.log (613 bytes) records the request to install Flutter packages for navigation, database, state management and charts, check compatibility and fix dependency errors.
It follows the earlier CalmCampus scaffold and GitHub push approval in the same session log.
No other session logs were recorded for the dependency resolution and build verification work.

---

## [62408ea] - 2026-12-24 22:51:44 IST

- **Progression**: `0bc95d4` --> `62408ea`
- **Old Commit Hash**: `0bc95d4`
- **New Commit Hash**: `62408ea`
- **Timestamp (IST)**: `2026-12-24 22:51:44 IST`
- **Commit Message**: `feat(calm-campus): scaffold Flutter app with Android support`

### Progression Summary
Scaffolded the CalmCampus Flutter app in Source-Code/ with package com.example.calm_campus for Android and web.
Configured Android support with Gradle 9.6.0, JDK 17, compileSdk 36 and NDK 28.2.13676358, and branded the app label as CalmCampus.
Verified with flutter analyze, flutter test and a 41.1 MB release APK build; generated build artifacts remain ignored.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-24__22-20-38.log (400 bytes) records the request to create CalmCampus in Source-Code with Android support.
It also captures the approval to commit and push changes to GitHub, matching this scaffold commit.
No other session logs were recorded for the Gradle/NDK configuration work.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
