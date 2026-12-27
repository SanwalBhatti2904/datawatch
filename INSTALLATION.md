# Installation

## Run on a connected Android device
1. Install Flutter 3.50+, JDK 17+, Android SDK 35+, and NDK 28.2.13676358.
2. Enable USB debugging and authorize the computer on the phone.
3. Run `flutter pub get`, then `flutter devices`.
4. Start with `flutter run -d <device-id>`.

Debug builds are signed automatically for personal testing. For private
release-key setup, signed APKs, or Play Store App Bundles, see
[docs/ANDROID_RELEASE.md](docs/ANDROID_RELEASE.md).
