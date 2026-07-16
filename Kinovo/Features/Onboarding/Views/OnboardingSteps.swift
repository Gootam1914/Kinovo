import SwiftUI

/// The individual onboarding steps. Each is a small, focused view bound to the shared
/// `OnboardingViewModel`. A reusable `StepHeader` keeps the visual rhythm consistent.

struct StepHeader: View {
    let title: String
    let subtitle: String
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(title).kinovoFont(KinovoFont.largeTitle())
            Text(subtitle).kinovoFont(KinovoFont.body()).foregroundStyle(KinovoColor.textSecondary)
        }
        .padding(.bottom, Spacing.md)
    }
}

struct OnboardingWelcomeStep: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Image(systemName: "hand.wave.fill")
                .font(.system(size: 48)).foregroundStyle(KinovoColor.brand)
            Text("Let's fit movement to your life").kinovoFont(KinovoFont.largeTitle())
            Text("A few quick questions so Kinovo can meet you exactly where you are — today, and every day after. There are no wrong answers, and you can change anything later.")
                .kinovoFont(KinovoFont.body()).foregroundStyle(KinovoColor.textSecondary)
            Label("Your answers stay private and power your personalized plan.", systemImage: "lock.fill")
                .kinovoFont(KinovoFont.subheadline())
                .foregroundStyle(KinovoColor.textSecondary)
                .padding(.top, Spacing.sm)
        }
    }
}

struct OnboardingBasicsStep: View {
    @Bindable var model: OnboardingViewModel
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            StepHeader(title: "About you", subtitle: "We use these to estimate effort and energy — never to judge.")
            TextField("What should we call you?", text: $model.name)
                .textContentType(.givenName)
                .padding().background(KinovoColor.surface, in: RoundedRectangle(cornerRadius: Radius.sm))
            SliderRow(title: "Age", value: $model.age, range: 13...100, unit: "years")
            SliderRow(title: "Height", value: $model.heightCm, range: 120...220, unit: "cm")
            SliderRow(title: "Weight", value: $model.weightKg, range: 35...200, unit: "kg")
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("Where are you right now?").kinovoFont(KinovoFont.headline())
                ForEach(FitnessLevel.allCases) { level in
                    SelectRow(title: level.title, isSelected: model.fitnessLevel == level) {
                        model.fitnessLevel = level
                    }
                }
            }
        }
    }
}

struct OnboardingGoalsStep: View {
    @Bindable var model: OnboardingViewModel
    private let columns = [GridItem(.adaptive(minimum: 150), spacing: Spacing.sm)]
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            StepHeader(title: "Your goals", subtitle: "Pick what matters to you. Choose as many as you like.")
            LazyVGrid(columns: columns, spacing: Spacing.sm) {
                ForEach(Goal.allCases) { goal in
                    GoalCard(goal: goal, isSelected: model.goals.contains(goal)) {
                        model.toggle(goal, in: &model.goals)
                    }
                }
            }
        }
    }
}

struct OnboardingEquipmentStep: View {
    @Bindable var model: OnboardingViewModel
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            StepHeader(title: "Equipment", subtitle: "Only what you actually have. No equipment is completely fine — many great workouts need none.")
            ChipGrid(items: Equipment.allCases, isSelected: { model.equipment.contains($0) },
                     title: { $0.title }) { equip in
                if equip == .none { model.equipment = [.none] }
                else { model.equipment.remove(.none); model.toggle(equip, in: &model.equipment) }
                if model.equipment.isEmpty { model.equipment = [.none] }
            }
        }
    }
}

struct OnboardingLocationStep: View {
    @Bindable var model: OnboardingViewModel
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            StepHeader(title: "Where you'll move", subtitle: "We'll design around your space — including quiet, low-impact options for apartments.")
            ForEach(WorkoutLocation.allCases) { loc in
                SelectRow(title: loc.title, isSelected: model.location == loc) { model.location = loc }
            }
            Toggle("Keep everything low-impact", isOn: $model.lowImpactOnly)
                .tint(KinovoColor.brand)
                .padding(.top, Spacing.xs)
        }
    }
}

struct OnboardingAccessibilityStep: View {
    @Bindable var model: OnboardingViewModel
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            StepHeader(title: "Your body", subtitle: "So every exercise we suggest works for you. This shapes filtering, not limits.")
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("Movement mode").kinovoFont(KinovoFont.headline())
                SelectRow(title: "Standard", isSelected: model.mobilityMode == .standard) { model.mobilityMode = .standard }
                SelectRow(title: "Seated exercises", isSelected: model.mobilityMode == .seated) { model.mobilityMode = .seated }
                SelectRow(title: "Wheelchair-friendly", isSelected: model.mobilityMode == .wheelchair) { model.mobilityMode = .wheelchair }
            }
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("Anywhere we should be gentle?").kinovoFont(KinovoFont.headline())
                ChipGrid(items: BodyRegion.allCases, isSelected: { model.injuries.contains($0) },
                         title: { $0.rawValue.capitalized }) { model.toggle($0, in: &model.injuries) }
            }
        }
    }
}

struct OnboardingScheduleStep: View {
    @Bindable var model: OnboardingViewModel
    private let weekdays = [(1,"S"),(2,"M"),(3,"T"),(4,"W"),(5,"T"),(6,"F"),(7,"S")]
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            StepHeader(title: "Your time", subtitle: "Even five minutes counts. We'll never ask for more than your day allows.")
            SliderRow(title: "Typical session", value: $model.durationMin, range: 5...60, unit: "min", step: 5)
            SliderRow(title: "Preferred hour", value: $model.preferredHour, range: 5...22, unit: ":00", step: 1)
            SliderRow(title: "Sleep target", value: $model.sleepTargetHours, range: 5...10, unit: "hrs", step: 0.5)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("Days you can usually move").kinovoFont(KinovoFont.headline())
                HStack(spacing: Spacing.xs) {
                    ForEach(weekdays, id: \.0) { day in
                        Button {
                            model.toggle(day.0, in: &model.availability); Haptics.select()
                        } label: {
                            Text(day.1)
                                .kinovoFont(KinovoFont.headline())
                                .frame(width: 40, height: 40)
                                .foregroundStyle(model.availability.contains(day.0) ? .white : KinovoColor.textPrimary)
                                .background(model.availability.contains(day.0) ? KinovoColor.brand : KinovoColor.surfaceElevated,
                                            in: Circle())
                        }
                        .accessibilityLabel(Text(fullWeekday(day.0)))
                        .accessibilityAddTraits(model.availability.contains(day.0) ? [.isButton, .isSelected] : .isButton)
                    }
                }
            }
        }
    }
    private func fullWeekday(_ i: Int) -> String {
        ["","Sunday","Monday","Tuesday","Wednesday","Thursday","Friday","Saturday"][i]
    }
}

struct OnboardingCoachingStep: View {
    @Bindable var model: OnboardingViewModel
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            StepHeader(title: "Coaching", subtitle: "How would you like Kinovo to talk to you?")
            SliderRow(title: "Typical stress", value: $model.stress, range: 1...5, unit: "/5", step: 1)
            ForEach(CoachingStyle.allCases) { style in
                SelectRow(title: style.title, isSelected: model.coachingStyle == style) { model.coachingStyle = style }
            }
        }
    }
}

struct OnboardingSummaryStep: View {
    let model: OnboardingViewModel
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            StepHeader(title: "You're set, \(model.name.isEmpty ? "friend" : model.name)", subtitle: "Here's what we'll build around. You can change any of it anytime.")
            VStack(spacing: Spacing.sm) {
                SummaryRow(icon: "target", title: "Goals", value: model.goals.isEmpty ? "Move more" : model.goals.map(\.title).joined(separator: ", "))
                SummaryRow(icon: "clock", title: "Session", value: "\(Int(model.durationMin)) min, around \(Int(model.preferredHour)):00")
                SummaryRow(icon: "dumbbell", title: "Equipment", value: model.equipment.contains(.none) ? "Bodyweight" : model.equipment.map(\.title).joined(separator: ", "))
                SummaryRow(icon: "figure.roll", title: "Movement", value: model.mobilityMode == .standard ? "Standard" : (model.mobilityMode == .seated ? "Seated" : "Wheelchair-friendly"))
                SummaryRow(icon: "bubble.left", title: "Coaching", value: model.coachingStyle.title)
            }.kinovoCard()
        }
    }
}
