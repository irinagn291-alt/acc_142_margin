import Foundation

/// Quiet, local search across the reader's own quotes/notes — no server involved.
struct SearchMarginaliaUseCase: Sendable {
    let marginaliaRepository: MarginaliaRepository
    let bookRepository: BookRepository

    struct Result: Identifiable, Sendable {
        let marginalia: Marginalia
        let book: Book
        var id: UUID { marginalia.id }
    }

    func execute(query: String) async throws -> [Result] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        let notes = try await marginaliaRepository.fetchAll()
        let books = try await bookRepository.fetchAll()
        let booksByID = Dictionary(uniqueKeysWithValues: books.map { ($0.id, $0) })
        return notes.compactMap { note -> Result? in
            guard let book = booksByID[note.bookID] else { return nil }
            let haystack = "\(note.text) \(book.title) \(book.author)"
            guard haystack.range(of: trimmed, options: .caseInsensitive) != nil else { return nil }
            return Result(marginalia: note, book: book)
        }
        .sorted { $0.marginalia.dateCreated > $1.marginalia.dateCreated }
    }
}
