import Foundation

/// Book search backed by the public Open Library search API.
/// Free-text queries only — no ISBN scanning involved.
struct OpenLibraryBookSearchService: BookSearchService {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func search(query: String) async throws -> [BookSearchResult] {
        try await performSearch(query: query, sort: nil, limit: 20)
    }

    private func performSearch(query: String, sort: String?, limit: Int) async throws -> [BookSearchResult] {
        var components = URLComponents(string: "https://openlibrary.org/search.json")
        var queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "fields", value: "key,title,author_name,number_of_pages_median,first_publish_year")
        ]
        if let sort {
            queryItems.append(URLQueryItem(name: "sort", value: sort))
        }
        components?.queryItems = queryItems
        guard let url = components?.url else { throw URLError(.badURL) }

        let (data, response) = try await session.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse, (200..<300).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let decoded = try JSONDecoder().decode(SearchResponseDTO.self, from: data)
        return decoded.docs.map { doc in
            BookSearchResult(
                id: doc.key,
                title: doc.title,
                author: doc.authorName?.first ?? "",
                pageCount: doc.numberOfPagesMedian,
                firstPublishYear: doc.firstPublishYear
            )
        }
    }
}

extension OpenLibraryBookSearchService: BookRecommendationService {
    /// Related books via Open Library: highest-rated works by the reader's
    /// seed authors, or a rotating well-loved subject when the shelf is empty.
    func recommendations(relatedTo authors: [String]) async throws -> [BookSearchResult] {
        let query: String
        if authors.isEmpty {
            query = "subject:\"\(Self.fallbackSubjectOfTheDay)\""
        } else {
            query = authors
                .map { "author:\"\($0)\"" }
                .joined(separator: " OR ")
        }
        return try await performSearch(query: query, sort: "rating", limit: 12)
    }

    /// A stable pick per day so the empty-shelf dashboard doesn't reshuffle on every visit.
    private static var fallbackSubjectOfTheDay: String {
        let subjects = [
            "classic literature", "science fiction", "philosophy",
            "biography", "history", "psychology", "short stories"
        ]
        let day = Calendar.current.ordinality(of: .day, in: .era, for: .now) ?? 0
        return subjects[day % subjects.count]
    }
}

private struct SearchResponseDTO: Decodable {
    let docs: [DocDTO]

    struct DocDTO: Decodable {
        let key: String
        let title: String
        let authorName: [String]?
        let numberOfPagesMedian: Int?
        let firstPublishYear: Int?

        enum CodingKeys: String, CodingKey {
            case key
            case title
            case authorName = "author_name"
            case numberOfPagesMedian = "number_of_pages_median"
            case firstPublishYear = "first_publish_year"
        }
    }
}
