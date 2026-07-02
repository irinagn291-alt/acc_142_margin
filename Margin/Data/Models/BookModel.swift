import Foundation
import SwiftData

@Model
final class BookModel {
    @Attribute(.unique) var id: UUID
    var title: String
    var author: String
    var currentPage: Int
    var totalPages: Int
    var statusRaw: String
    var rereadVerdictRaw: String
    var dateAdded: Date
    var dateFinished: Date?

    init(
        id: UUID,
        title: String,
        author: String,
        currentPage: Int,
        totalPages: Int,
        statusRaw: String,
        rereadVerdictRaw: String,
        dateAdded: Date,
        dateFinished: Date?
    ) {
        self.id = id
        self.title = title
        self.author = author
        self.currentPage = currentPage
        self.totalPages = totalPages
        self.statusRaw = statusRaw
        self.rereadVerdictRaw = rereadVerdictRaw
        self.dateAdded = dateAdded
        self.dateFinished = dateFinished
    }
}

extension BookModel {
    var asEntity: Book {
        Book(
            id: id,
            title: title,
            author: author,
            currentPage: currentPage,
            totalPages: totalPages,
            status: ReadingStatus(rawValue: statusRaw) ?? .inProgress,
            rereadVerdict: RereadVerdict(rawValue: rereadVerdictRaw) ?? .undecided,
            dateAdded: dateAdded,
            dateFinished: dateFinished
        )
    }

    func update(from book: Book) {
        title = book.title
        author = book.author
        currentPage = book.currentPage
        totalPages = book.totalPages
        statusRaw = book.status.rawValue
        rereadVerdictRaw = book.rereadVerdict.rawValue
        dateAdded = book.dateAdded
        dateFinished = book.dateFinished
    }
}

extension Book {
    var asModel: BookModel {
        BookModel(
            id: id,
            title: title,
            author: author,
            currentPage: currentPage,
            totalPages: totalPages,
            statusRaw: status.rawValue,
            rereadVerdictRaw: rereadVerdict.rawValue,
            dateAdded: dateAdded,
            dateFinished: dateFinished
        )
    }
}
