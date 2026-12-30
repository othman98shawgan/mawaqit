# Changelog

## [1.1.0] - 2026-12-30

### Added
- Prayer alarms with custom Adhan audio, snooze support, dedicated ringing screen, battery optimization guide, and unified per-prayer alerts modal (notifications, reminders, and alarms).
- In-app GPS Qibla finder with live compass and distance to Makkah (Android & iOS).
- Al-Ma'thurat page with morning/evening adhkar, hadith modal, counter with haptic feedback, and vibrate toggle.
- iOS platform support with notifications, reminders, and scheduling.
- Custom prayer times CSV import, place management, and downloadable CSV template.
- Swipe navigation between days in Calendar view using a `PageController`.

### Changed
- Replaced the navigation drawer with a 5-tab bottom navigation bar.
- Migrated UI components and themes to Material 3 conventions.
- Cleaned up the More section and expanded the unit and widget test suite.

### Fixed
- Fixed year-boundary `RangeError` crash in `PrayerClockWidget` on December 30 after Isha and January 2 before Fajr.
- Enforced single-instance behavior on Windows desktop and restored the existing window on launch.
- Refreshed today's date and prayer times when resuming the app or crossing midnight.
- Enabled snoozing ringing prayer alarms using hardware volume and power buttons on Android.
- Prevented the app from displaying over the lock screen unless a prayer alarm is actively ringing.
- Auto-stopped unstopped prayer alarms after 5 minutes and prevented stale alarms from re-ringing on app launch.
- Optimized app startup by caching prayer JSON and removing duplicate Android raw audio assets.
- Preserved and recovered Excel-truncated CSV dates, properly disposed modal `TextEditingController`s, and cancelled stale alarms before rescheduling upcoming prayers.

## [1.0.9] - 2026-10-26

### Added
- Windows desktop platform support with system tray integration, window aspect-ratio locking, and local notifications.
- Developer indicator prefix `[DEV]` for debug builds in application name, title, and drawer.
- ProGuard rules and resource keep configuration (`keep.xml`) for `flutter_local_notifications`.

### Fixed
- Resolved Android release notification delivery and background crashes on scheduled alarms.
- Fixed startup splash screen hang by handling timezone lookups with timeout fallbacks and non-blocking prayer scheduling.
- Fixed race condition where notification toggle status was read asynchronously after prayer scheduling began.

### Changed
- Refactored user-facing strings across notifications, settings, and dialogs into Arabic and English localization (`l10n`).
- Standardized Android notification channels with high priority and importance.
