import SwiftUI
import SwiftData

@main
struct PickForMeApp: App {
    private let container: ModelContainer
    @State private var coordinator = AppCoordinator()
    @AppStorage(AppAppearance.storageKey) private var appearance: AppAppearance = .system

    init() {
        let isUITesting = ProcessInfo.processInfo.arguments.contains("-uiTesting")
        container = PersistenceManager.makeContainer(inMemory: isUITesting)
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
