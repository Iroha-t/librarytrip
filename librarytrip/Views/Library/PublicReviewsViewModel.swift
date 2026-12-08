import Foundation

/// 図書館の公開レビュー一覧と訪問者数の読み込み、通報・ブロックを管理する。
@MainActor
@Observable
final class PublicReviewsViewModel {
    private(set) var reviews: [ReviewRow] = []
    private(set) var isLoading = false
    private(set) var visitorCount: Int?
    var noticeMessage: String?

    /// 表示しているレビューの星の平均。レビューが無ければ nil。
    var averageRating: Double? {
        guard !reviews.isEmpty else { return nil }
        return Double(reviews.map(\.rating).reduce(0, +)) / Double(reviews.count)
    }

    /// 訪問者数と公開レビューを取り直し、ブロックや通報した分をのぞいて表示する。
    func load(for library: Library, appState: AppState) async {
        isLoading = true
        visitorCount = await appState.visitorCount(for: library)
        reviews = ReviewModeration.visible(await appState.loadPublicReviews(for: library))
        isLoading = false
    }

    /// レビューを通報して、一覧から隠す。
    func report(_ review: ReviewRow, reason: ReportReason, reporterId: String) async {
        do {
            try await ReviewModeration.report(review, reason: reason, reporterId: reporterId)
            reviews = ReviewModeration.visible(reviews)
            noticeMessage = "通報を受け付けました。この投稿は表示されなくなります"
        } catch {
            print("[Moderation] ❌ report: \(error)")
            noticeMessage = "通報を送れませんでした。通信の状態を確認して、もう一度試してください"
        }
    }

    /// 投稿者をブロックして、その人のレビューを一覧から隠す。
    func block(_ review: ReviewRow) {
        ReviewModeration.block(review)
        reviews = ReviewModeration.visible(reviews)
        noticeMessage = "この投稿者をブロックしました"
    }
}
