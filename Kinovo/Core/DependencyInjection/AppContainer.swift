import Foundation
import SwiftData

/// The composition root. Constructs and holds every service and repository, and hands
/// ViewModels their dependencies. Placed in the SwiftUI environment so no feature code ever
/// reaches for a singleton. Swap `.live` for `.preview` to run entirely on mocks.
@MainActor
final class AppContainer {
    // Services
    let auth: AuthServing
    let health: HealthServing
    let location: LocationServing
    let weather: WeatherServing
    let notifications: NotificationServing
    let liveActivity: LiveActivityServing

    // Repositories
    let users: UserRepository
    let plans: PlanRepository
    let progress: ProgressRepository
    let community: CommunityRepository

    // Domain
    let engine: AdaptationEngine
    let dateProvider: DateProviding

    let modelContainer: ModelContainer

    init(auth: AuthServing, health: HealthServing, location: LocationServing,
         weather: WeatherServing, notifications: NotificationServing, liveActivity: LiveActivityServing,
         users: UserRepository, plans: PlanRepository, progress: ProgressRepository,
         community: CommunityRepository, engine: AdaptationEngine, dateProvider: DateProviding,
         modelContainer: ModelContainer) {
        self.auth = auth; self.health = health; self.location = location; self.weather = weather
        self.notifications = notifications; self.liveActivity = liveActivity
        self.users = users; self.plans = plans; self.progress = progress; self.community = community
        self.engine = engine; self.dateProvider = dateProvider; self.modelContainer = modelContainer
    }

    /// Production wiring. Auth defaults to the mock until Firebase is configured (see
    /// `FirebaseAuthService`); every device capability uses its real framework implementation
    /// with a graceful mock fallback where the framework is unavailable.
    static func live() -> AppContainer {
        let container = PersistenceController.makeContainer()

        // Health defaults to the mock so the app runs immediately without the HealthKit
        // capability. After enabling HealthKit in Signing & Capabilities, switch this to
        // `HealthKitService()` to read real sleep, heart-rate, and activity data.
        let health: HealthServing = MockHealthService()

        let location: LocationServing
        #if canImport(CoreLocation)
        location = LocationService()
        #else
        location = MockLocationService()
        #endif

        let weather: WeatherServing
        #if canImport(WeatherKit)
        weather = WeatherKitService()
        #else
        weather = MockWeatherService()
        #endif

        let notifications: NotificationServing
        #if canImport(UserNotifications)
        notifications = NotificationService()
        #else
        notifications = MockNotificationService()
        #endif

        let liveActivity: LiveActivityServing
        #if canImport(ActivityKit)
        liveActivity = LiveActivityService()
        #else
        liveActivity = MockLiveActivityService()
        #endif

        // Auth: use Firebase when configured, otherwise a local mock so the app is runnable.
        let auth: AuthServing = FirebaseComposition.makeAuth() ?? MockAuthService()

        let engine = AdaptationEngine(enhancer: EnhancerComposition.make())

        return AppContainer(
            auth: auth, health: health, location: location, weather: weather,
            notifications: notifications, liveActivity: liveActivity,
            users: LocalUserRepository(container: container),
            plans: LocalPlanRepository(container: container),
            progress: LocalProgressRepository(container: container),
            community: LocalCommunityRepository(container: container),
            engine: engine, dateProvider: SystemDateProvider(), modelContainer: container)
    }

    /// Fully mocked container for previews and unit tests.
    static func preview(authState: AuthState = .signedIn(AuthUser(uid: "preview-uid", displayName: "Sam"))) -> AppContainer {
        let container = PersistenceController.makeContainer(inMemory: true)
        return AppContainer(
            auth: MockAuthService(initial: authState),
            health: MockHealthService(), location: MockLocationService(),
            weather: MockWeatherService(.clear), notifications: MockNotificationService(),
            liveActivity: MockLiveActivityService(),
            users: LocalUserRepository(container: container),
            plans: LocalPlanRepository(container: container),
            progress: LocalProgressRepository(container: container),
            community: LocalCommunityRepository(container: container),
            engine: AdaptationEngine(), dateProvider: SystemDateProvider(),
            modelContainer: container)
    }
}

/// Isolated Firebase wiring so the app compiles and runs before the SDK/plist are added.
enum FirebaseComposition {
    @MainActor static func makeAuth() -> AuthServing? {
        #if canImport(FirebaseAuth)
        return FirebaseAuthService()
        #else
        return nil
        #endif
    }
}

/// Chooses an optional adaptation enhancer. Off by default (deterministic engine); enable a
/// Core ML or Foundation Models enhancer here when a model/entitlement is available.
enum EnhancerComposition {
    static func make() -> AdaptationEnhancer? { nil }
}
