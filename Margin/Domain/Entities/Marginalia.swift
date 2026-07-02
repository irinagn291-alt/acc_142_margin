import Foundation

/// One reflective note left "in the margin" of a book. Margin keeps exactly
/// one marginalia per book by convention (enforced at the use-case layer).
struct Marginalia: Identifiable, Sendable, Hashable {
    let id: UUID
    var bookID: UUID
    var text: String
    var page: Int?
    var dateCreated: Date

    init(
        id: UUID = UUID(),
        bookID: UUID,
        text: String,
        page: Int? = nil,
        dateCreated: Date = Date()
    ) {
        self.id = id
        self.bookID = bookID
        self.text = text
        self.page = page
        self.dateCreated = dateCreated
    }
}
