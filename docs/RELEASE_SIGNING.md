# Android Release Signing Guide

> **Note:** Never commit real `.jks` / `.keystore` files or `key.properties`. Both are already excluded by the repository `.gitignore`.

## 1. Generate an Upload Keystore (Once)

Run with JDK 17+ (`keytool`):

```bash
keytool -genkey -v -keystore android/upload-keystore.jks ^
  -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 ^
  -alias upload
```

## 2. Create `android/key.properties`

Copy `Source-code/Greenora/android/key.properties.example` to `Source-code/Greenora/android/key.properties` and fill in your real keystore credentials locally:

```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=../upload-keystore.jks
```

## 3. Configure `android/app/build.gradle.kts`

Load `key.properties` when present and wire it into `signingConfigs.create("release")`, falling back safely to debug signing only for local development.

## 4. Build Signed Release Artifacts

```bash
cd Source-code/Greenora
flutter build apk --release
flutter build appbundle --release
```

## 5. Back Up Securely

Store a copy of your `.jks` keystore and passwords in a secure password manager. Losing the upload key requires requesting a reset in Google Play Console.
