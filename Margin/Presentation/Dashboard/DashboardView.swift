import SwiftUI

/// Analytics: read vs in-progress counts and the yearly "spine summary" collage.
struct DashboardView: View {
    @State private var viewModel: DashboardViewModel

    init(dependencies: AppDependencies) {
        _viewModel = State(wrappedValue: DashboardViewModel(
            bookRepository: dependencies.bookRepository,
            fetchRecommendationsUseCase: dependencies.fetchRecommendationsUseCase,
            addBookUseCase: dependencies.addBookUseCase
        ))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppColor.background.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 32) {
                        if viewModel.isEmpty && !viewModel.isLoading {
                            Text("The shelf is empty. Set down your first book — and leave a thought in the margins.")
                                .font(AppFont.body(14))
                                .foregroundStyle(AppColor.secondary)
                                .padding(.top, 8)
                        } else {
                            countsSection
                            spineSummarySection
                        }
                        recommendationsSection
                    }
                    .padding(24)
                }
            }
            .navigationTitle("Dashboard")
            .toolbarBackground(AppColor.background, for: .navigationBar)
            .onAppear {
                Task { await viewModel.load() }
                Task { await viewModel.loadRecommendations() }
            }
        }
        .tint(AppColor.accent)
    }

    // MARK: - Recommendations

    private var recommendationsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Worth a look")
                    .font(AppFont.spineTitle(18))
                    .foregroundStyle(AppColor.text)
                Text("From the Open Library catalog, based on your shelf.")
                    .font(AppFont.caption(12))
                    .foregroundStyle(AppColor.secondary)
            }

            if viewModel.isLoadingRecommendations {
                HStack {
                    Spacer()
                    ProgressView()
                        .tint(AppColor.secondary)
                    Spacer()
                }
                .padding(.vertical, 24)
            } else if viewModel.recommendationsUnavailable {
                Text("Recommendations need an internet connection. They'll be back.")
                    .font(AppFont.body(14))
                    .foregroundStyle(AppColor.secondary)
            } else if viewModel.recommendations.isEmpty {
                Text("Nothing to suggest right now.")
                    .font(AppFont.body(14))
                    .foregroundStyle(AppColor.secondary)
            } else {
                VStack(spacing: 8) {
                    ForEach(viewModel.recommendations) { result in
                        recommendationRow(result)
                    }
                }
            }
        }
    }

    private func recommendationRow(_ result: BookSearchResult) -> some View {
        let isAdded = viewModel.addedRecommendationIDs.contains(result.id)
        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(result.title)
                    .font(AppFont.spineTitle(15))
                    .foregroundStyle(AppColor.text)
                    .lineLimit(2)
                Text(recommendationDetail(result))
                    .font(AppFont.caption(12))
                    .foregroundStyle(AppColor.secondary)
                    .lineLimit(1)
            }
            Spacer()
            Button {
                Task { await viewModel.addToShelf(result) }
            } label: {
                Image(systemName: isAdded ? "checkmark" : "plus")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(isAdded ? AppColor.secondary : AppColor.accent)
                    .frame(width: 34, height: 34)
                    .background(AppColor.background)
                    .clipShape(Circle())
            }
            .disabled(isAdded)
            .accessibilityLabel(isAdded ? "Added to shelf" : "Add \(result.title) to shelf")
        }
        .padding(12)
        .background(AppColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private func recommendationDetail(_ result: BookSearchResult) -> String {
        var parts: [String] = []
        if !result.author.isEmpty { parts.append(result.author) }
        if let year = result.firstPublishYear { parts.append(String(year)) }
        if let pages = result.pageCount { parts.append("\(pages) pages") }
        return parts.joined(separator: " · ")
    }

    private var countsSection: some View {
        HStack(spacing: 16) {
            countCard(title: "In progress", value: viewModel.inProgressCount)
            countCard(title: "Finished", value: viewModel.finishedCount)
            countCard(title: "Would reread", value: viewModel.wouldRereadCount)
        }
    }

    private func countCard(title: String, value: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("\(value)")
                .font(AppFont.title(30))
                .foregroundStyle(AppColor.accent)
            Text(title)
                .font(AppFont.caption(12))
                .foregroundStyle(AppColor.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(AppColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var spineSummarySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Yearly spine summary")
                .font(AppFont.spineTitle(18))
                .foregroundStyle(AppColor.text)

            if viewModel.yearSummaries.isEmpty {
                Text("Your yearly summary will appear here once you finish your first book.")
                    .font(AppFont.body(14))
                    .foregroundStyle(AppColor.secondary)
            } else {
                ForEach(viewModel.yearSummaries) { summary in
                    YearSpineCollage(summary: summary)
                }
            }
        }
    }
}

/// A dense row of thin gold-on-dark spines — one year's reading at a glance.
private struct YearSpineCollage: View {
    let summary: DashboardViewModel.YearSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("\(summary.year.description) · \(summary.books.count) books")
                .font(AppFont.caption())
                .foregroundStyle(AppColor.secondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 3) {
                    ForEach(summary.books, id: \.id) { book in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(AppColor.accent.opacity(spineOpacity(for: book)))
                            .frame(width: 10, height: 64)
                    }
                }
            }
        }
        .padding(16)
        .background(AppColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func spineOpacity(for book: Book) -> Double {
        switch book.rereadVerdict {
        case .wouldReread: return 0.95
        case .no: return 0.4
        case .undecided: return 0.65
        }
    }
}

#if DEBUG
#Preview {
    DashboardView(dependencies: AppDependencies.previewInstance())
}
#endif
