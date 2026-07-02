import Foundation

/// Abstraction over an external catalog's discovery features.
/// Given seed authors from the reader's shelf it returns related books;
/// with no seeds it falls back to a general trending selection.
protocol BookRecommendationService: Sendable {
    func recommendations(relatedTo authors: [String]) async throws -> [BookSearchResult]
}
