import Foundation
import SwiftData

@MainActor
final class SwiftDataMarginaliaRepository: MarginaliaRepository {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchAll() async throws -> [Marginalia] {
        let descriptor = FetchDescriptor<MarginaliaModel>(sortBy: [SortDescriptor(\.dateCreated, order: .reverse)])
        return try modelContext.fetch(descriptor).map(\.asEntity)
    }

    func fetch(bookID: UUID) async throws -> Marginalia? {
        try fetchModel(bookID: bookID)?.asEntity
    }

    func upsert(_ marginalia: Marginalia) async throws {
        if let model = try fetchModel(bookID: marginalia.bookID) {
            model.update(from: marginalia)
        } else {
            modelContext.insert(marginalia.asModel)
        }
        try modelContext.save()
    }

    func delete(bookID: UUID) async throws {
        guard let model = try fetchModel(bookID: bookID) else { return }
        modelContext.delete(model)
        try modelContext.save()
    }

    private func fetchModel(bookID: UUID) throws -> MarginaliaModel? {
        var descriptor = FetchDescriptor<MarginaliaModel>(predicate: #Predicate { $0.bookID == bookID })
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first
    }
}
