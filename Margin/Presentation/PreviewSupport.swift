import Foundation

#if DEBUG
/// In-memory repository used only by SwiftUI `#Preview`s, never shipped logic.
/// `@unchecked Sendable` is acceptable here: previews run single-threaded and
/// this type never ships in a release build.
final class PreviewBookRepository: BookRepository, @unchecked Sendable {
    private var books: [UUID: Book]

    init(books: [Book] = []) {
        self.books = Dictionary(uniqueKeysWithValues: books.map { ($0.id, $0) })
    }

    func fetchAll() async throws -> [Book] { Array(books.values) }
    func fetch(id: UUID) async throws -> Book? { books[id] }
    func add(_ book: Book) async throws { books[book.id] = book }
    func update(_ book: Book) async throws { books[book.id] = book }
    func delete(id: UUID) async throws { books[id] = nil }
}

final class PreviewMarginaliaRepository: MarginaliaRepository, @unchecked Sendable {
    private var notes: [UUID: Marginalia]

    init(notes: [Marginalia] = []) {
        self.notes = Dictionary(uniqueKeysWithValues: notes.map { ($0.bookID, $0) })
    }

    func fetchAll() async throws -> [Marginalia] { Array(notes.values) }
    func fetch(bookID: UUID) async throws -> Marginalia? { notes[bookID] }
    func upsert(_ marginalia: Marginalia) async throws { notes[marginalia.bookID] = marginalia }
    func delete(bookID: UUID) async throws { notes[bookID] = nil }
}
#endif
