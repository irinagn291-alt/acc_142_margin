import Foundation
import SwiftData

/// Lightweight dependency container, constructed once from the live
/// `ModelContext` and handed down via the SwiftUI environment.
@MainActor
final class AppDependencies {
    let bookRepository: BookRepository
    let marginaliaRepository: MarginaliaRepository

    let addBookUseCase: AddBookUseCase
    let markProgressUseCase: MarkProgressUseCase
    let markFinishedUseCase: MarkFinishedUseCase
    let setRereadVerdictUseCase: SetRereadVerdictUseCase
    let addMarginaliaUseCase: AddMarginaliaUseCase
    let searchMarginaliaUseCase: SearchMarginaliaUseCase
    let searchBooksUseCase: SearchBooksUseCase
    let fetchRecommendationsUseCase: FetchRecommendationsUseCase

    init(modelContext: ModelContext) {
        let bookRepository = SwiftDataBookRepository(modelContext: modelContext)
        let marginaliaRepository = SwiftDataMarginaliaRepository(modelContext: modelContext)

        self.bookRepository = bookRepository
        self.marginaliaRepository = marginaliaRepository

        self.addBookUseCase = AddBookUseCase(bookRepository: bookRepository)
        self.markProgressUseCase = MarkProgressUseCase(bookRepository: bookRepository)
        self.markFinishedUseCase = MarkFinishedUseCase(bookRepository: bookRepository)
        self.setRereadVerdictUseCase = SetRereadVerdictUseCase(bookRepository: bookRepository)
        self.addMarginaliaUseCase = AddMarginaliaUseCase(marginaliaRepository: marginaliaRepository)
        self.searchMarginaliaUseCase = SearchMarginaliaUseCase(
            marginaliaRepository: marginaliaRepository,
            bookRepository: bookRepository
        )
        let openLibraryService = OpenLibraryBookSearchService()
        self.searchBooksUseCase = SearchBooksUseCase(searchService: openLibraryService)
        self.fetchRecommendationsUseCase = FetchRecommendationsUseCase(
            bookRepository: bookRepository,
            recommendationService: openLibraryService
        )
    }
}

#if DEBUG
extension AppDependencies {
    /// Builds a throwaway in-memory container for SwiftUI `#Preview`s.
    static func previewInstance() -> AppDependencies {
        let schema = Schema(AppSchema.allModels)
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        guard let container = try? ModelContainer(for: schema, configurations: [configuration]) else {
            fatalError("Could not create preview ModelContainer")
        }
        return AppDependencies(modelContext: container.mainContext)
    }
}
#endif
