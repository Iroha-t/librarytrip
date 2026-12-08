import Foundation

/// 貸出レシートから読み取った内容。
struct ReceiptResult {
    var titles: [String]
    var dueDate: Date?
}

/// 貸出レシートの文字の行から、本のタイトルらしい行と返却期限を取り出す。
/// 図書館ごとにレシートの形が違うので、結果は必ず画面で確認してもらう。
enum ReceiptParser {
    private static let skipWords = [
        "返却", "貸出", "貸し出し", "期限", "ご利用", "利用者", "利用カード", "カード番号", "ありがとう",
        "冊数", "合計", "資料番号", "資料名", "書名", "タイトル", "電話", "TEL", "開館", "休館",
        "予約資料", "予約が", "発行", "http", "www", "延滞", "ください", "下さい", "いたします", "致します"
    ]

    static func parse(_ lines: [String], today: Date = Date()) -> ReceiptResult {
        ReceiptResult(
            titles: lines.compactMap { title(in: $0, today: today) },
            dueDate: dueDate(in: lines, today: today)
        )
    }

    /// 「返却」「期限」と書かれた行（とその次の2行）の日付を返却期限にする。
    private static func dueDate(in lines: [String], today: Date) -> Date? {
        for (index, line) in lines.enumerated() where line.contains("返却") || line.contains("期限") {
            for candidate in lines[index..<min(index + 3, lines.count)] {
                if let date = date(in: candidate, today: today) { return date }
            }
        }
        // 見出しが読めなかったときは、今日より先のいちばん遅い日付を使う
        return lines.compactMap { date(in: $0, today: today) }.filter { $0 > today }.max()
    }

    /// 1行の中の日付（2026年12月15日、R8.12.15、12月15日 など）を読み取る。
    static func date(in line: String, today: Date) -> Date? {
        let text = line.applyingTransform(.fullwidthToHalfwidth, reverse: false) ?? line
        let calendar = Calendar(identifier: .gregorian)

        func make(_ year: Int, _ month: Substring, _ day: Substring) -> Date? {
            guard let month = Int(month), let day = Int(day) else { return nil }
            let parts = DateComponents(year: year, month: month, day: day, hour: 23, minute: 59)
            guard let date = calendar.date(from: parts),
                  calendar.component(.month, from: date) == month,
                  calendar.component(.day, from: date) == day else { return nil }
            return date
        }

        if let match = text.firstMatch(of: #/(20\d{2})\s*[年\/.\-]\s*(\d{1,2})\s*[月\/.\-]\s*(\d{1,2})/#),
           let year = Int(match.1) {
            return make(year, match.2, match.3)
        }
        if let match = text.firstMatch(of: #/(?:令和|R)\s*(\d{1,2})\s*[年\/.\-]\s*(\d{1,2})\s*[月\/.\-]\s*(\d{1,2})/#),
           let era = Int(match.1) {
            return make(2018 + era, match.2, match.3)
        }
        if let match = text.firstMatch(of: #/(\d{1,2})\s*月\s*(\d{1,2})\s*日/#) ?? text.firstMatch(of: #/(?:^|[^\d\/])(\d{1,2})\/(\d{1,2})(?![\d\/])/#) {
            // 年が書かれていないときは今年。半年以上前になるなら来年とみなす
            let year = calendar.component(.year, from: today)
            guard let date = make(year, match.1, match.2) else { return nil }
            if today.timeIntervalSince(date) > 60 * 60 * 24 * 180 {
                return make(year + 1, match.1, match.2)
            }
            return date
        }
        return nil
    }

    /// 本のタイトルらしい行なら、番号などを取りのぞいて返す。
    private static func title(in line: String, today: Date) -> String? {
        var text = line.trimmingCharacters(in: .whitespaces)

        if let match = text.firstMatch(of: #/^(?:書名|タイトル|資料名)\s*[:：]\s*(.+)$/#) {
            return String(match.1)
        }
        if date(in: text, today: today) != nil { return nil }
        if skipWords.contains(where: { text.localizedCaseInsensitiveContains($0) }) { return nil }
        if text.hasSuffix("図書館") || text.hasSuffix("図書室") || text.hasSuffix("様") { return nil }
        if text.firstMatch(of: #/^[計全]?\s*\d+\s*冊/#) != nil { return nil }

        if let match = text.firstMatch(of: #/^(?:\(?\d{1,2}[\).．、]|\d{1,2}\s+|[①-⑳・*＊■□●○◆◇▶>])\s*/#) {
            text = String(text[match.range.upperBound...])
        }
        // 「1Q84」のような題名は残し、番号や時刻だけの行は捨てる
        let hasLetter = text.contains(where: \.isLetter)
        return hasLetter && text.filter({ $0.isLetter || $0.isNumber }).count >= 2 ? text : nil
    }
}
