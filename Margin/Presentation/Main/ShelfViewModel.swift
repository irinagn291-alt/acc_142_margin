import Foundation
import Observation

@MainActor
@Observable
final class ShelfViewModel {
    private(set) var inProgressBooks: [Book] = []
    private(set) var finishedBooks: [Book] = []
    var isLoading = false
    var errorMessage: String?
    var isShowingAddBook = false

    private let bookRepository: BookRepository
    private let addBookUseCase: AddBookUseCase
    private let markFinishedUseCase: MarkFinishedUseCase

    init(bookRepository: BookRepository, addBookUseCase: AddBookUseCase, markFinishedUseCase: MarkFinishedUseCase) {
        self.bookRepository = bookRepository
        self.addBookUseCase = addBookUseCase
        self.markFinishedUseCase = markFinishedUseCase
    }

    var isEmpty: Bool { inProgressBooks.isEmpty && finishedBooks.isEmpty }

    func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            let all = try await bookRepository.fetchAll()
            inProgressBooks = all.filter { $0.status == .inProgress }
                .sorted { $0.dateAdded > $1.dateAdded }
            finishedBooks = all.filter { $0.status == .finished }
                .sorted { ($0.dateFinished ?? $0.dateAdded) > ($1.dateFinished ?? $1.dateAdded) }
        } catch {
            errorMessage = "Couldn't load the shelf."
        }
    }

    func addBook(title: String, author: String, totalPages: Int) async -> Bool {
        do {
            _ = try await addBookUseCase.execute(title: title, author: author, totalPages: totalPages)
            HapticsService.lightTap()
            await load()
            return true
        } catch {
            errorMessage = "Couldn't add the book."
            return false
        }
    }

    func markFinished(_ book: Book) async {
        do {
            try await markFinishedUseCase.execute(bookID: book.id)
            HapticsService.fadeToFinished()
            await load()
        } catch {
            errorMessage = "Couldn't mark the book as finished."
        }
    }
}
