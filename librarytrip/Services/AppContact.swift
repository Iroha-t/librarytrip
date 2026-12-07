import Foundation

/// アプリの利用者が問い合わせに使う連絡先。
enum AppContact {
    static let email = "iroirot1616@icloud.com"

    /// メールアプリを開くためのURL。
    static var mailURL: URL? {
        URL(string: "mailto:\(email)")
    }
}
