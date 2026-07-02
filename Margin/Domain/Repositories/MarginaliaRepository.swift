import Foundation

/// Abstracts persistence for `Marginalia` notes.
protocol MarginaliaRepository: Sendable {
    func fetchAll() async throws -> [Marginalia]
    func fetch(bookID: UUID) async throws -> Marginalia?
    func upsert(_ marginalia: Marginalia) async throws
    func delete(bookID: UUID) async throws
}
