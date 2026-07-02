import Foundation

/// Records "would reread / no" — Margin's only judgment, deliberately not a rating.
struct SetRereadVerdictUseCase: Sendable {
    let bookRepository: BookRepository

    func execute(bookID: UUID, verdict: RereadVerdict) async throws {
        guard var book = try await bookRepository.fetch(id: bookID) else { return }
        book.rereadVerdict = verdict
        try await bookRepository.update(book)
    }
}
