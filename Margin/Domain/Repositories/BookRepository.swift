import Foundation

/// Abstracts persistence for `Book` so use cases never touch SwiftData directly.
protocol BookRepository: Sendable {
    func fetchAll() async throws -> [Book]
    func fetch(id: UUID) async throws -> Book?
    func add(_ book: Book) async throws
    func update(_ book: Book) async throws
    func delete(id: UUID) async throws
}
