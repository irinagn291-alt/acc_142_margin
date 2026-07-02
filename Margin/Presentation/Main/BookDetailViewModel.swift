import Foundation
import Observation

@MainActor
@Observable
final class BookDetailViewModel {
    private(set) var book: Book?
    private(set) var marginalia: Marginalia?
    var pageInput = ""
    var noteInput = ""
    var notePageInput = ""
    var isLoading = false
    var errorMessage: String?

    private let bookID: UUID
    private let bookRepository: BookRepository
    private let marginaliaRepository: MarginaliaRepository
    private let markProgressUseCase: MarkProgressUseCase
    private let markFinishedUseCase: MarkFinishedUseCase
    private let setRereadVerdictUseCase: SetRereadVerdictUseCase
    private let addMarginaliaUseCase: AddMarginaliaUseCase

    init(
        bookID: UUID,
        bookRepository: BookRepository,
        marginaliaRepository: MarginaliaRepository,
        markProgressUseCase: MarkProgressUseCase,
        markFinishedUseCase: MarkFinishedUseCase,
        setRereadVerdictUseCase: SetRereadVerdictUseCase,
        addMarginaliaUseCase: AddMarginaliaUseCase
    ) {
        self.bookID = bookID
        self.bookRepository = bookRepository
        self.marginaliaRepository = marginaliaRepository
        self.markProgressUseCase = markProgressUseCase
        self.markFinishedUseCase = markFinishedUseCase
        self.setRereadVerdictUseCase = setRereadVerdictUseCase
        self.addMarginaliaUseCase = addMarginaliaUseCase
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            book = try await bookRepository.fetch(id: bookID)
            marginalia = try await marginaliaRepository.fetch(bookID: bookID)
            pageInput = book.map { String($0.currentPage) } ?? ""
            noteInput = marginalia?.text ?? ""
            notePageInput = marginalia?.page.map(String.init) ?? ""
        } catch {
            errorMessage = "Couldn't load the book."
        }
    }

    func saveProgress() async {
        guard let page = Int(pageInput) else { return }
        do {
            try await markProgressUseCase.execute(bookID: bookID, currentPage: page)
            HapticsService.lightTap()
            await load()
        } catch {
            errorMessage = "Couldn't save progress."
        }
    }

    func markFinished() async {
        do {
            try await markFinishedUseCase.execute(bookID: bookID)
            HapticsService.fadeToFinished()
            await load()
        } catch {
            errorMessage = "Couldn't mark the book as finished."
        }
    }

    func setRereadVerdict(_ verdict: RereadVerdict) async {
        do {
            try await setRereadVerdictUseCase.execute(bookID: bookID, verdict: verdict)
            HapticsService.selectionChanged()
            await load()
        } catch {
            errorMessage = "Couldn't save your decision."
        }
    }

    func saveMarginalia() async {
        let page = Int(notePageInput)
        do {
            try await addMarginaliaUseCase.execute(bookID: bookID, text: noteInput, page: page)
            HapticsService.lightTap()
            await load()
        } catch {
            errorMessage = "Couldn't save the thought."
        }
    }
}
