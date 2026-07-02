import SwiftUI

struct SettingsView: View {
    @State private var viewModel: SettingsViewModel
    @AppStorage("preferredAppearance") private var preferredAppearance: String = AppearanceOption.dark.rawValue
    @State private var isShowingResetConfirm = false

    init(dependencies: AppDependencies) {
        _viewModel = State(wrappedValue: SettingsViewModel(
            bookRepository: dependencies.bookRepository,
            marginaliaRepository: dependencies.marginaliaRepository
        ))
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Appearance") {
                    Picker("Theme", selection: $preferredAppearance) {
                        ForEach(AppearanceOption.allCases, id: \.rawValue) { option in
                            Text(option.label).tag(option.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .listRowBackground(AppColor.surface)

                Section("Quotes") {
                    Button {
                        Task { await viewModel.exportQuotes() }
                    } label: {
                        HStack {
                            Text("Export Quotes")
                            if viewModel.isExporting {
                                Spacer()
                                ProgressView()
                            }
                        }
                    }
                    .foregroundStyle(AppColor.accent)

                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .font(AppFont.caption())
                            .foregroundStyle(.red)
                    }
                }
                .listRowBackground(AppColor.surface)

                Section("About") {
                    HStack {
                        Text("Margin")
                        Spacer()
                        Text("1.0")
                            .foregroundStyle(AppColor.secondary)
                    }
                    Text("What you've read, quietly on the shelf.")
                        .font(AppFont.caption(13))
                        .foregroundStyle(AppColor.secondary)
                }
                .listRowBackground(AppColor.surface)

                Section {
                    Button("Reset All Data", role: .destructive) {
                        isShowingResetConfirm = true
                    }
                }
                .listRowBackground(AppColor.surface)
            }
            .scrollContentBackground(.hidden)
            .background(AppColor.background)
            .navigationTitle("Settings")
            .toolbarBackground(AppColor.background, for: .navigationBar)
            .confirmationDialog(
                "Delete all books and thoughts? This cannot be undone.",
                isPresented: $isShowingResetConfirm,
                titleVisibility: .visible
            ) {
                Button("Reset", role: .destructive) {
                    Task { await viewModel.resetAllData() }
                }
                Button("Cancel", role: .cancel) {}
            }
            .sheet(item: Binding(
                get: { viewModel.exportText.map(ExportPayload.init) },
                set: { newValue in viewModel.exportText = newValue?.text }
            )) { payload in
                ShareSheet(text: payload.text)
            }
        }
        .tint(AppColor.accent)
    }
}

private struct ExportPayload: Identifiable {
    let text: String
    var id: String { text }
}

private struct ShareSheet: UIViewControllerRepresentable {
    let text: String

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [text], applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

enum AppearanceOption: String, CaseIterable {
    case dark
    case light
    case system

    var label: String {
        switch self {
        case .dark: return "Dark"
        case .light: return "Light"
        case .system: return "System"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .dark: return .dark
        case .light: return .light
        case .system: return nil
        }
    }
}

#if DEBUG
#Preview {
    SettingsView(dependencies: AppDependencies.previewInstance())
}
#endif
