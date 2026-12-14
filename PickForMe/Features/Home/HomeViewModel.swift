import SwiftUI

@MainActor
@Observable
final class HomeViewModel {
    var selectedMode: SpinMode = .surprise

    func select(_ mode: SpinMode) {
        selectedMode = mode
    }

    func spin(using coordinator: AppCoordinator) {
        coordinator.openWheel(selectedMode)
    }
}
