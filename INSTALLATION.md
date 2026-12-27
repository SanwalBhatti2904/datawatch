# Installation and development

## Requirements

- Flutter 3.50 or newer.
- JDK 17 or newer; JDK 21 is also supported by the current project setup.
- Android SDK Platform 35 or newer.
- Android NDK `28.2.13676358`.

Run `flutter doctor -v` and resolve Android toolchain issues before building.

## Run on a physical Android phone

1. Enable Developer options and USB debugging on the phone.
2. Connect it by USB, unlock it, and accept the computer authorization prompt.
3. From the project root, run:

   ```bash
   flutter pub get
   flutter devices
   flutter run -d <device-id>
   ```

For low-resource computers, limit Gradle concurrency:

```bash
GRADLE_OPTS="-Dorg.gradle.workers.max=2 -Dorg.gradle.parallel=false" \
flutter run -d <device-id> --debug --no-pub
```

The first Android build can take a while because Gradle downloads dependencies.
Later runs reuse those downloads. Press `r` in the Flutter terminal for hot
reload.

## Run on an Android emulator

Create and start a virtual device in Android Studio's Device Manager, then run
`flutter devices` and use the emulator ID with `flutter run -d <device-id>`.
A USB-connected phone is a physical test device, not an emulator.

## Generated sources

Generated Drift code is checked into the repository, so normal setup does not
need build_runner. If database table definitions change, run:

```bash
dart run build_runner build
```

## Test and analyze

```bash
flutter test
flutter analyze
```

`flutter analyze` currently reports informational lints and deprecation
notices; it has no Dart errors. See [docs/TESTING_REPORT.md](docs/TESTING_REPORT.md).

## Release builds

Debug builds are automatically signed for development and personal testing.
For a privately signed release APK or a Play Store App Bundle, follow
[docs/ANDROID_RELEASE.md](docs/ANDROID_RELEASE.md). Never commit the keystore
or `android/key.properties`.
