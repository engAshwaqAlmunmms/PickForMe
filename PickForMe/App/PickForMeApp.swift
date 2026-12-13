import SwiftUI
import SwiftData

@main
struct PickForMeApp: App {
    private let container: ModelContainer
    @State private var coordinator = AppCoordinator()

    init() {
        let isUITesting = ProcessInfo.processInfo.arguments.contains("-uiTesting")
        container = PersistenceManager.makeContainer(inMemory: isUITesting)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(coordinator)
                .tint(AppColors.primary)
        }
        .modelContainer(container)
    }
}
