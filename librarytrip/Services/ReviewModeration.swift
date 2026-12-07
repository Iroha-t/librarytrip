import Foundation
import Supabase

/// レビューを通報するときの理由。
enum ReportReason: String, CaseIterable {
    case offensive = "不快・攻撃的な内容"
    case sexualOrViolent = "性的・暴力的な内容"
    case personalInfo = "個人情報が書かれている"
    case spam = "宣伝・関係のない内容"
}

/// ブロックした投稿者1人分。解除の画面で見分けられるよう、きっかけの投稿もメモしておく。
struct BlockedAuthor: Codable, Identifiable {
    let id: String  // 投稿者の端末ID
    let memo: String
    let blockedAt: Date
}

/// レビューの通報と、投稿者のブロックを扱う。ブロックと「通報済み」はスマホ本体に覚えておく。
enum ReviewModeration {
    private static let blockedKey = "blocked_review_author_list"
    private static let reportedKey = "reported_review_ids"

    /// ブロックした投稿者・自分が通報した投稿・使えない言葉が入った投稿をのぞいた一覧を返す。
    static func visible(_ reviews: [ReviewRow]) -> [ReviewRow] {
        let blocked = Set(blockedAuthors().map(\.id))
        let reported = Set(UserDefaults.standard.stringArray(forKey: reportedKey) ?? [])
        return reviews.filter {
            !blocked.contains($0.deviceId)
                && !reported.contains($0.id.uuidString)
                && !ProhibitedWords.isContained(in: $0.comment)
        }
    }

    /// ブロックしている投稿者の一覧（新しい順）。
    static func blockedAuthors() -> [BlockedAuthor] {
        guard let data = UserDefaults.standard.data(forKey: blockedKey),
              let authors = try? JSONDecoder().decode([BlockedAuthor].self, from: data) else {
            return []
        }
        return authors
    }

    /// このレビューの投稿者を、これから表示しないようにする。
    static func block(_ review: ReviewRow) {
        let comment = review.comment.isEmpty ? "星\(review.rating)のレビュー" : "「\(review.comment.prefix(20))」"
        let author = BlockedAuthor(
            id: review.deviceId,
            memo: "\(review.libraryName) \(comment)",
            blockedAt: Date()
        )
        saveBlocked([author] + blockedAuthors().filter { $0.id != author.id })
    }

    /// ブロックを解除する。
    static func unblock(authorId: String) {
        saveBlocked(blockedAuthors().filter { $0.id != authorId })
    }

    /// 通報をサーバーに送り、その投稿を自分の画面から隠す。
    static func report(_ review: ReviewRow, reason: ReportReason, reporterId: String) async throws {
        let report = ReviewReportInsert(
            reviewId: review.id,
            reporterDeviceId: reporterId,
            reason: reason.rawValue
        )
        try await supabase
            .from("review_reports")
            .insert(report, returning: .minimal)
            .execute()
        append(review.id.uuidString, forKey: reportedKey)
    }

    private static func saveBlocked(_ authors: [BlockedAuthor]) {
        if let data = try? JSONEncoder().encode(authors) {
            UserDefaults.standard.set(data, forKey: blockedKey)
        }
    }

    private static func append(_ value: String, forKey key: String) {
        var values = UserDefaults.standard.stringArray(forKey: key) ?? []
        guard !values.contains(value) else { return }
        values.append(value)
        UserDefaults.standard.set(values, forKey: key)
    }
}
