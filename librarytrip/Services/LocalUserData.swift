import Foundation

/// アカウント削除のときに、iPhone の中の設定や履歴を消す。ニックネームは画面を閉じたあとに別で消す。
enum LocalUserData {
    private static let keys = [
        "avatar_image",
        "search_history_places",
        "blocked_review_author_list",
        "reported_review_ids",
        "librarytrip_wishlist_stable_keys",
        "agreed_review_rules"
    ]

    /// 保存している項目をまとめて消す。
    static func remove() {
        keys.forEach { UserDefaults.standard.removeObject(forKey: $0) }
    }
}
