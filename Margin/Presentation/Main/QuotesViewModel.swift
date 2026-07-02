import Foundation
import Observation

/// Quiet search across the reader's own marginalia — no server, no index, just text.
@MainActor
@Observable
final class QuotesViewModel {
    var query = ""
    private(set) var results: [SearchMarginaliaUseCase.Result] = []
    private(set) var isSearching = false

    private let searchMarginaliaUseCase: SearchMarginaliaUseCase
    private var searchTask: Task<Void, Never>?

    init(searchMarginaliaUseCase: SearchMarginaliaUseCase) {
        self.searchMarginaliaUseCase = searchMarginaliaUseCase
    }

    func queryChanged() {
        searchTask?.cancel()
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            results = []
            return
        }
        searchTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(250))
            guard let self, !Task.isCancelled else { return }
            await self.runSearch()
        }
    }

    private func runSearch() async {
        isSearching = true
        defer { isSearching = false }
        results = (try? await searchMarginaliaUseCase.execute(query: query)) ?? []
    }
}
