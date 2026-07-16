# Kinovo

> **Fitness that fits your life.**

Kinovo is an adaptive fitness companion for iOS. Most fitness apps ask *"how can this person work
harder?"* Kinovo asks *"what is preventing this person from exercising today?"* — and removes that
barrier. Poor sleep becomes a recovery day. A packed schedule becomes a five-minute session. No
gym becomes a bodyweight plan. Sore legs become an upper-body day. The person never has to
redesign their own workout.

This repository contains the complete iOS client, a shared Swift package, a WidgetKit extension
with Live Activities, a full Firebase backend, tests, and CI.

---

## Table of contents

1. [Highlights](#highlights)
2. [Architecture](#architecture)
3. [Project structure](#project-structure)
4. [Getting started](#getting-started)
5. [Backend](#backend)
6. [API keys & secrets](#api-keys--secrets)
7. [Deployment](#deployment)
8. [Testing](#testing)
9. [Accessibility](#accessibility)
10. [Future improvements](#future-improvements)

---

## Highlights

- **Adaptive planning engine** — a transparent, on-device, deterministic rules engine that reads
  sleep, heart-rate signals, mood, time, equipment, location, weather, soreness, and recovery to
  build a plan around the person's real day. Core ML and Apple Foundation Models plug in as
  optional enhancers behind a protocol.
- **Barrier-first UX** — every plan names what it adapted around ("you didn't sleep much — so we
  kept it light"), and offers one-tap adaptations (less time, no equipment, sore legs, easier).
- **Deeply accessible** — VoiceOver, Dynamic Type, Reduce Motion / Transparency, large tap
  targets, color-blind-safe status colors, and first-class seated & wheelchair workout modes.
- **Live Activities & Dynamic Island** — a native in-workout experience on the Lock Screen and
  Dynamic Island with timer, current/next exercise, heart rate, calories, and progress.
- **Community map** — MapKit discovery of accessible parks, trails, courts, and outdoor gyms with
  accessibility, lighting, water, shade, crowd, and safety details.
- **Offline-first** — SwiftData is the local source of truth; Firestore syncs in the background.

---

## Architecture

**MVVM + Clean Architecture** with strict inward-pointing dependencies. Full detail lives in
[`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md); the short version:

```
Presentation (SwiftUI + @Observable ViewModels)
        │  depends on
Domain  (pure Swift: entities, enums, use cases, AdaptationEngine)   ← in KinovoShared
        │  realized by
Data    (repositories: SwiftData + Firestore, offline-first)
        │  built on
Services (Auth, Health, Location, Weather, Notifications, LiveActivity, ML)
```

- **Domain is pure** — the `KinovoShared` Swift package imports only `Foundation`. It holds the
  entities, enums, and the entire adaptation engine, so the logic is testable in isolation and
  ready to be reused by a future watchOS app.
- **Everything is a protocol.** Services and repositories are protocols; ViewModels receive them
  through the `AppContainer` composition root. No singletons in feature code, and every screen has
  a fully-mocked preview/test path via `AppContainer.preview()`.
- **The engine is a pure function** of a `ContextSnapshot`. Same input → same plan → fully
  unit-testable (`KinovoShared/Tests`).
- **State** uses the Observation framework (`@Observable`). Each screen exposes a `ViewState`
  enum (`loading / loaded / empty / error`) rendered uniformly by `ViewStateContainer`.

### The adaptation engine

```
ContextSnapshot ──► ReadinessCalculator ─► score + band
                └─► BarrierDetector ─────► [Barrier]
                                     └────► AdaptationEngine.decide()
                                                   └─► WorkoutComposer ─► Workout
                                                   └─► rationale + recommendations
```

`AdaptationEngine.makePlan(...)` orchestrates these into a `DailyPlan`. An optional
`AdaptationEnhancer` (Core ML readiness model, Foundation Models coach copy, or a server LLM) can
refine the result without changing the contract — it is off by default so behavior stays
deterministic and free.

---

## Project structure

```
Kinovo-iOS/
├─ project.yml                # XcodeGen definition — the source of truth for the Xcode project
├─ Kinovo/                    # App target
│  ├─ App/                    # @main, SessionStore, RootView, MainTabView
│  ├─ Core/                   # DesignSystem, Navigation, DependencyInjection, Utilities, Extensions
│  ├─ Domain/UseCases/        # ContextAssembler, PlanCoordinator (app-level orchestration)
│  ├─ Data/                   # Persistence (SwiftData), Remote (Firebase), Repositories
│  ├─ Services/               # Auth, Health, Location, Weather, Notifications, LiveActivity, ML
│  └─ Features/               # Onboarding, Home, TodayPlan, Workout, Progress, Community, Profile
├─ KinovoShared/              # SPM package: pure domain + adaptation engine + tests (watchOS-ready)
├─ KinovoWidgets/             # WidgetKit: Live Activity / Dynamic Island + readiness widget
├─ KinovoTests/               # XCTest app-layer tests
├─ KinovoUITests/             # XCUITest smoke tests
├─ backend/                   # Firebase: rules, indexes, Cloud Functions (TS), firebase.json
├─ docs/                      # ARCHITECTURE.md, BACKEND_SETUP.md
└─ .github/workflows/ci.yml   # CI: shared tests, app build/test, functions build
```

---

## Getting started

### Requirements

- Xcode 16 or later, iOS 18.0 deployment target
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)
- Node 20 (for the backend / Cloud Functions)
- An Apple Developer account (for HealthKit, Live Activities, Sign in with Apple, push)

### 1. Generate the Xcode project

The `.xcodeproj` is generated from `project.yml` (it is intentionally git-ignored so merge
conflicts on project files never happen):

```bash
cd Kinovo-iOS
xcodegen generate
open Kinovo.xcodeproj
```

### 2. Set your team & bundle identifiers

In `project.yml`, set `DEVELOPMENT_TEAM` to your Apple Developer Team ID and adjust the
`bundleIdPrefix` (default `org.kinovo`) if needed, then re-run `xcodegen generate`.

### 3. Add Firebase (optional for first run)

The app runs immediately in **local mode** with mock auth and on-device data — no Firebase
required. To enable the cloud backend, follow [`docs/BACKEND_SETUP.md`](docs/BACKEND_SETUP.md) and
drop your `GoogleService-Info.plist` into `Kinovo/Resources/`. The DI container detects the
Firebase SDK and switches to `FirebaseAuthService` automatically.

### 4. Run

Select the **Kinovo** scheme and an iOS 18 simulator or device, and run. On the simulator, mocked
HealthKit and weather data power the experience; on device, real HealthKit/WeatherKit/CoreLocation
are used once you grant permissions.

---

## Backend

Firebase provides authentication, Firestore, Storage, Cloud Functions, Messaging, and Analytics.
Everything is defined as code under `backend/`:

| File | Purpose |
|---|---|
| `firebase.json` | Project config + local emulator ports |
| `firestore/firestore.rules` | Per-collection security rules (owner-scoped by default) |
| `firestore/firestore.indexes.json` | Composite indexes for plan/progress/community queries |
| `storage.rules` | Image-only, size-limited, owner-scoped storage rules |
| `functions/src/index.ts` | Cloud Functions (streaks, aggregates, achievements, rollover, reminders, rating rollups) |

**Collections:** `users`, `dailyPlans`, `workouts`, `exerciseLibrary`, `progress`,
`communityLocations`, `streaks`, `preferences`, `notifications`, `achievements`,
`friendConnections`, `aiRecommendations`, `analytics`. Schemas, relationships, and indexes are
documented in [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) §4.

**Cloud Functions:**
- `onUserCreate` — seeds preferences, streak, achievements.
- `onWorkoutCompleted` — recomputes streaks, monthly volume, achievements, and the progress summary.
- `generateDailyPlan` (callable) — server-side plan fallback / LLM extension point.
- `nightlyPlanRollover` (scheduled) — expires stale plans.
- `sendReminder` (scheduled) — delivers due FCM reminders honoring quiet hours.
- `onLocationReview` — recomputes a location's aggregate rating.

Run the full backend locally with the emulator suite:

```bash
cd backend
npm --prefix functions install
firebase emulators:start
```

---

## API keys & secrets

Kinovo needs no third-party API keys for its core experience — the adaptation engine is
on-device and WeatherKit/MapKit/HealthKit use your Apple entitlements. The only credentials are
Firebase's, and **none of them are committed**:

| Secret | Where it goes | Committed? |
|---|---|---|
| `GoogleService-Info.plist` | `Kinovo/Resources/` | ❌ (git-ignored) |
| APNs auth key (`.p8`) | Firebase Console → Cloud Messaging | ❌ |
| Service account JSON | Local `firebase` CLI / CI secret | ❌ |
| Optional LLM key (future) | Cloud Functions secret via `firebase functions:secrets:set` | ❌ |

`.gitignore` already excludes `GoogleService-Info.plist`, `*.p8`, `*.p12`, service-account JSON,
and `backend/functions/.env`. If you enable a server LLM later, store its key with Firebase
Secret Manager — never in source.

---

## Deployment

**Backend**

```bash
cd backend
firebase deploy --only firestore:rules,firestore:indexes,storage,functions
```

**App (TestFlight / App Store)**

1. `xcodegen generate` and archive the **Kinovo** scheme (Product → Archive).
2. Ensure capabilities are enabled (see `docs/BACKEND_SETUP.md`): HealthKit, Push, App Groups
   (`group.org.kinovo.shared`), Sign in with Apple, Live Activities.
3. Upload to App Store Connect and submit to TestFlight, then the App Store.

CI (`.github/workflows/ci.yml`) runs the shared-package tests, generates the project and runs the
app test suite on a simulator, and builds the Cloud Functions on every push and PR. A release
lane can be added to `fastlane/` for automated TestFlight uploads.

---

## Testing

- **`KinovoShared/Tests`** — the highest-value tests: the readiness calculator, barrier detector,
  workout composer, and full engine behavior (illness → rest, no equipment → bodyweight,
  wheelchair mode → only wheelchair-friendly moves, crunched time → fits the budget, determinism).
  Run with `swift test` in `KinovoShared/`.
- **`KinovoTests`** — app-layer integration over the mocked `AppContainer.preview()`
  (`PlanCoordinator`, progress aggregation).
- **`KinovoUITests`** — launch smoke test.

```bash
# Fast, no Xcode project needed:
cd KinovoShared && swift test

# Full app suite:
xcodegen generate
xcodebuild test -scheme Kinovo -destination 'platform=iOS Simulator,name=iPhone 16'
```

---

## Accessibility

Accessibility is a core feature, not a pass. Kinovo supports VoiceOver (semantic labels, combined
elements, header traits), Dynamic Type (all text uses semantic font roles), Reduce Motion
(animations degrade to fades/instant), Reduce Transparency (shadows/materials drop out), large
44×44pt tap targets, color-blind-safe status colors (green/amber/blue, never green/red), haptics
via a central `Haptics` helper, video captions support, and dedicated **seated** and
**wheelchair-friendly** workout modes that filter the entire exercise catalog.

---

## Future improvements

- Wire the live Firebase SDK end-to-end and background sync reconciliation.
- watchOS companion app (extract the already-isolated `KinovoShared` logic) with WorkoutKit.
- Core ML readiness model and Foundation Models coaching copy on supported devices.
- MapKit clustering, user-submitted locations with moderation, and social streaks.
- Full localization, snapshot tests, and an App Store accessibility audit.
- iPad and Shortcuts / App Intents support.

---

Built to feel handcrafted, calm, and genuinely inclusive — because everyone deserves the
opportunity to become healthier, regardless of their circumstances.
