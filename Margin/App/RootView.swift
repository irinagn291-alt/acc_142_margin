import SwiftUI
import SwiftData

/// Switches between the 3-screen story onboarding and the main tab chrome,
/// and owns the single `AppDependencies` instance built from the live `ModelContext`.
struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("preferredAppearance") private var preferredAppearance: String = AppearanceOption.dark.rawValue
    @State private var dependencies: AppDependencies?

    var body: some View {
        Group {
            if let dependencies {
                if hasCompletedOnboarding {
                    MainTabView(dependencies: dependencies)
                } else {
                    OnboardingView(viewModel: OnboardingViewModel(
                        addBookUseCase: dependencies.addBookUseCase,
                        onFinished: { hasCompletedOnboarding = true }
                    ))
                }
            } else {
                AppColor.background.ignoresSafeArea()
            }
        }
        .preferredColorScheme(AppearanceOption(rawValue: preferredAppearance)?.colorScheme)
        .tint(AppColor.accent)
        .onAppear {
            if dependencies == nil {
                dependencies = AppDependencies(modelContext: modelContext)
            }
        }
    }
}
