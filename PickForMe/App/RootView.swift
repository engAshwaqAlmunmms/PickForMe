import SwiftUI

/// Main navigation: Home · History · Manage.
struct RootView: View {
    @Environment(AppCoordinator.self) private var coordinator

    var body: some View {
        @Bindable var coordinator = coordinator
        TabView(selection: $coordinator.selectedTab) {
            NavigationStack(path: $coordinator.homePath) {
                HomeView()
                    .navigationDestination(for: AppCoordinator.Route.self) { route in
                        RouteDestination(route: route, context: .home)
                    }
            }
            .tabItem { Label("Home", systemImage: "house.fill") }
            .tag(AppCoordinator.Tab.home)

            HistoryView()
                .tabItem { Label("History", systemImage: "clock.fill") }
                .tag(AppCoordinator.Tab.history)

            ManageActivitiesView()
                .tabItem { Label("Manage", systemImage: "slider.horizontal.3") }
                .tag(AppCoordinator.Tab.manage)
        }
    }
}

/// Where each navigation route leads.
struct RouteDestination: View {
    enum Context {
        case home
        case history
    }

    let route: AppCoordinator.Route
    let context: Context

    var body: some View {
        switch route {
        case .wheel(let mode):
            WheelView(mode: mode)
        case .result(let item, let historyID):
            ResultView(item: item, historyID: historyID)
        case .details(let item, let historyID):
            ActivityDetailsView(item: item, historyID: historyID, context: context)
        }
    }
}
