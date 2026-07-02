import SwiftUI

/// Main screen: vertical shelf of spines, grouped "in progress" / "finished".
/// Navigation: shelf -> book -> marginalia (drilldown), per the spec.
struct ShelfView: View {
    @State private var viewModel: ShelfViewModel
    private let dependencies: AppDependencies

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
        _viewModel = State(wrappedValue: ShelfViewModel(
            bookRepository: dependencies.bookRepository,
            addBookUseCase: dependencies.addBookUseCase,
            markFinishedUseCase: dependencies.markFinishedUseCase
        ))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppColor.background.ignoresSafeArea()

                if viewModel.isEmpty && !viewModel.isLoading {
                    EmptyStateView(
                        message: "The shelf is empty. Set down your first book — and leave a thought in the margins.",
                        actionTitle: "Add a Book",
                        action: { viewModel.isShowingAddBook = true }
                    )
                } else {
                    List {
                        if !viewModel.inProgressBooks.isEmpty {
                            Section {
                                ForEach(viewModel.inProgressBooks) { book in
                                    NavigationLink(value: book.id) {
                                        BookSpineView(book: book)
                                    }
                                    .listRowBackground(AppColor.background)
                                }
                            } header: {
                                Text("In Progress")
                                    .font(AppFont.caption())
                                    .foregroundStyle(AppColor.secondary)
                            }
                        }

                        if !viewModel.finishedBooks.isEmpty {
                            Section {
                                ForEach(viewModel.finishedBooks) { book in
                                    NavigationLink(value: book.id) {
                                        BookSpineView(book: book)
                                    }
                                    .listRowBackground(AppColor.background)
                                }
                            } header: {
                                Text("Finished")
                                    .font(AppFont.caption())
                                    .foregroundStyle(AppColor.secondary)
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Margin")
            .toolbarBackground(AppColor.background, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.isShowingAddBook = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .foregroundStyle(AppColor.accent)
                }
            }
            .navigationDestination(for: UUID.self) { bookID in
                BookDetailView(bookID: bookID, dependencies: dependencies)
            }
            .sheet(isPresented: $viewModel.isShowingAddBook) {
                AddBookView(shelf: viewModel, searchBooksUseCase: dependencies.searchBooksUseCase)
            }
            .onAppear { Task { await viewModel.load() } }
            .refreshable { await viewModel.load() }
        }
        .tint(AppColor.accent)
    }
}

#if DEBUG
#Preview {
    ShelfView(dependencies: AppDependencies.previewInstance())
}
#endif
