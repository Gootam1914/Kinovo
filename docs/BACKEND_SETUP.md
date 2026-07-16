# Kinovo — Backend & Capabilities Setup

A step-by-step guide to standing up Kinovo's Firebase backend and configuring every Apple
capability the app uses. Follow it top to bottom the first time; later you can jump to the
section you need.

> The app runs without any of this in **local mode** (mock auth + on-device data). Complete this
> guide when you're ready to enable the cloud backend, push notifications, and real device data.

---

## 0. Prerequisites

```bash
# Tooling
brew install xcodegen firebase-cli
npm install -g firebase-tools    # if you prefer npm over brew for the CLI
firebase login
```

You'll also need an **Apple Developer Program** membership and access to the **Firebase Console**
(https://console.firebase.google.com).

---

## 1. Create the Firebase project

1. In the Firebase Console, click **Add project**, name it `Kinovo` (or `Kinovo-Prod`), and finish
   the wizard. Enable Google Analytics if you want Firebase Analytics.
2. In the project, click the **iOS+** icon to register an app:
   - **Bundle ID:** `org.kinovo.Kinovo` (must match `bundleIdPrefix` + target name in `project.yml`).
   - Download **`GoogleService-Info.plist`**.
3. Place the plist at `Kinovo/Resources/GoogleService-Info.plist`. It is git-ignored on purpose —
   never commit it.
4. Link the CLI to the project:
   ```bash
   cd Kinovo-iOS/backend
   firebase use --add        # select your project, alias it "default"
   ```

---

## 2. Configure Authentication

1. Console → **Build → Authentication → Get started**.
2. Enable these providers:
   - **Apple** — primary sign-in. No secret needed for the app; configure the Services ID if you
     also support web.
   - **Email/Password**.
   - **Anonymous** — powers "Continue as guest" (a sign-up wall is itself a barrier).
3. In Xcode, add the **Sign in with Apple** capability to the Kinovo target (Signing &
   Capabilities → + Capability). `AppleSignIn` already generates and hashes the nonce per
   Firebase's requirements, and `FirebaseAuthService` supports guest→Apple linking so people never
   lose data when they upgrade.

---

## 3. Enable Firestore

1. Console → **Build → Firestore Database → Create database** → **Production mode** → pick a region
   (e.g. `us-central1`; keep it consistent with your Functions region).
2. Deploy the versioned rules and indexes from this repo:
   ```bash
   cd Kinovo-iOS/backend
   firebase deploy --only firestore:rules,firestore:indexes
   ```
3. Firestore's offline persistence is enabled by default in the SDK, so the app reads/writes work
   offline and reconcile automatically.

**Rules summary** (`firestore/firestore.rules`): every user document tree is owner-scoped
(`request.auth.uid == uid`). `exerciseLibrary` is read-only to clients (seed it with the Admin
SDK). Aggregates (`progress/summary`, `streaks`, `achievements`) are function-managed and
client-read-only. `communityLocations` are readable by any signed-in user; reviews are validated
and owner-scoped.

---

## 4. Set up Cloud Storage

1. Console → **Build → Storage → Get started** → Production mode.
2. Deploy storage rules:
   ```bash
   firebase deploy --only storage
   ```
3. Layout used by the app:
   ```
   users/{uid}/progressPhotos/{photoId}.jpg          # private, owner-only
   communityLocations/{locationId}/photos/{photoId}  # readable by all signed-in users
   ```
   Rules enforce image content types and an 8 MB size cap.

---

## 5. Configure Cloud Functions

1. Install and build:
   ```bash
   cd Kinovo-iOS/backend/functions
   npm install
   npm run build
   ```
2. Test locally with the emulator suite before deploying:
   ```bash
   cd ..
   firebase emulators:start        # Auth :9099, Firestore :8080, Functions :5001, Storage :9199, UI
   ```
3. Deploy:
   ```bash
   firebase deploy --only functions
   ```

Functions included: `onUserCreate`, `onWorkoutCompleted`, `generateDailyPlan` (callable),
`nightlyPlanRollover` (03:00 daily), `sendReminder` (hourly), `onLocationReview`. Scheduled
functions require the **Blaze** (pay-as-you-go) plan and will prompt to enable Cloud Scheduler on
first deploy.

---

## 6. Add APNs for push notifications (FCM)

1. Apple Developer → **Certificates, Identifiers & Profiles → Keys → +** → enable **Apple Push
   Notifications service (APNs)** → download the `.p8` key. Note the **Key ID** and your **Team ID**.
2. Firebase Console → **Project settings → Cloud Messaging → Apple app configuration** → upload the
   `.p8`, Key ID, and Team ID.
3. In Xcode, add the **Push Notifications** capability and the **Background Modes → Remote
   notifications** option to the Kinovo target (already declared in `project.yml`'s `UIBackgroundModes`).
4. The app stores its FCM token at `users/{uid}.fcmToken`; `sendReminder` reads it to deliver
   reminders. Keep the `.p8` out of source control.

---

## 7. Configure HealthKit

1. In Xcode, add the **HealthKit** capability to the Kinovo target (already in `Kinovo.entitlements`).
2. The usage strings are set in `project.yml` (`NSHealthShareUsageDescription`,
   `NSHealthUpdateUsageDescription`). Edit the copy there if you want a different tone.
3. `HealthKitService` requests read access to sleep, resting HR, HRV, steps, and active energy, and
   write access for completed workouts. On Simulator there's no Health data, so the app falls back
   to `MockHealthService`. Test real reads on a device signed into iCloud with Health data.

---

## 8. Enable Live Activities & Dynamic Island

1. `project.yml` already sets `NSSupportsLiveActivities` (and frequent updates) on the app and
   configures the **KinovoWidgets** app-extension target.
2. Add both the app and the widget extension to the same **App Group**: `group.org.kinovo.shared`
   (Signing & Capabilities → App Groups). This is how the readiness widget and the app share data.
3. Live Activities require iOS 16.1+. `LiveActivityService` safely no-ops when activities are
   disabled, and `WorkoutLiveActivity` renders the Lock Screen + all three Dynamic Island
   presentations from the shared `WorkoutActivityAttributes`.
4. Test on a physical device (Dynamic Island needs an iPhone 14 Pro or later; the Lock Screen
   activity works on any supported device).

---

## 9. Configure Maps (MapKit & WeatherKit)

1. **MapKit** needs no key on-device; the Community map works out of the box. For MapKit JS or
   server APIs later, create a Maps key in the Apple Developer portal.
2. **WeatherKit**: Apple Developer → **Certificates, Identifiers & Profiles → Identifiers →** your
   App ID → enable **WeatherKit**. Then add the **WeatherKit** capability in Xcode. Weather is only
   queried when the person's workout location is *outdoors*.
3. **Location**: usage strings (`NSLocationWhenInUseUsageDescription`) are already set;
   `LocationService` requests when-in-use access on demand.

---

## 10. Set up security rules (review)

Rules are already written and versioned. Before going live:

```bash
# Optional: exercise rules against the emulator with the Firestore rules test SDK
firebase emulators:exec --only firestore "npm --prefix functions test"
firebase deploy --only firestore:rules,storage
```

Confirm in the Console's **Rules Playground** that a user cannot read another user's `users/{uid}`
document and that `exerciseLibrary` writes are denied from the client.

---

## 11. Generate service-account credentials

For CI or server-side scripts that use the Admin SDK:

1. Console → **Project settings → Service accounts → Generate new private key** → download the JSON.
2. Store it **outside** the repo (it's git-ignored as `backend/serviceAccountKey.json`). For local
   Admin scripts:
   ```bash
   export GOOGLE_APPLICATION_CREDENTIALS="/absolute/path/serviceAccountKey.json"
   ```
3. For CI, add it as an encrypted repository secret (see §14) rather than a file.

---

## 12. Add GoogleService-Info.plist (recap)

Ensure `Kinovo/Resources/GoogleService-Info.plist` exists (from §1). After `xcodegen generate`,
confirm it is a member of the **Kinovo** target in Xcode (File Inspector → Target Membership). The
`AppBootstrap.configure()` call runs `FirebaseApp.configure()` at launch when the SDK is present.

---

## 13. Configure build settings

- **Deployment target:** iOS 18.0 (set in `project.yml`).
- **Swift concurrency:** `SWIFT_STRICT_CONCURRENCY = complete`.
- **Signing:** set `DEVELOPMENT_TEAM` in `project.yml`, then `xcodegen generate`. Use Automatic
  signing for development.
- **Capabilities checklist** (all on the Kinovo target): HealthKit, Push Notifications, Background
  Modes (Remote notifications), App Groups (`group.org.kinovo.shared`), Sign in with Apple,
  WeatherKit. The KinovoWidgets target also needs the App Group.
- Add the **Firebase** Swift package (already declared in `project.yml`) — Xcode resolves it on open.

---

## 14. Set up GitHub Actions for CI/CD

`.github/workflows/ci.yml` already defines three jobs: shared-package tests (`swift test`), app
build + test on a simulator (via XcodeGen), and a Cloud Functions build. To enable deploys:

1. Create a **Firebase CI token** or (preferred) a service-account JSON and add it as a repository
   secret, e.g. `FIREBASE_SERVICE_ACCOUNT`.
2. Add a deploy job gated on `main`:
   ```yaml
   deploy-backend:
     needs: [functions-lint]
     if: github.ref == 'refs/heads/main'
     runs-on: ubuntu-latest
     steps:
       - uses: actions/checkout@v4
       - uses: actions/setup-node@v4
         with: { node-version: 20 }
       - run: npm --prefix Kinovo-iOS/backend/functions ci
       - run: npx firebase-tools deploy --only functions,firestore,storage --project "$PROJECT_ID"
         env:
           GOOGLE_APPLICATION_CREDENTIALS: ${{ github.workspace }}/sa.json
           PROJECT_ID: your-project-id
   ```
   Write the secret to `sa.json` in a prior step from `${{ secrets.FIREBASE_SERVICE_ACCOUNT }}`.
3. For TestFlight uploads, add a `fastlane` lane and store the App Store Connect API key as secrets.

---

## 15. Deploy the backend

Full first deploy:

```bash
cd Kinovo-iOS/backend
npm --prefix functions install
npm --prefix functions run build
firebase deploy --only firestore:rules,firestore:indexes,storage,functions
```

Seed the global exercise library (client can't write it) with a one-off Admin script or the
emulator UI, importing the movements from `KinovoShared/.../ExerciseCatalog.swift` as the starting
set.

---

## Troubleshooting

- **App launches but auth does nothing** → `GoogleService-Info.plist` is missing or not in the
  target; the app falls back to mock auth. Re-check §1/§12.
- **Scheduled functions fail to deploy** → enable the Blaze plan and Cloud Scheduler API.
- **Live Activity never appears** → test on a physical device; ensure the App Group matches on both
  targets and `NSSupportsLiveActivities` is set.
- **HealthKit returns nothing on Simulator** → expected; use a device or the built-in mock.
- **Rules deny a read you expect** → use the Console Rules Playground with a real UID to confirm
  ownership matches the document path.
