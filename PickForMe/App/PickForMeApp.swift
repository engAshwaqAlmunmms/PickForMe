import SwiftUI
import SwiftData

@main
struct PickForMeApp: App {
    private let container: ModelContainer
    @State private var coordinator = AppCoordinator()
    @AppStorage(AppAppearance.storageKey) private var appearance: AppAppearance = .system

    init() {
        let arguments = ProcessInfo.processInfo.arguments
        let inMemory = arguments.contains("-uiTesting") || arguments.contains("-demoScreen")
        container = PersistenceManager.makeContainer(inMemory: inMemory)
        #if DEBUG
        let coordinator = AppCoordinator()
        DemoMode.prepare(container: container, coordinator: coordinator)
        _coordinator = State(initialValue: coordinator)
        #endif
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(coordinator)
                .tint(AppColors.primary)
                .preferredColorScheme(appearance.colorScheme)
        }
        .modelContainer(container)
    }
}
