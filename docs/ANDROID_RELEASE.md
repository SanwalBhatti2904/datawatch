# Android builds and release signing

## Debug build for your own phone

Debug builds are automatically signed with Flutter's development key. Use
this for day-to-day testing:

```bash
flutter pub get
flutter run -d <device-id>
```

The development key is not suitable for public distribution. It is not the
release signing key.

## Create a private upload/release key

Create the key once and keep at least one secure backup. Do not commit the
keystore or `android/key.properties` to GitHub. If the only copy is lost,
you may not be able to update an app distributed outside Play.

```bash
mkdir -p "$HOME/.android"
keytool -genkeypair -v \
  -keystore "$HOME/.android/datawatch-upload.jks" \
  -storetype JKS \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias datawatch-upload
```

`keytool` prompts for the keystore password, key password, and certificate
details. Keep the passwords in a password manager; do not put real values in
shell history, source files, screenshots, or commits.

Create `android/key.properties` locally (this file is ignored by Git) with
the values below. Replace the example path and placeholders; use the same
passwords entered for `keytool`.

```properties
storeFile=/home/your-user/.android/datawatch-upload.jks
storePassword=YOUR_STORE_PASSWORD
keyAlias=datawatch-upload
keyPassword=YOUR_KEY_PASSWORD
```

Verify Git ignores the private configuration:

```bash
git check-ignore -v android/key.properties
```

Never share either file. A build machine needs access to both, but the
keystore should remain outside the repository.

## Build and install a signed APK

```bash
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

For Google Play, build an Android App Bundle instead:

```bash
flutter build appbundle --release
```

The bundle is written to `build/app/outputs/bundle/release/app-release.aab`.
The release build intentionally fails with a setup message if the private
signing configuration is missing.

The release key will not match the debug key used by `flutter run`. Android
therefore will not update an installed debug app with the signed release
APK. Export any data you need first, then uninstall the debug app before
installing the release APK:

```bash
adb uninstall dev.datawatch.datawatch
adb install build/app/outputs/flutter-apk/app-release.apk
```

Uninstalling removes local app data. Do not do this until you have exported
or otherwise saved anything you need.

## Before publishing on Google Play

- Decide the permanent `applicationId`. The current value is
  `dev.datawatch.datawatch`; choose a unique ID you control before the first
  Play upload. Changing it later creates a different app.
- Update the app version in `pubspec.yaml` for each release. Increase the
  build number after the `+` every time you upload a new build.
- Publish a privacy-policy URL and enter it in Play Console. The current
  source policy is
  [PRIVACY.md](https://github.com/SanwalBhatti2904/datawatch/blob/main/PRIVACY.md).
- Complete Play's Data safety and foreground-service declarations. Review
  the current Google Play policies for notification and `dataSync`
  foreground-service use before submitting.
- Test a signed release on a physical device, including first launch,
  notification permission allow/deny, monitoring start/stop, speed test,
  database persistence, and upgrade from the prior release.
- Keep the upload key and passwords backed up privately. Do not upload
  keystores, passwords, `android/key.properties`, APKs, or AABs to the source
  repository.

