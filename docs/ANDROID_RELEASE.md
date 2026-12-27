# Android builds and release signing

## Choose app identity before publishing

The current package/application ID is `dev.datawatch.datawatch`. It is fine
for personal testing, but choose a permanent ID you control before the first
Google Play upload. Changing the ID later creates a different Play app.
Release builds use the version in `pubspec.yaml` (`version: name+build`); bump
the build number after `+` for each upload.

## Debug build for your own phone

Debug builds are automatically signed with Flutter's development key. Use
this for day-to-day testing:

```bash
flutter pub get
flutter run -d <device-id>
```

The development key is not suitable for public distribution. It is not the
release signing key.

## Create and protect a private signing key

First verify that JDK's `keytool` is available:

```bash
java -version
keytool -help
```

Create the key once and make a secure backup. Do not commit the keystore or
`android/key.properties` to GitHub. Anyone with this key and its passwords
can sign app updates as you. If the only copy is lost, you may not be able to
update a sideloaded app; Google Play's upload-key reset process is a separate
Play Console recovery option.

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

Restrict local file access:

```bash
chmod 600 "$HOME/.android/datawatch-upload.jks" android/key.properties
```

Verify Git ignores the private configuration:

```bash
git check-ignore -v android/key.properties
```

Never share either file. A build machine needs access to both, but the
keystore should remain outside the repository.

## Build a signed APK for direct installation

The default APK includes supported Android ABIs in one installable file.
Build it from the project root:

```bash
cd /path/to/datawatch
GRADLE_OPTS="-Dorg.gradle.workers.max=2 -Dorg.gradle.parallel=false" \
flutter build apk --release
```

The output is:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Install it on a connected, authorized phone:

```bash
adb devices
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

If the phone has the debug-signed app installed, Android will reject an
update signed with your private release key. You must uninstall the debug
build before installing the release APK, which deletes that app's local
database/settings. Export anything you need first. An APK already signed
with the same private key can be updated using `adb install -r`.

## Build for Google Play

Google Play normally expects an Android App Bundle (AAB), not an APK:

```bash
GRADLE_OPTS="-Dorg.gradle.workers.max=2 -Dorg.gradle.parallel=false" \
flutter build appbundle --release
```

The bundle is written to `build/app/outputs/bundle/release/app-release.aab`.
Upload this AAB in Play Console. Google Play App Signing manages the key used
to sign APKs delivered to users; the locally configured key is the upload
key. Keep your upload key and passwords protected.

Release packaging intentionally fails with an actionable setup message if
the private signing configuration is missing; it never falls back to a debug
key. To test the guard before configuring signing:

```bash
cd android
./gradlew :app:validateSigningRelease
```

This command is expected to fail until `android/key.properties` and the
keystore are configured.

## Before publishing on Google Play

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

