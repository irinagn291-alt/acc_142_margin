import SwiftUI

/// Drilldown target: book -> margins (marginalia). One reflective note per book.
struct BookDetailView: View {
    @State private var viewModel: BookDetailViewModel
    @FocusState private var noteFieldFocused: Bool

    init(bookID: UUID, dependencies: AppDependencies) {
        _viewModel = State(wrappedValue: BookDetailViewModel(
            bookID: bookID,
            bookRepository: dependencies.bookRepository,
            marginaliaRepository: dependencies.marginaliaRepository,
            markProgressUseCase: dependencies.markProgressUseCase,
            markFinishedUseCase: dependencies.markFinishedUseCase,
            setRereadVerdictUseCase: dependencies.setRereadVerdictUseCase,
            addMarginaliaUseCase: dependencies.addMarginaliaUseCase
        ))
    }

    var body: some View {
        ZStack {
            AppColor.background.ignoresSafeArea()

            if let book = viewModel.book {
                ScrollView {
                    VStack(alignment: .leading, spacing: 28) {
                        header(for: book)
                        progressSection(for: book)
                        if book.status == .finished {
                            rereadSection(for: book)
                        }
                        marginaliaSection
                    }
                    .padding(24)
                }
            } else if !viewModel.isLoading {
                EmptyStateView(message: "Book not found.")
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(AppColor.background, for: .navigationBar)
        .task { await viewModel.load() }
    }

    private func header(for book: Book) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(book.title)
                .font(AppFont.title(26))
                .foregroundStyle(AppColor.text)
            Text(book.author)
                .font(AppFont.body(15))
                .foregroundStyle(AppColor.secondary)
        }
    }

    private func progressSection(for book: Book) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Progress")
                .font(AppFont.caption())
                .foregroundStyle(AppColor.secondary)

            ProgressLine(fraction: book.progressFraction)

            HStack {
                TextField("Page", text: $viewModel.pageInput)
                    .keyboardType(.numberPad)
                    .font(AppFont.body())
                    .foregroundStyle(AppColor.text)
                    .padding(.vertical, 8)
                    .padding(.horizontal, 12)
                    .background(AppColor.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                Text("of \(book.totalPages)")
                    .font(AppFont.caption())
                    .foregroundStyle(AppColor.secondary)

                Spacer()

                Button("Save") { Task { await viewModel.saveProgress() } }
                    .font(AppFont.caption(14))
                    .foregroundStyle(AppColor.accent)
            }

            if book.status == .inProgress {
                Button {
                    Task { await viewModel.markFinished() }
                } label: {
                    Text("Finished Reading")
                        .font(AppFont.body(15).weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .foregroundStyle(AppColor.background)
                .background(AppColor.accent)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .padding(.top, 4)
            }
        }
    }

    private func rereadSection(for book: Book) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Reread it?")
                .font(AppFont.caption())
                .foregroundStyle(AppColor.secondary)

            HStack(spacing: 10) {
                verdictButton(title: "Would reread", verdict: .wouldReread, current: book.rereadVerdict)
                verdictButton(title: "No", verdict: .no, current: book.rereadVerdict)
            }
        }
    }

    private func verdictButton(title: String, verdict: RereadVerdict, current: RereadVerdict) -> some View {
        let isSelected = current == verdict
        return Button {
            Task { await viewModel.setRereadVerdict(verdict) }
        } label: {
            Text(title)
                .font(AppFont.caption(14))
                .padding(.vertical, 8)
                .padding(.horizontal, 14)
        }
        .foregroundStyle(isSelected ? AppColor.background : AppColor.text)
        .background(isSelected ? AppColor.accent : AppColor.surface)
        .clipShape(Capsule())
    }

    private var marginaliaSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("A thought in the margins")
                .font(AppFont.caption())
                .foregroundStyle(AppColor.secondary)

            TextEditor(text: $viewModel.noteInput)
                .focused($noteFieldFocused)
                .font(AppFont.body(15).italic())
                .foregroundStyle(AppColor.text)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 110)
                .padding(8)
                .background(AppColor.surface)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(AppColor.accent.opacity(0.3), lineWidth: 0.5)
                )

            HStack {
                TextField("Page", text: $viewModel.notePageInput)
                    .keyboardType(.numberPad)
                    .font(AppFont.caption())
                    .foregroundStyle(AppColor.text)
                    .padding(.vertical, 6)
                    .padding(.horizontal, 10)
                    .background(AppColor.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                    .frame(width: 110)

                Spacer()

                Button("Save thought") {
                    noteFieldFocused = false
                    Task { await viewModel.saveMarginalia() }
                }
                .font(AppFont.caption(14))
                .foregroundStyle(AppColor.accent)
            }
        }
    }
}

#Preview {
    let dependencies = AppDependencies.previewInstance()
    return NavigationStack {
        BookDetailView(bookID: UUID(), dependencies: dependencies)
    }
}
