# Android Assistant Foundation

This Android library and sample app provide user-initiated Android Shortcuts/AppFunctions, bounded share-sheet text and image processing, local SQLCipher-backed storage, and a Play Billing client boundary.

## Build and test

Use JDK 17 and install the Android SDK 37.1 platform, Android Build Tools 36.0.0, and an API 37 emulator image. Set `ANDROID_HOME` or `ANDROID_SDK_ROOT` to the SDK location before running Gradle.

```shell
./gradlew :android-assistant-kit:testDebugUnitTest
./gradlew :android-assistant-kit:connectedDebugAndroidTest :sample-app:connectedDebugAndroidTest
./gradlew :sample-app:assembleDebug
```

The AppFunctions service is indexed only on supported Android 16+ systems and may be invoked only by authorized system callers. The sample shortcuts and local UI can be tested without an Assistant account. Production Google Play products, trusted purchase-token verification, OAuth integrations, and remote synchronization are not configured here; the adapter fails closed without an injected verifier.

Shared images are accepted only from explicit `content://` share intents, are capped before decoding, and are processed on-device. SQLCipher's random passphrase is wrapped using Android Keystore and stored in app-private no-backup storage; opening the database requires `LocalDataConsent.USER_CONFIRMED`. The host app must obtain that confirmation before opening the store. No credentials or production purchase identifiers are included.