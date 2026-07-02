import SwiftUI

/// 3-screen "story" onboarding, copy verbatim from the spec.
struct OnboardingView: View {
    @State private var viewModel: OnboardingViewModel
    @FocusState private var focusedField: Field?

    private enum Field { case title, author, pages }

    init(viewModel: OnboardingViewModel) {
        _viewModel = State(wrappedValue: viewModel)
    }

    var body: some View {
        ZStack {
            AppColor.background.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer(minLength: 24)

                Group {
                    switch viewModel.step {
                    case .farewell: farewellPage
                    case .marginalia: marginaliaPage
                    case .firstBook: firstBookPage
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .trailing)))
                .id(viewModel.step)

                Spacer(minLength: 24)

                stepDots

                ctaButton
                    .padding(.horizontal, 32)
                    .padding(.bottom, 40)
                    .padding(.top, 20)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: viewModel.step)
    }

    // MARK: Page 1

    private var farewellPage: some View {
        VStack(spacing: 28) {
            VStack(spacing: 6) {
                ForEach(0..<5) { index in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(AppColor.secondary.opacity(0.18))
                        .frame(width: 140 - CGFloat(index) * 4, height: 10)
                }
            }
            .opacity(0.7)

            Text("Books fade,\nthoughts remain")
                .font(AppFont.title())
                .foregroundStyle(AppColor.text)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 32)
    }

    // MARK: Page 2

    private var marginaliaPage: some View {
        VStack(spacing: 28) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Dune")
                    .font(AppFont.spineTitle(20))
                    .foregroundStyle(AppColor.text)
                Rectangle()
                    .fill(AppColor.accent)
                    .frame(width: 28, height: 1)
                Text("\"Fear is the mind-killer...\" — p. 118")
                    .font(AppFont.body(15))
                    .italic()
                    .foregroundStyle(AppColor.secondary)
            }
            .padding(20)
            .background(AppColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(AppColor.accent.opacity(0.4), lineWidth: 0.5)
            )
            .padding(.horizontal, 32)

            Text("One thought in the margins")
                .font(AppFont.title())
                .foregroundStyle(AppColor.text)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: Page 3

    private var firstBookPage: some View {
        VStack(spacing: 24) {
            Text("Add your first book")
                .font(AppFont.title())
                .foregroundStyle(AppColor.text)
                .multilineTextAlignment(.center)

            VStack(spacing: 14) {
                MarginTextField(placeholder: "Title", text: $viewModel.titleInput)
                    .focused($focusedField, equals: .title)
                MarginTextField(placeholder: "Author", text: $viewModel.authorInput)
                    .focused($focusedField, equals: .author)
                MarginTextField(placeholder: "Total pages", text: $viewModel.pagesInput, keyboard: .numberPad)
                    .focused($focusedField, equals: .pages)
            }
            .padding(.horizontal, 32)

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(AppFont.caption())
                    .foregroundStyle(.red)
            }

            Button("Skip") { viewModel.skipFirstBook() }
                .font(AppFont.caption(14))
                .foregroundStyle(AppColor.secondary)
        }
    }

    // MARK: Shared chrome

    private var stepDots: some View {
        HStack(spacing: 6) {
            ForEach(OnboardingViewModel.Step.allCases, id: \.self) { step in
                Circle()
                    .fill(step == viewModel.step ? AppColor.accent : AppColor.secondary.opacity(0.3))
                    .frame(width: 6, height: 6)
            }
        }
        .padding(.bottom, 8)
    }

    private var ctaButton: some View {
        Button {
            focusedField = nil
            switch viewModel.step {
            case .farewell, .marginalia:
                viewModel.advance()
            case .firstBook:
                Task { await viewModel.addFirstBookAndFinish() }
            }
        } label: {
            Group {
                if viewModel.isSaving {
                    ProgressView()
                        .tint(AppColor.background)
                } else {
                    Text(ctaTitle)
                        .font(AppFont.body(17).weight(.semibold))
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
        }
        .foregroundStyle(AppColor.background)
        .background(AppColor.accent)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .disabled(viewModel.step == .firstBook && (!viewModel.canAdvanceFromForm || viewModel.isSaving))
        .opacity(viewModel.step == .firstBook && !viewModel.canAdvanceFromForm ? 0.5 : 1)
    }

    private var ctaTitle: String {
        switch viewModel.step {
        case .farewell: return "Next"
        case .marginalia: return "Got it"
        case .firstBook: return "Add"
        }
    }
}

private struct MarginTextField: View {
    let placeholder: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default

    var body: some View {
        TextField("", text: $text, prompt: Text(placeholder).foregroundStyle(AppColor.secondary.opacity(0.6)))
            .font(AppFont.body())
            .foregroundStyle(AppColor.text)
            .keyboardType(keyboard)
            .padding(.vertical, 10)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(AppColor.secondary.opacity(0.3))
                    .frame(height: 0.5)
            }
    }
}

#if DEBUG
#Preview {
    OnboardingView(viewModel: OnboardingViewModel(
        addBookUseCase: AddBookUseCase(bookRepository: PreviewBookRepository()),
        onFinished: {}
    ))
}
#endif
