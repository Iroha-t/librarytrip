import CryptoKit
import Foundation

extension UUID {
    /// 同じ文字列からは、いつも同じ id を作る。どの画面で読み込んでも、同じ図書館が同じ id になるようにする。
    static func stable(from key: String) -> UUID {
        let digest = Insecure.MD5.hash(data: Data(key.utf8))
        let hex = digest.map { String(format: "%02x", $0) }.joined()
        let uuidString =
            "\(hex.prefix(8))-\(hex.dropFirst(8).prefix(4))-\(hex.dropFirst(12).prefix(4))-\(hex.dropFirst(16).prefix(4))-\(hex.dropFirst(20).prefix(12))"
        return UUID(uuidString: uuidString.uppercased()) ?? UUID()
    }
}
