import SwiftUI

/// Profile hub: health summary, and grouped settings sections that route to focused screens.
struct ProfileView: View {
    @Environment(\.container) private var container
    @Environment(SessionStore.self) private var session
    @Environment(AppRouter.self) private var router
    @State private var model: ProfileViewModel?

    var body: some View {
        List {
            Section {
                if let profile = session.profile { ProfileHeader(profile: profile) }
            }
            Section("Your plan inputs") {
                row("target", "Goals", .editGoals)
                row("dumbbell", "Equipment", .editEquipment)
                row("slider.horizontal.3", "Preferences", .editPreferences)
                row("sparkles", "AI personalization", .aiPersonalization)
            }
            Section("Device & privacy") {
                row("heart.text.square", "Connected devices", .connectedDevices)
                row("bell", "Notifications", .notifications)
                row("hand.raised", "Privacy", .privacy)
            }
            Section {
                Button("Sign out", role: .destructive) { session.signOut() }
            }
            Section {
                Text("Kinovo · Fitness that fits your life.")
                    .kinovoFont(KinovoFont.caption()).foregroundStyle(KinovoColor.textTertiary)
                    .frame(maxWidth: .infinity, alignment: .center)
            }.listRowBackground(Color.clear)
        }
        .navigationTitle("Profile")
        .navigationDestination(for: ProfileRoute.self) { route in
            ProfileDetailView(route: route, model: model)
        }
        .task { if model == nil { model = ProfileViewModel(container: container) } }
    }

    private func row(_ icon: String, _ title: String, _ route: ProfileRoute) -> some View {
        Button { router.profilePath.append(route) } label: {
            Label(title, systemImage: icon).foregroundStyle(KinovoColor.textPrimary)
        }
    }
}

struct ProfileHeader: View {
    let profile: UserProfile
    var body: some View {
        HStack(spacing: Spacing.md) {
            Circle().fill(KinovoColor.brandSoft).frame(width: 56, height: 56)
                .overlay(Text(String(profile.displayName.prefix(1))).kinovoFont(KinovoFont.title()).foregroundStyle(KinovoColor.brand))
            VStack(alignment: .leading, spacing: 2) {
                Text(profile.displayName).kinovoFont(KinovoFont.title())
                Text("\(profile.fitnessLevel.title) · \(profile.goals.count) goals")
                    .kinovoFont(KinovoFont.subheadline()).foregroundStyle(KinovoColor.textSecondary)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

/// Lightweight destination for each profile route. Substantive editors reuse onboarding
/// components; informational screens explain Kinovo's approach.
struct ProfileDetailView: View {
    let route: ProfileRoute
    let model: ProfileViewModel?

    var body: some View {
        switch route {
        case .notifications: NotificationsSettingsView(model: model)
        case .connectedDevices: ConnectedDevicesView(model: model)
        case .aiPersonalization: AIPersonalizationView()
        case .privacy: PrivacyView()
        case .editGoals, .editEquipment, .editPreferences:
            PlaceholderEditor(title: title)
        }
    }
    private var title: String {
        switch route {
        case .editGoals: "Goals"; case .editEquipment: "Equipment"; case .editPreferences: "Preferences"
        default: ""
        }
    }
}

struct NotificationsSettingsView: View {
    let model: ProfileViewModel?
    var body: some View {
        List {
            Section(footer: Text("Kinovo only sends gentle, optional nudges — and honors your quiet hours. You're always in control.")) {
                Button("Enable reminders") { Task { await model?.requestNotifications() } }
                if model?.notificationsEnabled == true {
                    Label("Reminders enabled", systemImage: "checkmark.circle.fill").foregroundStyle(KinovoColor.brand)
                }
            }
        }
        .navigationTitle("Notifications").navigationBarTitleDisplayMode(.inline)
    }
}

struct ConnectedDevicesView: View {
    let model: ProfileViewModel?
    var body: some View {
        List {
            Section(footer: Text("Connecting Health lets Kinovo read sleep, heart rate, and activity to adapt your plan. You can disconnect anytime in Settings.")) {
                Button("Connect Apple Health") { Task { await model?.connectHealth() } }
                if model?.healthConnected == true {
                    Label("Health connected", systemImage: "checkmark.circle.fill").foregroundStyle(KinovoColor.brand)
                }
                Label("Apple Watch (companion coming soon)", systemImage: "applewatch")
                    .foregroundStyle(KinovoColor.textSecondary)
            }
        }
        .navigationTitle("Connected devices").navigationBarTitleDisplayMode(.inline)
    }
}

struct AIPersonalizationView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text("How Kinovo adapts").kinovoFont(KinovoFont.largeTitle())
                Text("Every day, Kinovo reads your context — sleep, heart-rate signals, recent activity, your mood, time, equipment, and location — and reshapes your plan to remove whatever's in the way.")
                    .kinovoFont(KinovoFont.body()).foregroundStyle(KinovoColor.textSecondary)
                Text("The core engine runs entirely on your device and is fully transparent: tap “Why this?” on any plan to see exactly what it adapted around. Nothing about your body is sold or used for advertising.")
                    .kinovoFont(KinovoFont.body()).foregroundStyle(KinovoColor.textSecondary)
            }
            .screenPadding().padding(.vertical, Spacing.md)
        }
        .readableWidth().background(KinovoColor.background)
        .navigationTitle("AI personalization").navigationBarTitleDisplayMode(.inline)
    }
}

struct PrivacyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text("Your data, your terms").kinovoFont(KinovoFont.largeTitle())
                Text("Health data stays on your device and in your private, encrypted cloud record. Kinovo never sells your data and shows no ads. You can export or delete everything at any time.")
                    .kinovoFont(KinovoFont.body()).foregroundStyle(KinovoColor.textSecondary)
            }
            .screenPadding().padding(.vertical, Spacing.md)
        }
        .readableWidth().background(KinovoColor.background)
        .navigationTitle("Privacy").navigationBarTitleDisplayMode(.inline)
    }
}

struct PlaceholderEditor: View {
    let title: String
    var body: some View {
        ContentUnavailableView {
            Label("Editing \(title)", systemImage: "pencil")
        } description: {
            Text("This editor reuses the onboarding controls. Wire it to SessionStore.refreshPreferences() to persist changes.")
        }
        .navigationTitle(title).navigationBarTitleDisplayMode(.inline)
    }
}
