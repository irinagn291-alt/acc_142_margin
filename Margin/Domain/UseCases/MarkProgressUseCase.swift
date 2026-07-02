import Foundation

/// Updates page progress for a book. Page-only — no cover-art bookkeeping.
struct MarkProgressUseCase: Sendable {
    let bookRepository: BookRepository

    func execute(bookID: UUID, currentPage: Int) async throws {
        guard var book = try await bookRepository.fetch(id: bookID) else { return }
        book.currentPage = max(0, min(currentPage, book.totalPages))
        try await bookRepository.update(book)
    }
}
