# Kinovo — Architecture

> Fitness that fits your life.

Kinovo is an adaptive fitness companion. Where most fitness apps optimize for *effort*,
Kinovo optimizes for *access*: every screen, model, and service is built to answer one
question — **"What is preventing this person from exercising today, and how do we remove it?"**

This document is the single source of truth for how the app is structured. It covers the
ten foundational areas: architecture, folder structure, backend, Firestore schema, auth,
service layer, data models, navigation, state management, and the roadmap.

---

## 1. Architecture

Kinovo uses **MVVM + Clean Architecture**, organized into four concentric layers. Dependencies
always point *inward*: outer layers know about inner layers, never the reverse.

```
┌───────────────────────────────────────────────────────────────┐
│  Presentation (SwiftUI Views + @Observable ViewModels)          │
│    Features/*  ·  Core/DesignSystem  ·  Core/Navigation         │
├───────────────────────────────────────────────────────────────┤
│  Domain (pure Swift, no framework imports)                      │
│    Entities · Enums · UseCases · AdaptationEngine               │
├───────────────────────────────────────────────────────────────┤
│  Data (repositories translate between Domain ⇄ storage)         │
│    Repositories · Persistence(SwiftData) · Remote(Firestore)    │
├───────────────────────────────────────────────────────────────┤
│  Services / Infrastructure (device + cloud capabilities)        │
│    Auth · Health · Location · Weather · Notifications · ML      │
└───────────────────────────────────────────────────────────────┘
```

**Key rules**

- **The Domain layer imports nothing but `Foundation`.** No SwiftUI, no Firebase, no HealthKit.
  This keeps business logic testable and portable (it will be reused by the future watchOS app).
- **ViewModels depend on protocols, never concrete services.** They receive their dependencies
  through the DI container, so any service can be swapped for a mock in tests or previews.
- **Repositories are the only components that know about both SwiftData and Firestore.** They
  present a single async API to the domain and hide the offline-first sync strategy.
- **The Adaptation Engine is a pure function** of a snapshot of the user's context. Given the
  same context it always produces the same plan — which makes it unit-testable and predictable.

### Why these choices

| Decision | Rationale |
|---|---|
| `@Observable` (Observation framework) over `ObservableObject` | Finer-grained view updates, less boilerplate, iOS 17+ native. |
| SwiftData for local truth | First-party, integrates with SwiftUI, offline-first by default. |
| Firestore for sync | Real-time, generous offline cache, scales without managing servers. |
| Protocol-first services | Enables DI, mocking, previews, and a clean watchOS extraction later. |
| Deterministic rules engine for AI | Runs on-device, free, private, testable. ML models plug in as *enhancers*. |

---

## 2. Folder Structure

```
Kinovo-iOS/
├─ project.yml                 # XcodeGen project definition (source of truth for the .xcodeproj)
├─ Kinovo/
│  ├─ App/                     # @main entry, AppDelegate, RootView, environment wiring
│  ├─ Resources/               # Assets.xcassets, Info.plist, Localizable.strings
│  ├─ Core/
│  │  ├─ DesignSystem/         # Colors, Typography, Spacing, Haptics + Components/
│  │  ├─ Navigation/           # AppRouter, Route enums, deep-link parsing
│  │  ├─ DependencyInjection/  # AppContainer, ServiceContainer, environment keys
│  │  ├─ Extensions/           # Small, focused Foundation/SwiftUI extensions
│  │  └─ Utilities/            # Formatters, Logger, DateProvider
│  ├─ Domain/
│  │  ├─ Entities/             # User, DailyPlan, Workout, Exercise, Progress …
│  │  ├─ Enums/                # FitnessLevel, Equipment, Barrier, WorkoutLocation …
│  │  ├─ UseCases/             # GenerateDailyPlan, RecordWorkout, ComputeReadiness …
│  │  └─ Adaptation/           # AdaptationEngine + rules + ContextSnapshot
│  ├─ Data/
│  │  ├─ Persistence/          # SwiftData ModelContainer + @Model persistence types
│  │  ├─ Remote/               # FirestoreService, DTOs, mappers
│  │  └─ Repositories/         # UserRepository, PlanRepository, ProgressRepository …
│  ├─ Services/                # Auth, Health, Location, Weather, Notifications, LiveActivity, ML
│  └─ Features/                # One folder per feature: Views/ + ViewModels/
│     ├─ Onboarding/  Home/  TodayPlan/  Progress/  Community/  Profile/  Workout/
├─ KinovoShared/               # SPM package: pure logic shared with future watchOS app
├─ KinovoWidgets/              # WidgetKit + ActivityKit (Live Activity / Dynamic Island)
├─ KinovoTests/                # XCTest unit tests
├─ KinovoUITests/              # XCUITest flows
├─ backend/                    # Firebase: functions, rules, indexes, firebase.json
├─ docs/                       # ARCHITECTURE.md, BACKEND_SETUP.md, schema docs
├─ fastlane/                   # Optional release automation
└─ .github/workflows/          # CI: build + test
```

Every feature folder is self-contained: its views, view models, and feature-local components
live together. Shared UI lives in `Core/DesignSystem`; shared logic lives in `Domain`.

---

## 3. Backend Architecture (Firebase)

```
        ┌────────────┐        ┌──────────────────┐
 iOS ──▶│  Firebase   │──────▶│   Firestore       │  (documents, offline cache, listeners)
 app    │  Auth       │        └──────────────────┘
        └────────────┘        ┌──────────────────┐
        ┌────────────┐        │  Cloud Storage    │  (progress photos, location photos)
 iOS ──▶│  App Check  │        └──────────────────┘
        └────────────┘        ┌──────────────────┐
        ┌────────────┐        │  Cloud Functions  │  (triggers + callables + scheduled)
 APNs ◀─│  FCM        │◀───────│  (Node/TS)        │
        └────────────┘        └──────────────────┘
                              ┌──────────────────┐
                              │  Analytics        │
                              └──────────────────┘
```

**Cloud Functions (see `backend/functions/src`)**

- `onUserCreate` — seeds default preferences, streak, and achievements sub-documents.
- `onWorkoutCompleted` — Firestore trigger; updates streaks, aggregates weekly stats,
  evaluates achievement unlocks, writes a denormalized `progress` summary.
- `generateDailyPlan` — callable; server-side fallback for the on-device engine and the
  extension point where a hosted LLM can be attached later.
- `nightlyPlanRollover` — scheduled (cron); rolls `dailyPlans` to the next day and expires
  stale readiness snapshots.
- `sendReminder` — scheduled; composes and dispatches FCM reminders honoring quiet hours.
- `onLocationReview` — recomputes a `communityLocations` aggregate rating on new reviews.

**Storage layout**

```
users/{uid}/progressPhotos/{photoId}.jpg
communityLocations/{locationId}/photos/{photoId}.jpg
```

---

## 4. Firestore Schema

Collections and their key fields. `→` denotes a reference/relationship. Full field-level
schema and security rules live in `backend/firestore` and `docs/BACKEND_SETUP.md`.

```
users/{uid}
  profile: { displayName, age, heightCm, weightKg, biologicalSex }
  fitnessLevel, primaryGoals[], createdAt, updatedAt
  → preferences (subcollection or embedded)
  → equipment[]  → mobilityLimitations[]  → injuries[]  → medicalNotes

users/{uid}/preferences/{singleton "current"}
  preferredDurationMin, preferredTimes[], workoutLocation, budgetTier,
  favoriteActivities[], dislikedExercises[], sleepSchedule, weeklyAvailability,
  stressLevel, motivationStyle, coachingStyle, seatedMode, wheelchairMode

dailyPlans/{uid}/days/{yyyy-MM-dd}
  readinessScore, recommendation, blocksRemoved[], contextSnapshot,
  workoutId →, status(planned|active|completed|skipped|rest), generatedAt

workouts/{workoutId}
  ownerUid, title, focus, difficulty, estimatedMinutes, estimatedCalories,
  equipmentNeeded[], exercises[ { exerciseId →, sets, reps, seconds, restSeconds, alt[] } ],
  source(engine|manual|template), createdAt

exerciseLibrary/{exerciseId}   (global, read-only to clients)
  name, category, primaryMuscles[], equipment[], difficulty,
  seatedFriendly, wheelchairFriendly, lowImpact, videoURL, captionsURL,
  instructions[], substitutions[]

progress/{uid}/entries/{entryId}
  date, workoutId →, durationSec, activeCalories, avgHeartRate, perceivedEffort, notes
progress/{uid}/summary/{singleton "aggregate"}
  weeklyConsistency, monthlyMinutes, adaptiveFitnessScore, lastComputedAt

communityLocations/{locationId}
  name, type, geo(GeoPoint), geohash, accessibility{...}, lighting, water, shade,
  crowdEstimate, safetyNotes, ratingAvg, ratingCount, createdBy, verified
communityLocations/{locationId}/reviews/{reviewId}
  uid, rating, text, createdAt

streaks/{uid}
  current, longest, lastActiveDate, freezeTokens

notifications/{uid}/items/{notificationId}
  type, title, body, scheduledFor, delivered, deepLink

achievements/{uid}/items/{achievementId}
  key, title, unlockedAt, progressValue, target

friendConnections/{uid}/items/{friendUid}
  status(pending|accepted), since
  (mirror doc written under the counterpart uid by a Cloud Function)

aiRecommendations/{uid}/items/{recId}
  createdAt, kind(recovery|swap|rest|nutrition|motivation), payload, contextSnapshot, accepted

analytics/{uid}/events/{eventId}   (optional server mirror of key funnel events)
```

### Indexes (see `backend/firestore/firestore.indexes.json`)

- `dailyPlans/{uid}/days` — `status ASC, generatedAt DESC` (Today + history queries).
- `progress/{uid}/entries` — `date DESC` (history list, charts).
- `communityLocations` — composite on `type ASC, geohash ASC` (map + filter queries).
- `communityLocations/{id}/reviews` — `createdAt DESC`.
- `notifications/{uid}/items` — `delivered ASC, scheduledFor ASC`.

### Relationships & denormalization

Firestore has no joins, so Kinovo denormalizes intentionally. A `dailyPlan` day embeds the
`contextSnapshot` and stores a `workoutId` reference; the referenced `workout` embeds its
exercise list with only `exerciseId` pointers into the shared `exerciseLibrary`. Aggregates
(`progress/summary`, `streaks`, `communityLocations.ratingAvg`) are computed by Cloud Functions
so clients never scan large collections.

---

## 5. Authentication Flow

Kinovo uses **Firebase Authentication** with Sign in with Apple as the primary method
(required for App Store when offering third-party sign-in) plus Email/Password and Anonymous
(guest) sign-in.

```
Launch
  └─ AuthService.currentUser
       ├─ nil ──────────────▶ AuthGate → Welcome → Sign in with Apple / Email / Continue as Guest
       │                                   │
       │                                   ▼
       │                            createUser() → onUserCreate() seeds Firestore
       └─ signed-in ─▶ has completed onboarding?
                          ├─ no  ─▶ Onboarding flow ─▶ writes users/{uid} + preferences
                          └─ yes ─▶ Root TabView
```

`AuthService` is a protocol exposing an `AsyncStream<AuthState>`. The `RootView` observes it and
routes between `AuthGate`, `Onboarding`, and the main `TabView`. Guest accounts can be upgraded
to a permanent Apple/email account without losing local data (credential linking). App Check
attests requests to protect the backend from abuse.

---

## 6. Service / Repository Layer Design

Each capability is a **protocol** in `Services/*` with a production implementation and a mock.
Repositories in `Data/Repositories` compose services + persistence + remote into domain-facing
APIs.

```
AuthServing          currentUser, authState, signInWithApple(), signInEmail(), signOut(), link()
HealthServing        requestAuthorization(), latestSleep(), restingHR(), todaySteps(), activeEnergy(), observe()
LocationServing      requestWhenInUse(), currentLocation(), nearby(type:radius:)
WeatherServing       current(for:), isOutdoorFriendly(for:)
NotificationServing  requestAuthorization(), schedule(_:), cancel(_:), registerForRemote()
LiveActivityServing  start(_:), update(_:), end(_:)
MLEnhancing          refineReadiness(_:), rankExerciseSubstitutions(_:)   // optional, may be nil

UserRepository       currentUser(), save(_:), updatePreferences(_:)
PlanRepository       today(), plan(for:), regenerate(with:), setStatus(_:)
WorkoutRepository    workout(id:), exercise(id:), library(filter:)
ProgressRepository   record(_:), history(range:), summary()
CommunityRepository  locations(near:filter:), save(_:), review(_:)
```

All async APIs use Swift Concurrency (`async/await`, `AsyncStream`). Errors surface as a typed
`KinovoError`. Repositories are **offline-first**: reads hit SwiftData immediately and reconcile
with Firestore in the background; writes persist locally then enqueue for sync.

---

## 7. Data Models

Three model families, kept deliberately separate:

1. **Domain entities** (`Domain/Entities`) — pure `struct`s, `Sendable`, `Equatable`. The
   language the app *thinks* in. Example: `Workout`, `Exercise`, `DailyPlan`, `ContextSnapshot`.
2. **Persistence models** (`Data/Persistence/Models`) — SwiftData `@Model` classes. The local
   source of truth. Mapped to/from domain entities by the repositories.
3. **DTOs** (`Data/Remote/DTO`) — `Codable` structs mirroring Firestore documents, with mappers
   to domain entities.

Keeping them separate means a Firestore schema change or a SwiftData migration never leaks into
business logic or the UI.

---

## 8. Navigation Flow

`NavigationStack` + a typed `AppRouter` per tab. Routes are enums conforming to `Hashable`.

```
RootView
 ├─ AuthGate            (unauthenticated)
 ├─ OnboardingFlow      (authenticated, onboarding incomplete)
 └─ MainTabView         (authenticated, onboarded)
     ├─ Home            → NavigationStack(path: homeRouter)
     ├─ TodayPlan       → NavigationStack(path: planRouter) → WorkoutSession (full-screen cover)
     ├─ Progress        → NavigationStack(path: progressRouter)
     ├─ Community       → NavigationStack(path: communityRouter) → LocationDetail
     └─ Profile         → NavigationStack(path: profileRouter) → Settings screens
```

Each tab owns an independent router so deep state is preserved when switching tabs. Deep links
(`kinovo://plan/today`, `kinovo://location/{id}`) and notification taps resolve through
`AppRouter.handle(deepLink:)`. The active workout uses a full-screen cover so the Live Activity
and session UI stay in sync.

---

## 9. State Management Strategy

- **View-local, ephemeral state** → `@State` in the view.
- **Screen state / logic** → an `@Observable` ViewModel injected via initializer, holding a
  `ViewState` enum (`.loading`, `.loaded(data)`, `.empty`, `.error`) so every screen renders its
  four canonical states consistently.
- **Cross-screen app state** → lightweight `@Observable` stores in the environment
  (`SessionStore` for auth/profile, `WorkoutSessionStore` for the active workout).
- **Dependencies** → an `AppContainer` placed in the SwiftUI environment; ViewModels are built by
  a factory that reads from it. No singletons in feature code.

ViewModels stay thin: they orchestrate use cases and map results to `ViewState`. All real logic
lives in `Domain/UseCases` and the `AdaptationEngine`, which is why there are no "massive
ViewModels" here.

---

## 10. Feature Roadmap

**Milestone 0 — Foundation (this delivery)**
Architecture, DI, design system, domain models, service protocols + mocks, deterministic
adaptation engine, navigation, onboarding, Home, Today's Plan, Live Activity scaffold, Firebase
backend, tests, CI, docs.

**Milestone 1 — Data & sync**
Wire Firebase SDK, real HealthKit + WeatherKit + CoreLocation, offline sync reconciliation,
Storage-backed photos.

**Milestone 2 — Community & social**
MapKit clustering, location submission + moderation, friend connections, shared streaks.

**Milestone 3 — Intelligence**
Core ML readiness model, Foundation Models coaching copy (on 18.1+), server LLM plan fallback.

**Milestone 4 — Ecosystem**
watchOS companion (extract `KinovoShared` logic), WorkoutKit scheduled workouts, richer widgets,
iPad layout, Shortcuts/App Intents.

**Milestone 5 — Launch hardening**
Localization, full accessibility audit, snapshot tests, App Store assets, TestFlight, phased rollout.
