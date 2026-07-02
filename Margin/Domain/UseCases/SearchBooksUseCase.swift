import Foundation

/// Searches an external catalog so a reader can add a book without typing
/// out the details by hand.
struct SearchBooksUseCase: Sendable {
    private let searchService: BookSearchService

    init(searchService: BookSearchService) {
        self.searchService = searchService
    }

    func execute(query: String) async throws -> [BookSearchResult] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2 else { return [] }
        return try await searchService.search(query: trimmed)
    }
}
