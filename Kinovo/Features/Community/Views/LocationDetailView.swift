import SwiftUI
import MapKit

/// Rich location detail leading with accessibility: wheelchair access, lighting, water, shade,
/// restrooms, crowd, and safety — the information that actually determines whether a space works
/// for someone, alongside ratings and reviews.
struct LocationDetailView: View {
    let locationId: String
    let model: CommunityViewModel?
    @State private var reviews: [LocationReview] = []
    @Environment(\.container) private var container

    private var location: CommunityLocation? { model?.location(id: locationId) }

    var body: some View {
        ScrollView {
            if let location {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    Map(initialPosition: .region(MKCoordinateRegion(
                        center: .init(latitude: location.latitude, longitude: location.longitude),
                        span: .init(latitudeDelta: 0.01, longitudeDelta: 0.01)))) {
                        Marker(location.name, systemImage: location.type.symbol,
                               coordinate: .init(latitude: location.latitude, longitude: location.longitude))
                            .tint(KinovoColor.brand)
                    }
                    .frame(height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
                    .allowsHitTesting(false)

                    HStack {
                        Text(location.name).kinovoFont(KinovoFont.largeTitle())
                        Spacer()
                        Button { Task { await model?.toggleFavorite(location) } } label: {
                            Image(systemName: (model?.isFavorite(location) ?? false) ? "heart.fill" : "heart")
                                .foregroundStyle(KinovoColor.error).imageScale(.large)
                        }
                        .accessibilityLabel((model?.isFavorite(location) ?? false) ? "Remove from favorites" : "Add to favorites")
                    }

                    accessibilityGrid(location)

                    if !location.safetyNotes.isEmpty {
                        Label(location.safetyNotes, systemImage: "shield.checkerboard")
                            .kinovoFont(KinovoFont.subheadline())
                    }
                    Label(location.crowdEstimate, systemImage: "person.2")
                        .kinovoFont(KinovoFont.subheadline()).foregroundStyle(KinovoColor.textSecondary)

                    SectionHeader(title: "Reviews")
                    ForEach(reviews) { review in
                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Text(review.authorName).kinovoFont(KinovoFont.headline())
                                Spacer()
                                Label("\(review.rating)", systemImage: "star.fill").kinovoFont(KinovoFont.caption())
                                    .foregroundStyle(KinovoColor.caution)
                            }
                            Text(review.text).kinovoFont(KinovoFont.subheadline())
                                .foregroundStyle(KinovoColor.textSecondary)
                        }
                        .kinovoCard()
                    }
                }
                .screenPadding().padding(.vertical, Spacing.md)
            } else {
                ContentUnavailableView("Location unavailable", systemImage: "mappin.slash")
            }
        }
        .readableWidth()
        .background(KinovoColor.background)
        .navigationTitle("Place").navigationBarTitleDisplayMode(.inline)
        .task { reviews = (try? await container.community.reviews(locationId: locationId)) ?? [] }
    }

    private func accessibilityGrid(_ location: CommunityLocation) -> some View {
        let a = location.accessibility
        let items: [(String, String, Bool)] = [
            ("figure.roll", "Wheelchair accessible", a.wheelchairAccessible),
            ("lightbulb.fill", "Lit at night", a.hasLighting),
            ("drop.fill", "Water available", a.hasWater),
            ("leaf.fill", "Shade", a.hasShade),
            ("toilet.fill", "Restrooms", a.hasRestrooms)
        ]
        return LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: Spacing.xs) {
            ForEach(items, id: \.1) { item in
                Label(item.1, systemImage: item.0)
                    .kinovoFont(KinovoFont.subheadline())
                    .foregroundStyle(item.2 ? KinovoColor.textPrimary : KinovoColor.textTertiary)
                    .accessibilityLabel("\(item.1): \(item.2 ? "yes" : "not reported")")
            }
        }
        .kinovoCard()
    }
}
