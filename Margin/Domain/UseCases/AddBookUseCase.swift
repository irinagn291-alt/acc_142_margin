import Foundation

/// Adds a new book to the shelf.
struct AddBookUseCase: Sendable {
    let bookRepository: BookRepository

    func execute(title: String, author: String, totalPages: Int) async throws -> Book {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedAuthor = author.trimmingCharacters(in: .whitespacesAndNewlines)

        let book = Book(
            title: trimmedTitle.isEmpty ? "Untitled" : trimmedTitle,
            author: trimmedAuthor,
            totalPages: max(1, totalPages)
        )
        try await bookRepository.add(book)
        return book
    }
}
