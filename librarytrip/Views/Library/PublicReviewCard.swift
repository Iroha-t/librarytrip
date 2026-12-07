import SwiftUI

/// 公開レビュー1件分のカード。他の人の投稿には、通報とブロックのメニューを付ける。
struct PublicReviewCard: View {
    let review: ReviewRow
    let isMine: Bool
    let onReport: (ReportReason) -> Void
    let onBlock: () -> Void

    @State private var showBlockConfirm = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            header

            if !review.comment.isEmpty {
                Text(review.comment)
                    .font(.subheadline)
                    .foregroundColor(.toshoText)
                    .lineLimit(4)
            }

            if !review.tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(review.tags.compactMap { LibraryTag(rawValue: $0) }, id: \.rawValue) { tag in
                            TagChip(tag: tag)
                        }
                    }
                }
            }
        }
        .padding(14)
        .background(Color.toshoCard)
        .clipShape(RoundedRectangle(cornerRadius: ToshoTheme.cornerRadius))
        .shadow(color: .black.opacity(ToshoTheme.shadowOpacity), radius: 6, y: 2)
        .confirmationDialog("この投稿者をブロックしますか？", isPresented: $showBlockConfirm, titleVisibility: .visible) {
            Button("ブロックする", role: .destructive, action: onBlock)
            Button("キャンセル", role: .cancel) {}
        } message: {
            Text("この人のレビューは表示されなくなります")
        }
    }

    private var header: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(Color.toshoGreen.opacity(0.15))
                .frame(width: 36, height: 36)
                .overlay(
                    Image(systemName: "person.fill")
                        .font(.subheadline)
                        .foregroundColor(.toshoGreen)
                )

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 2) {
                    ForEach(0..<5, id: \.self) { i in
                        Image(systemName: i < review.rating ? "star.fill" : "star")
                            .font(.caption2)
                            .foregroundColor(.toshoAmber)
                    }
                }
                Text(review.visitedAt)
                    .font(.caption)
                    .foregroundColor(.toshoSubtext)
            }
            Spacer()

            if !isMine {
                moderationMenu
            }
        }
    }

    private var moderationMenu: some View {
        Menu {
            Menu {
                ForEach(ReportReason.allCases, id: \.self) { reason in
                    Button(reason.rawValue) { onReport(reason) }
                }
            } label: {
                Label("通報する", systemImage: "exclamationmark.bubble")
            }
            Button(role: .destructive) {
                showBlockConfirm = true
            } label: {
                Label("この投稿者をブロック", systemImage: "hand.raised")
            }
        } label: {
            Image(systemName: "ellipsis")
                .foregroundColor(.toshoSubtext)
                .frame(width: 44, height: 36)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("通報・ブロック")
    }
}

#Preview {
    PublicReviewCard(
        review: ReviewRow(
            id: UUID(),
            deviceId: "preview",
            stableKey: "preview",
            libraryName: "中央図書館",
            prefecture: "東京都",
            city: "千代田区",
            rating: 4,
            comment: "静かで勉強しやすかったです",
            tags: [],
            isPublic: true,
            visitedAt: "2026-12-01"
        ),
        isMine: false,
        onReport: { _ in },
        onBlock: {}
    )
    .padding()
    .background(Color.toshoCream)
}
