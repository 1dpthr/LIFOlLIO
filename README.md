# LIFOLIO — Flutter MVP foundation

**Everything you own. Everything you've earned.**

A local-first personal records app for assets, achievements and important documents.

## Current implementation
- Premium Midnight Blue visual system with Light, Dark and System theme selection.
- Four primary destinations: Home, Assets, Achievements and Documents.
- Central Add action for all three record types.
- Local record persistence using SharedPreferences (MVP storage adapter; designed to be replaced by Drift/SQLite in the next hardening pass).
- Create, view, edit and delete records across the three modules.
- Search across records and category filters within modules.
- Dedicated asset and achievement forms for purchase/warranty details, milestone dates and skills.
- PDF/JPG/JPEG/PNG document import, copied into app-private documents storage.
- Filename-keyword category suggestions with an explicit user confirmation/edit step and optional record linking.
- Separate category, detail and import screens, plus persistent appearance, currency and privacy preferences.
- Document opening through the device's registered file handler.

## Run
1. Install Flutter stable and Android Studio / Android SDK.
2. Extract this project.
3. Run `flutter pub get`.
4. Run `flutter run` with an Android device or emulator selected.
5. To build an Android install package, run `flutter build apk`.
6. To run the Windows desktop app, run `flutter run -d windows` from a Windows machine with Visual Studio C++ desktop tools installed.

## Important next implementation passes
This is the clean-start MVP foundation, not a claim that every prototype feature is complete. Remaining passes include asset photo previews, warranty reminders and maintenance history, richer document preview/link management, profile editing, more robust SQLite/Drift persistence and migrations, and final visual comparison against the latest Figma Make prototype.

## Branding asset
The supplied LIFOLIO logo is `assets/branding/LIFOLIO-removebg-preview.png`. A square crop is saved as `assets/branding/lifolio_app_icon.png` for UI and launcher use. Android and iOS launcher icons are configured from these assets; regenerate them with `dart run flutter_launcher_icons`.
