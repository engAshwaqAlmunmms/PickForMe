import SwiftUI

/// Main navigation: Home · History · Manage.
struct RootView: View {
    @Environment(AppCoordinator.self) private var coordinator

    var body: some View {
        @Bindable var coordinator = coordinator
        NavigationStack(path: $coordinator.homePath) {
            HomeView()
                .navigationDestination(for: AppCoordinator.Route.self) { route in
                    RouteDestination(route: route, context: .home)
                }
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
            Text("\(mode.emoji) The \(mode.title) wheel arrives in feature/wheel-engine")
                .font(AppTypography.headline)
                .padding()
        case .result(let item, _), .details(let item, _):
            Text(item.displayTitle)
                .font(AppTypography.title)
        }
    }
}
