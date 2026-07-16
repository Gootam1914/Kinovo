import Foundation

/// The canonical state of any screen's data. ViewModels expose one of these and views
/// render it via `ViewStateContainer`, guaranteeing consistent loading/empty/error UI.
enum ViewState<Data> {
    case idle
    case loading
    case loaded(Data)
    case empty
    case error(String)
}

extension ViewState: Equatable where Data: Equatable {}
