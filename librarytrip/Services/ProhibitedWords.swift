import Foundation

/// 公開レビューで使えない言葉のチェック。言葉を足したいときは list に追加する。
enum ProhibitedWords {
    /// 「楽しいときもいい」などの普通の文が引っかからない言葉だけを入れている。
    static let list = [
        "死ね", "氏ね", "殺すぞ", "ころすぞ", "殺してやる", "消えろ",
        "キモい", "キモイ", "うざい", "ウザい", "クソ野郎", "カス野郎",
        "ガイジ", "池沼", "セックス", "レイプ", "エロい",
        "fuck", "bitch"
    ]

    /// 文章に使えない言葉が入っているかを調べる。
    static func isContained(in text: String) -> Bool {
        list.contains { text.localizedCaseInsensitiveContains($0) }
    }
}
