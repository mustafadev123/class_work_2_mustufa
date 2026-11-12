# Cloud Quest Android client

This Flutter client replaces the Vite UI for the physical Android-device
pathway. The existing Firebase Functions, Firestore rules, data model, and
graduate emulator test remain shared with the web client.

## Planned phases

1. Flutter/Firebase foundation and Android configuration.
2. Authentication, challenge, and learner progress screens.
3. Gemini-backed coach and trusted callable reward integration.
4. Physical-device verification, screenshots, APK build, and documentation.

Gemini credentials must remain server-side in the trusted Functions environment.
They must not be placed in the Flutter application or committed to source control.
