# Cloud Quest

Cloud Quest is a small Firebase learning journey for CW-02. It follows the **graduate pathway**: the core learner flow is paired with an automated emulator test for an authentication, read-only, reward, or duplicate-completion boundary. The Android client is implemented in Flutter for physical-device testing.

## Phase plan

1. **Foundation** - Vite app, Firebase configuration, rules, Functions shell, and emulator setup.
2. **Core flow** - Authentication, protected challenge view, learner progress, and sign-out.
3. **Trust boundaries** - Read-only Quest Coach tool, idempotent callable reward, and graduate emulator test.
4. **Verification** - Build/deploy checks, evidence, and a 100–150 word reflection.

## Flutter Android client

The mobile client is in [mobile_app](./mobile_app). It uses the same Firebase Auth,
Firestore, callable Functions, rules, and data model as the original web client.
The connected Android-device workflow uses the local emulators without requiring
the Blaze billing plan:

```powershell
$env:FIRESTORE_EMULATOR_HOST = "127.0.0.1:8080"
Push-Location functions
npm.cmd run seed
Pop-Location

Push-Location mobile_app
flutter pub get
flutter run -d <device-id> --dart-define=FIREBASE_EMULATOR_HOST=<laptop-ip>
Pop-Location
```

For the Quest Coach, place the OpenAI key only in the local
`functions/.secret.local` file as `OPENAI_API_KEY=...`; never put it in Flutter,
`.env.local`, screenshots, or Git. The callable Function reads the key
server-side and sends only the learner's question, challenge, and completion
state to the OpenAI Responses API.

## Local setup

```powershell
Copy-Item .env.example .env.local
npm.cmd install
Push-Location functions
npm.cmd install
Pop-Location
npm.cmd run build
```

The Firebase web configuration is supplied through `.env.local`; service-account credentials must never be placed in the client environment.

## Graduate evidence

The final README will record the emulator test command and result, the Hosting URL, the Auth → Firestore → callable Function trust boundary, the coach safety check, and the duplicate-completion result.

## Data model

- `challenges/today` stores shared challenge content and is read-only to clients.
- `users/{uid}/progress/today` stores private learner progress and is read-only to clients.
- Only the authenticated learner can read their progress; reward writes will be handled by the trusted callable Function in Phase 3.

## Seed the challenge

With the Firestore emulator running, seed the shared challenge:

```powershell
$env:FIRESTORE_EMULATOR_HOST = "127.0.0.1:8080"
Push-Location functions
npm.cmd run seed
Pop-Location
```

## Graduate verification

The automated graduate boundary test is:

```powershell
$jdk = Get-ChildItem "C:\Program Files\Microsoft" -Directory | Where-Object { $_.Name -like "jdk-21*" } | Select-Object -First 1
$env:JAVA_HOME = $jdk.FullName
$env:Path = "$($jdk.FullName)\bin;$env:Path"
Push-Location functions
npm.cmd test
Pop-Location
```

Result: **1 test passed**. An authenticated learner can read the challenge, while a direct client write attempting to award `999` points is denied by Firestore Rules.

The web production build also passes with `npm.cmd run build`.

## Reflection (graduate pathway)

The Quest Coach is a callable Firebase Function that reads the shared challenge and signed-in learner progress before requesting one concise hint from OpenAI. I checked safety by attempting a direct client write to the reward document; Firestore Rules denied it, and the reward Function derives the UID from verified Auth context. Completion is explicit, and a transaction makes the 10-point First Quest reward idempotent on retries. The limitation is that local device verification depends on a running emulator and a locally configured OpenAI secret; a production deployment would also require a billing-enabled Firebase project. A next step is adding automated coverage for duplicate callable completion and adversarial coach prompts. No client receives service credentials.

## Deployment

The configured Firebase project is `cloud-quest-mustufa`. After enabling the required services, run:

```powershell
npm.cmd run build
npx.cmd firebase-tools deploy --only hosting,functions,firestore:rules
```

Hosting URL: **pending course project configuration**.
