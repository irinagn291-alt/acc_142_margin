import Foundation

/// Moves a book to "finished" — the spine softly fades into the read shelf.
struct MarkFinishedUseCase: Sendable {
    let bookRepository: BookRepository

    func execute(bookID: UUID, rereadVerdict: RereadVerdict = .undecided) async throws {
        guard var book = try await bookRepository.fetch(id: bookID) else { return }
        book.status = .finished
        book.currentPage = book.totalPages
        book.dateFinished = Date()
        book.rereadVerdict = rereadVerdict
        try await bookRepository.update(book)
    }
}
