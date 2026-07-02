import UIKit

/// Stateless haptics helper. The only intentional exception to "no singletons" —
/// `UIFeedbackGenerator` calls are inherently fire-and-forget side effects.
enum HapticsService {
    @MainActor
    static func lightTap() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    /// A slow, soft double-pulse used when a book settles into "finished" —
    /// the closest haptics get to a fade.
    @MainActor
    static func fadeToFinished() {
        let generator = UIImpactFeedbackGenerator(style: .soft)
        generator.impactOccurred(intensity: 0.6)
        Task {
            try? await Task.sleep(for: .milliseconds(180))
            await MainActor.run {
                generator.impactOccurred(intensity: 0.3)
            }
        }
    }

    @MainActor
    static func selectionChanged() {
        UISelectionFeedbackGenerator().selectionChanged()
    }
}
