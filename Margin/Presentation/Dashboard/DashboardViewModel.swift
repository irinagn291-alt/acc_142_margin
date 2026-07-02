import Foundation
import Observation

@MainActor
@Observable
final class DashboardViewModel {
    struct YearSummary: Identifiable {
        let year: Int
        let books: [Book]
        var id: Int { year }
    }

    private(set) var inProgressCount = 0
    private(set) var finishedCount = 0
    private(set) var wouldRereadCount = 0
    private(set) var yearSummaries: [YearSummary] = []
    var isLoading = false

    private(set) var recommendations: [BookSearchResult] = []
    private(set) var isLoadingRecommendations = false
    private(set) var recommendationsUnavailable = false
    private(set) var addedRecommendationIDs: Set<String> = []

    private let bookRepository: BookRepository
    private let fetchRecommendationsUseCase: FetchRecommendationsUseCase
    private let addBookUseCase: AddBookUseCase

    init(
        bookRepository: BookRepository,
        fetchRecommendationsUseCase: FetchRecommendationsUseCase,
        addBookUseCase: AddBookUseCase
    ) {
        self.bookRepository = bookRepository
        self.fetchRecommendationsUseCase = fetchRecommendationsUseCase
        self.addBookUseCase = addBookUseCase
    }

    var isEmpty: Bool { inProgressCount == 0 && finishedCount == 0 }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        guard let all = try? await bookRepository.fetchAll() else { return }

        inProgressCount = all.filter { $0.status == .inProgress }.count
        let finished = all.filter { $0.status == .finished }
        finishedCount = finished.count
        wouldRereadCount = finished.filter { $0.rereadVerdict == .wouldReread }.count

        let calendar = Calendar.current
        let grouped = Dictionary(grouping: finished) { book in
            calendar.component(.year, from: book.dateFinished ?? book.dateAdded)
        }
        yearSummaries = grouped
            .map { YearSummary(year: $0.key, books: $0.value) }
            .sorted { $0.year > $1.year }
    }

    func loadRecommendations() async {
        guard recommendations.isEmpty, !isLoadingRecommendations else { return }
        isLoadingRecommendations = true
        recommendationsUnavailable = false
        defer { isLoadingRecommendations = false }
        do {
            recommendations = try await fetchRecommendationsUseCase.execute()
        } catch {
            recommendationsUnavailable = true
        }
    }

    /// Puts a recommended book straight onto the shelf.
    func addToShelf(_ result: BookSearchResult) async {
        guard !addedRecommendationIDs.contains(result.id) else { return }
        do {
            _ = try await addBookUseCase.execute(
                title: result.title,
                author: result.author,
                totalPages: result.pageCount ?? 0
            )
            addedRecommendationIDs.insert(result.id)
            HapticsService.lightTap()
            await load()
        } catch {
            // Non-fatal: the row simply stays addable.
        }
    }
}
