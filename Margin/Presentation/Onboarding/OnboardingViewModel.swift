import Foundation
import Observation

@MainActor
@Observable
final class OnboardingViewModel {
    enum Step: Int, CaseIterable {
        case farewell
        case marginalia
        case firstBook
    }

    var step: Step = .farewell
    var titleInput = ""
    var authorInput = ""
    var pagesInput = ""
    var errorMessage: String?
    var isSaving = false

    private let addBookUseCase: AddBookUseCase
    private let onFinished: () -> Void

    init(addBookUseCase: AddBookUseCase, onFinished: @escaping () -> Void) {
        self.addBookUseCase = addBookUseCase
        self.onFinished = onFinished
    }

    var canAdvanceFromForm: Bool {
        !titleInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func advance() {
        guard let next = Step(rawValue: step.rawValue + 1) else { return }
        HapticsService.selectionChanged()
        step = next
    }

    func addFirstBookAndFinish() async {
        guard canAdvanceFromForm else { return }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            let pages = Int(pagesInput) ?? 0
            _ = try await addBookUseCase.execute(title: titleInput, author: authorInput, totalPages: pages)
            HapticsService.lightTap()
            onFinished()
        } catch {
            errorMessage = "Couldn't add the book. Please try again."
        }
    }

    func skipFirstBook() {
        onFinished()
    }
}
