import SwiftUI

/// Top-level tab chrome once onboarding is complete: Shelf, Quotes, Dashboard, Settings.
struct MainTabView: View {
    let dependencies: AppDependencies

    var body: some View {
        TabView {
            ShelfView(dependencies: dependencies)
                .tabItem { Label("Shelf", systemImage: "books.vertical") }

            QuotesView(dependencies: dependencies)
                .tabItem { Label("Quotes", systemImage: "quote.opening") }

            DashboardView(dependencies: dependencies)
                .tabItem { Label("Dashboard", systemImage: "chart.bar") }

            SettingsView(dependencies: dependencies)
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
        .tint(AppColor.accent)
    }
}
