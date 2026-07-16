import SwiftUI

@Observable
@MainActor
final class CommunityViewModel {
    private(set) var locations: [CommunityLocation] = []
    private(set) var favorites: Set<String> = []
    var selectedTypes: Set<LocationType> = []
    var searchText = ""

    private let container: AppContainer
    private let uid: String
    init(container: AppContainer, uid: String) { self.container = container; self.uid = uid }

    var filtered: [CommunityLocation] {
        locations.filter { loc in
            (searchText.isEmpty || loc.name.localizedCaseInsensitiveContains(searchText))
        }
    }

    func load() async {
        let coord = (try? await container.location.currentCoordinate()) ?? Coordinate(latitude: 37.7749, longitude: -122.4194)
        locations = (try? await container.community.locations(near: coord, types: Array(selectedTypes))) ?? []
        let favs = (try? await container.community.favorites(uid: uid)) ?? []
        favorites = Set(favs.map(\.id))
    }

    func toggleFilter(_ type: LocationType) {
        if selectedTypes.contains(type) { selectedTypes.remove(type) } else { selectedTypes.insert(type) }
        Task { await load() }
    }

    func toggleFavorite(_ location: CommunityLocation) async {
        try? await container.community.toggleFavorite(location, uid: uid)
        if favorites.contains(location.id) { favorites.remove(location.id) } else { favorites.insert(location.id) }
        Haptics.select()
    }

    func isFavorite(_ location: CommunityLocation) -> Bool { favorites.contains(location.id) }
    func location(id: String) -> CommunityLocation? { locations.first { $0.id == id } }
}
