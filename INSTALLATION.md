# Installation

## From source (recommended)
1. Install Flutter 3.50+, JDK 17+, Android Studio SDK (API 35) + NDK.
2. `flutter pub get`
3. `dart run build_runner build --delete-conflicting-outputs`
4. `flutter run` (device connected) or `flutter build apk --release`
5. Install: `adb install build/app/outputs/flutter-apk/app-release.apk`

## APKs
Debug and release APKs are produced by the commands above on a machine
with ≥10 GB free disk (see KNOWN_LIMITATIONS — this sandbox ran out).
