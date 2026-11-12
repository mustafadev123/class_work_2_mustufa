# Cloud Quest Android client

This Flutter client replaces the Vite UI for the physical Android-device
pathway. The existing Firebase Functions, Firestore rules, data model, and
graduate emulator test remain shared with the web client.

## Completed phases

1. Flutter/Firebase foundation and Android configuration.
2. Authentication, challenge, and learner progress screens.
3. OpenAI-backed coach and trusted callable reward integration.
4. Physical-device verification, screenshots, release APK build, and documentation.

OpenAI credentials must remain server-side in the trusted Functions environment.
They must not be placed in the Flutter application or committed to source control.

## Build

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

The APK is written to
`build/app/outputs/flutter-apk/app-release.apk`.
