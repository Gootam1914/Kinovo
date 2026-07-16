import SwiftUI
import MapKit

/// The Community tab: an interactive map of accessible outdoor spaces plus a filterable,
/// searchable list. Tapping a marker or row opens a rich, accessibility-forward detail view.
struct CommunityView: View {
    @Environment(\.container) private var container
    @Environment(SessionStore.self) private var session
    @Environment(AppRouter.self) private var router
    @State private var model: CommunityViewModel?
    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(center: .init(latitude: 37.7749, longitude: -122.4194),
                           span: .init(latitudeDelta: 0.05, longitudeDelta: 0.05)))

    var body: some View {
        VStack(spacing: 0) {
            if let model {
                Map(position: $cameraPosition) {
                    ForEach(model.filtered) { loc in
                        Annotation(loc.name, coordinate: .init(latitude: loc.latitude, longitude: loc.longitude)) {
                            Button { router.communityPath.append(.locationDetail(locationId: loc.id)) } label: {
                                Image(systemName: loc.type.symbol)
                                    .padding(8)
                                    .background(KinovoColor.brand, in: Circle())
                                    .foregroundStyle(.white)
                            }
                            .accessibilityLabel(loc.name)
                        }
                    }
                }
                .frame(height: 260)
                .overlay(alignment: .bottom) { filterBar(model) }

                List {
                    ForEach(model.filtered) { loc in
                        Button { router.communityPath.append(.locationDetail(locationId: loc.id)) } label: {
                            LocationRow(location: loc, isFavorite: model.isFavorite(loc))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .listStyle(.plain)
                .searchable(text: Binding(get: { model.searchText }, set: { model.searchText = $0 }),
                            prompt: "Search places")
            } else {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(KinovoColor.background)
        .navigationTitle("Community")
        .navigationDestination(for: CommunityRoute.self) { route in
            switch route {
            case .locationDetail(let id): LocationDetailView(locationId: id, model: model)
            case .favorites: EmptyView()
            }
        }
        .task {
            if model == nil { model = CommunityViewModel(container: container, uid: session.profile?.id ?? "guest") }
            await model?.load()
        }
    }

    private func filterBar(_ model: CommunityViewModel) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.xs) {
                ForEach(LocationType.allCases) { type in
                    Chip(title: type.title, systemImage: type.symbol,
                         isSelected: model.selectedTypes.contains(type)) { model.toggleFilter(type) }
                }
            }
            .padding(.horizontal, Spacing.sm)
        }
        .padding(.vertical, Spacing.xs)
        .background(.ultraThinMaterial)
    }
}

struct LocationRow: View {
    let location: CommunityLocation
    let isFavorite: Bool
    var body: some View {
        HStack(spacing: Spacing.sm) {
            Image(systemName: location.type.symbol)
                .frame(width: 40, height: 40)
                .background(KinovoColor.brandSoft, in: RoundedRectangle(cornerRadius: Radius.sm))
                .foregroundStyle(KinovoColor.brand)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(location.name).kinovoFont(KinovoFont.headline())
                    if location.verified { Image(systemName: "checkmark.seal.fill").foregroundStyle(KinovoColor.brand).imageScale(.small) }
                }
                HStack(spacing: Spacing.xs) {
                    Label(String(format: "%.1f", location.ratingAvg), systemImage: "star.fill")
                    if location.accessibility.wheelchairAccessible { Image(systemName: "figure.roll") }
                    if location.accessibility.hasLighting { Image(systemName: "lightbulb") }
                }
                .kinovoFont(KinovoFont.caption()).foregroundStyle(KinovoColor.textSecondary)
            }
            Spacer()
            if isFavorite { Image(systemName: "heart.fill").foregroundStyle(KinovoColor.error) }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}
