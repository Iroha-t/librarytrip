import Foundation

/// ブロックした投稿者の一覧と、解除を管理する。
@MainActor
@Observable
final class BlockedAuthorsViewModel {
    private(set) var authors: [BlockedAuthor] = []

    /// 保存されている一覧を読み込む。
    func load() {
        authors = ReviewModeration.blockedAuthors()
    }

    /// 1人分のブロックを解除して、一覧を更新する。
    func unblock(_ author: BlockedAuthor) {
        ReviewModeration.unblock(authorId: author.id)
        load()
    }
}
