import SwiftUI

/// Quiet, literary empty state — exact copy is supplied by each call site.
struct EmptyStateView: View {
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "books.vertical")
                .font(.system(size: 36, weight: .light))
                .foregroundStyle(AppColor.secondary.opacity(0.6))

            Text(message)
                .font(AppFont.body())
                .foregroundStyle(AppColor.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(AppFont.caption(14))
                    .foregroundStyle(AppColor.accent)
                    .padding(.top, 4)
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity)
    }
}
