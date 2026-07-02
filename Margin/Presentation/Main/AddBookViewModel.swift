import Foundation
import Observation

@MainActor
@Observable
final class AddBookViewModel {
    enum Mode: String, CaseIterable, Identifiable {
        case search = "Search"
        case manual = "Manual"

        var id: String { rawValue }
    }

    var mode: Mode = .search

    var title = ""
    var author = ""
    var pages = ""
    var isSaving = false
    var errorMessage: String?

    var searchQuery = "" {
        didSet { scheduleSearch() }
    }
    private(set) var searchResults: [BookSearchResult] = []
    private(set) var isSearching = false
    private(set) var searchErrorMessage: String?
    private(set) var selectedResultID: String?

    private let searchBooksUseCase: SearchBooksUseCase
    private var searchTask: Task<Void, Never>?

    init(searchBooksUseCase: SearchBooksUseCase) {
        self.searchBooksUseCase = searchBooksUseCase
    }

    var canSave: Bool { !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    func select(_ result: BookSearchResult) {
        selectedResultID = result.id
        title = result.title
        author = result.author
        pages = result.pageCount.map(String.init) ?? ""
        HapticsService.lightTap()
    }

    func save(using shelf: ShelfViewModel) async -> Bool {
        guard canSave else { return false }
        isSaving = true
        defer { isSaving = false }
        let success = await shelf.addBook(title: title, author: author, totalPages: Int(pages) ?? 0)
        if !success {
            errorMessage = shelf.errorMessage
        }
        return success
    }

    /// Debounced live search: waits for a typing pause before hitting the API.
    private func scheduleSearch() {
        searchTask?.cancel()
        let query = searchQuery
        searchErrorMessage = nil

        guard query.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2 else {
            searchResults = []
            isSearching = false
            return
        }

        isSearching = true
        searchTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 400_000_000)
            guard let self, !Task.isCancelled else { return }
            do {
                let results = try await self.searchBooksUseCase.execute(query: query)
                guard !Task.isCancelled else { return }
                self.searchResults = results
                self.isSearching = false
            } catch is CancellationError {
            } catch {
                guard !Task.isCancelled else { return }
                self.searchResults = []
                self.isSearching = false
                self.searchErrorMessage = "Search is unavailable. Check your connection or add the book manually."
            }
        }
    }
}
