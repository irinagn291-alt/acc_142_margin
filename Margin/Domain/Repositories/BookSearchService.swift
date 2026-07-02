import Foundation

/// Abstraction over an external book catalog (implemented by Open Library in Data).
protocol BookSearchService: Sendable {
    func search(query: String) async throws -> [BookSearchResult]
}
