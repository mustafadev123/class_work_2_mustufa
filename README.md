# Cloud Quest

Cloud Quest is a small Firebase learning journey for CW-02. It follows the **graduate pathway**: the core learner flow is paired with an automated emulator test for an authentication, read-only, reward, or duplicate-completion boundary.

## Phase plan

1. **Foundation** - Vite app, Firebase configuration, rules, Functions shell, and emulator setup.
2. **Core flow** - Authentication, protected challenge view, learner progress, and sign-out.
3. **Trust boundaries** - Read-only Quest Coach tool, idempotent callable reward, and graduate emulator test.
4. **Verification** - Build/deploy checks, evidence, and a 100–150 word reflection.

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
