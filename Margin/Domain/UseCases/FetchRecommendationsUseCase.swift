import Foundation

/// Builds a "what to read next" selection for the dashboard.
/// Seeds the catalog with authors the reader already trusts (reread verdicts
/// first, then the rest of the shelf) and filters out books already owned.
struct FetchRecommendationsUseCase: Sendable {
    private let bookRepository: BookRepository
    private let recommendationService: BookRecommendationService

    init(bookRepository: BookRepository, recommendationService: BookRecommendationService) {
        self.bookRepository = bookRepository
        self.recommendationService = recommendationService
    }

    func execute() async throws -> [BookSearchResult] {
        let shelf = try await bookRepository.fetchAll()
        let seedAuthors = seedAuthors(from: shelf)
        let results = try await recommendationService.recommendations(relatedTo: seedAuthors)

        let ownedTitles = Set(shelf.map { normalize($0.title) })
        return results.filter { !ownedTitles.contains(normalize($0.title)) }
    }

    private func seedAuthors(from shelf: [Book]) -> [String] {
        let rereadAuthors = shelf
            .filter { $0.rereadVerdict == .wouldReread }
            .map(\.author)
        let otherAuthors = shelf
            .sorted { $0.dateAdded > $1.dateAdded }
            .map(\.author)

        var seen = Set<String>()
        var seeds: [String] = []
        for author in rereadAuthors + otherAuthors {
            let trimmed = author.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty, seen.insert(normalize(trimmed)).inserted else { continue }
            seeds.append(trimmed)
            if seeds.count == 2 { break }
        }
        return seeds
    }

    private func normalize(_ value: String) -> String {
        value.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
