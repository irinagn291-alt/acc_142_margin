import Foundation

/// Whether the reader would pick this book up again — Margin deliberately
/// avoids star ratings, per the spec's "no ratings race" principle.
enum RereadVerdict: String, Codable, Sendable, CaseIterable {
    case undecided
    case wouldReread
    case no
}

enum ReadingStatus: String, Codable, Sendable, CaseIterable {
    case inProgress
    case finished
}

/// A single book on the reader's shelf.
struct Book: Identifiable, Sendable, Hashable {
    let id: UUID
    var title: String
    var author: String
    var currentPage: Int
    var totalPages: Int
    var status: ReadingStatus
    var rereadVerdict: RereadVerdict
    var dateAdded: Date
    var dateFinished: Date?

    init(
        id: UUID = UUID(),
        title: String,
        author: String,
        currentPage: Int = 0,
        totalPages: Int,
        status: ReadingStatus = .inProgress,
        rereadVerdict: RereadVerdict = .undecided,
        dateAdded: Date = Date(),
        dateFinished: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.author = author
        self.currentPage = currentPage
        self.totalPages = totalPages
        self.status = status
        self.rereadVerdict = rereadVerdict
        self.dateAdded = dateAdded
        self.dateFinished = dateFinished
    }

    /// Page-only progress fraction, clamped to [0, 1]. No cover art involved.
    var progressFraction: Double {
        guard totalPages > 0 else { return 0 }
        return min(1, max(0, Double(currentPage) / Double(totalPages)))
    }
}
