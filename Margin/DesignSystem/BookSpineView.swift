import SwiftUI

/// A single book "spine" row: serif title, thin gold hairline, page-only progress.
/// No cover art — deliberately, per the spec's "no cover-art noise" hook.
struct BookSpineView: View {
    let book: Book

    private var isFinished: Bool { book.status == .finished }

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 2)
                .fill(isFinished ? AppColor.secondary.opacity(0.35) : AppColor.accent)
                .frame(width: 3)

            VStack(alignment: .leading, spacing: 4) {
                Text(book.title)
                    .font(AppFont.spineTitle())
                    .foregroundStyle(isFinished ? AppColor.secondary : AppColor.text)
                    .lineLimit(1)

                Text(book.author)
                    .font(AppFont.caption())
                    .foregroundStyle(AppColor.secondary)
                    .lineLimit(1)

                if !isFinished {
                    ProgressLine(fraction: book.progressFraction)
                } else {
                    Text(rereadLabel)
                        .font(AppFont.caption(11))
                        .foregroundStyle(AppColor.accent.opacity(0.8))
                }
            }

            Spacer()

            Text("\(book.currentPage)/\(book.totalPages)")
                .font(AppFont.caption(12))
                .foregroundStyle(AppColor.secondary)
                .monospacedDigit()
        }
        .padding(.vertical, 10)
        .opacity(isFinished ? 0.6 : 1)
        .animation(.easeInOut(duration: 0.6), value: isFinished)
    }

    private var rereadLabel: String {
        switch book.rereadVerdict {
        case .wouldReread: return "Would reread"
        case .no: return "Wouldn't reread"
        case .undecided: return "Finished"
        }
    }
}

/// A hairline progress indicator — no chrome, no percentages shouting at you.
struct ProgressLine: View {
    let fraction: Double

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(AppColor.secondary.opacity(0.25))
                    .frame(height: 1)
                Rectangle()
                    .fill(AppColor.accent)
                    .frame(width: max(0, proxy.size.width * fraction), height: 1)
            }
        }
        .frame(height: 1)
    }
}

#Preview {
    VStack {
        BookSpineView(book: Book(title: "Dune", author: "Frank Herbert", currentPage: 210, totalPages: 412))
        BookSpineView(book: Book(title: "Solaris", author: "Stanislaw Lem", currentPage: 204, totalPages: 204, status: .finished, rereadVerdict: .wouldReread))
    }
    .padding()
    .background(AppColor.background)
}
