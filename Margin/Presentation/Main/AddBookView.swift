import SwiftUI

struct AddBookView: View {
    @State private var viewModel: AddBookViewModel
    @Environment(\.dismiss) private var dismiss
    let shelf: ShelfViewModel

    init(shelf: ShelfViewModel, searchBooksUseCase: SearchBooksUseCase) {
        self.shelf = shelf
        _viewModel = State(wrappedValue: AddBookViewModel(searchBooksUseCase: searchBooksUseCase))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppColor.background.ignoresSafeArea()

                VStack(spacing: 18) {
                    modePicker

                    if viewModel.mode == .search {
                        searchSection
                    } else {
                        manualSection
                    }
                }
                .padding(24)
            }
            .navigationTitle("Add a Book")
            .toolbarBackground(AppColor.background, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(AppColor.secondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        Task {
                            if await viewModel.save(using: shelf) { dismiss() }
                        }
                    }
                    .foregroundStyle(AppColor.accent)
                    .disabled(!viewModel.canSave || viewModel.isSaving)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var modePicker: some View {
        Picker("Mode", selection: $viewModel.mode) {
            ForEach(AddBookViewModel.Mode.allCases) { mode in
                Text(mode.rawValue).tag(mode)
            }
        }
        .pickerStyle(.segmented)
    }

    // MARK: - Search

    private var searchSection: some View {
        VStack(spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(AppColor.secondary)
                TextField("Title or author", text: $viewModel.searchQuery)
                    .font(AppFont.body())
                    .foregroundStyle(AppColor.text)
                    .autocorrectionDisabled()
                if viewModel.isSearching {
                    ProgressView()
                        .tint(AppColor.secondary)
                }
            }
            .padding(12)
            .background(AppColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: 10))

            if let selectedTitle = selectionSummary {
                Text(selectedTitle)
                    .font(AppFont.caption())
                    .foregroundStyle(AppColor.accent)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            if let message = viewModel.searchErrorMessage {
                Text(message)
                    .font(AppFont.caption())
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            resultsList
        }
    }

    private var selectionSummary: String? {
        guard viewModel.selectedResultID != nil, !viewModel.title.isEmpty else { return nil }
        return "Selected: \(viewModel.title)"
    }

    private var resultsList: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(viewModel.searchResults) { result in
                    resultRow(result)
                }

                if viewModel.searchResults.isEmpty && !viewModel.isSearching
                    && viewModel.searchQuery.trimmingCharacters(in: .whitespaces).count >= 2
                    && viewModel.searchErrorMessage == nil {
                    Text("No matches. Try a different spelling or add it manually.")
                        .font(AppFont.caption())
                        .foregroundStyle(AppColor.secondary)
                        .padding(.top, 24)
                }
            }
        }
        .scrollDismissesKeyboard(.immediately)
    }

    private func resultRow(_ result: BookSearchResult) -> some View {
        let isSelected = result.id == viewModel.selectedResultID
        return Button {
            viewModel.select(result)
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(result.title)
                        .font(AppFont.spineTitle(15))
                        .foregroundStyle(AppColor.text)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                    Text(detailLine(for: result))
                        .font(AppFont.caption(12))
                        .foregroundStyle(AppColor.secondary)
                        .lineLimit(1)
                }
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(AppColor.accent)
                }
            }
            .padding(12)
            .background(AppColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? AppColor.accent.opacity(0.6) : .clear, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private func detailLine(for result: BookSearchResult) -> String {
        var parts: [String] = []
        if !result.author.isEmpty { parts.append(result.author) }
        if let year = result.firstPublishYear { parts.append(String(year)) }
        if let pages = result.pageCount { parts.append("\(pages) pages") }
        return parts.joined(separator: " · ")
    }

    // MARK: - Manual

    private var manualSection: some View {
        VStack(spacing: 18) {
            LabeledField(label: "Title", text: $viewModel.title)
            LabeledField(label: "Author", text: $viewModel.author)
            LabeledField(label: "Total pages", text: $viewModel.pages, keyboard: .numberPad)

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(AppFont.caption())
                    .foregroundStyle(.red)
            }

            Spacer()
        }
    }
}

private struct LabeledField: View {
    let label: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(AppFont.caption())
                .foregroundStyle(AppColor.secondary)
            TextField("", text: $text)
                .font(AppFont.body())
                .foregroundStyle(AppColor.text)
                .keyboardType(keyboard)
                .padding(.vertical, 8)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(AppColor.secondary.opacity(0.3))
                        .frame(height: 0.5)
                }
        }
    }
}

#if DEBUG
#Preview {
    AddBookView(
        shelf: ShelfViewModel(
            bookRepository: PreviewBookRepository(),
            addBookUseCase: AddBookUseCase(bookRepository: PreviewBookRepository()),
            markFinishedUseCase: MarkFinishedUseCase(bookRepository: PreviewBookRepository())
        ),
        searchBooksUseCase: SearchBooksUseCase(searchService: OpenLibraryBookSearchService())
    )
}
#endif
