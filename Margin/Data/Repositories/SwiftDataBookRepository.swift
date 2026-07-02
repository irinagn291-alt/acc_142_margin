import Foundation
import SwiftData

/// `BookRepository` backed by SwiftData. Confined to the main actor because
/// `ModelContext` is not safe to share across threads.
@MainActor
final class SwiftDataBookRepository: BookRepository {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchAll() async throws -> [Book] {
        let descriptor = FetchDescriptor<BookModel>(sortBy: [SortDescriptor(\.dateAdded, order: .reverse)])
        return try modelContext.fetch(descriptor).map(\.asEntity)
    }

    func fetch(id: UUID) async throws -> Book? {
        try fetchModel(id: id)?.asEntity
    }

    func add(_ book: Book) async throws {
        modelContext.insert(book.asModel)
        try modelContext.save()
    }

    func update(_ book: Book) async throws {
        guard let model = try fetchModel(id: book.id) else { return }
        model.update(from: book)
        try modelContext.save()
    }

    func delete(id: UUID) async throws {
        guard let model = try fetchModel(id: id) else { return }
        modelContext.delete(model)
        try modelContext.save()
    }

    private func fetchModel(id: UUID) throws -> BookModel? {
        var descriptor = FetchDescriptor<BookModel>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first
    }
}
