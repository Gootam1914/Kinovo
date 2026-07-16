import SwiftUI

/// Reusable input rows shared across onboarding steps.

struct SliderRow: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    var unit: String = ""
    var step: Double = 1

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            HStack {
                Text(title).kinovoFont(KinovoFont.headline())
                Spacer()
                Text(display).kinovoFont(KinovoFont.headline()).foregroundStyle(KinovoColor.brand)
                    .monospacedDigit()
            }
            Slider(value: $value, in: range, step: step) { }
                .tint(KinovoColor.brand)
                .accessibilityValue(display)
        }
        .padding(.vertical, Spacing.xxs)
    }

    private var display: String {
        let v = step < 1 ? String(format: "%.1f", value) : String(Int(value))
        return "\(v)\(unit)"
    }
}

struct SelectRow: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    var body: some View {
        Button { Haptics.select(); action() } label: {
            HStack {
                Text(title).kinovoFont(KinovoFont.body()).foregroundStyle(KinovoColor.textPrimary)
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? KinovoColor.brand : KinovoColor.textTertiary)
                    .imageScale(.large)
            }
            .padding()
            .frame(minHeight: Layout.minTapTarget)
            .background(isSelected ? KinovoColor.brandSoft : KinovoColor.surface,
                        in: RoundedRectangle(cornerRadius: Radius.sm, style: .continuous))
        }
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}

struct GoalCard: View {
    let goal: Goal
    let isSelected: Bool
    let action: () -> Void
    var body: some View {
        Button { Haptics.select(); action() } label: {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Image(systemName: goal.symbol).imageScale(.large)
                    .foregroundStyle(isSelected ? .white : KinovoColor.brand)
                Text(goal.title).kinovoFont(KinovoFont.headline())
                    .foregroundStyle(isSelected ? .white : KinovoColor.textPrimary)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
            .padding()
            .background(isSelected ? KinovoColor.brand : KinovoColor.surface,
                        in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        }
        .accessibilityLabel(goal.title)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}

/// Adaptive wrapping grid of selectable chips.
struct ChipGrid<Item: Identifiable & Hashable>: View {
    let items: [Item]
    let isSelected: (Item) -> Bool
    let title: (Item) -> String
    let onTap: (Item) -> Void
    private let columns = [GridItem(.adaptive(minimum: 110), spacing: Spacing.xs)]

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: Spacing.xs) {
            ForEach(items) { item in
                Chip(title: title(item), isSelected: isSelected(item)) { onTap(item) }
            }
        }
    }
}

struct SummaryRow: View {
    let icon: String
    let title: String
    let value: String
    var body: some View {
        HStack(alignment: .top, spacing: Spacing.sm) {
            Image(systemName: icon).foregroundStyle(KinovoColor.brand).frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).kinovoFont(KinovoFont.caption()).foregroundStyle(KinovoColor.textSecondary)
                Text(value).kinovoFont(KinovoFont.body())
            }
            Spacer()
        }
        .accessibilityElement(children: .combine)
    }
}
