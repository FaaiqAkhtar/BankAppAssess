import Foundation
import Combine
/// Shared view-state for any screen that loads data once.
enum LoadState<Value: Equatable>: Equatable {
    case idle
    case loading
    case loaded(Value)
    case failed(String)
}
