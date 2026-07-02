import Foundation

/// One catalog match returned by a book search provider.
struct BookSearchResult: Identifiable, Sendable, Hashable {
    let id: String
    let title: String
    let author: String
    let pageCount: Int?
    let firstPublishYear: Int?
}
