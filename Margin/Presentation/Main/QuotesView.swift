import SwiftUI

/// Quiet search across your own quotes — searches only the reader's own marginalia.
struct QuotesView: View {
    @State private var viewModel: QuotesViewModel

    init(dependencies: AppDependencies) {
        _viewModel = State(wrappedValue: QuotesViewModel(searchMarginaliaUseCase: dependencies.searchMarginaliaUseCase))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppColor.background.ignoresSafeArea()

                if viewModel.query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    EmptyStateView(message: "Find your own thought — by word, page, or book.")
                } else if viewModel.results.isEmpty && !viewModel.isSearching {
                    EmptyStateView(message: "Nothing turned up among your marginalia.")
                } else {
                    List(viewModel.results) { result in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(result.book.title)
                                .font(AppFont.spineTitle(16))
                                .foregroundStyle(AppColor.text)
                            Text("«\(result.marginalia.text)»")
                                .font(AppFont.body(15).italic())
                                .foregroundStyle(AppColor.secondary)
                            if let page = result.marginalia.page {
                                Text("p. \(page)")
                                    .font(AppFont.caption(12))
                                    .foregroundStyle(AppColor.accent.opacity(0.8))
                            }
                        }
                        .padding(.vertical, 6)
                        .listRowBackground(AppColor.background)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Quotes")
            .toolbarBackground(AppColor.background, for: .navigationBar)
            .searchable(text: $viewModel.query, prompt: "Search your thoughts")
            .onChange(of: viewModel.query) { _, _ in viewModel.queryChanged() }
        }
        .tint(AppColor.accent)
    }
}

#if DEBUG
#Preview {
    QuotesView(dependencies: AppDependencies.previewInstance())
}
#endif
