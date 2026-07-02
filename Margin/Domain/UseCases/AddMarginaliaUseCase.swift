import Foundation

/// Adds or replaces the single reflective note for a book.
struct AddMarginaliaUseCase: Sendable {
    let marginaliaRepository: MarginaliaRepository

    func execute(bookID: UUID, text: String, page: Int?) async throws {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let existing = try await marginaliaRepository.fetch(bookID: bookID)
        let note = Marginalia(
            id: existing?.id ?? UUID(),
            bookID: bookID,
            text: trimmed,
            page: page,
            dateCreated: existing?.dateCreated ?? Date()
        )
        try await marginaliaRepository.upsert(note)
    }
}
