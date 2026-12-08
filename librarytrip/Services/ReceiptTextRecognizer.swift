import CoreGraphics
import Foundation
import Vision

/// 写真の中の文字を、iPhoneの中だけで読み取る（写真はどこにも送らない）。
enum ReceiptTextRecognizer {
    static func lines(in images: [CGImage]) async throws -> [String] {
        var request = RecognizeTextRequest()
        request.recognitionLanguages = [Locale.Language(identifier: "ja-JP"), Locale.Language(identifier: "en-US")]
        request.recognitionLevel = .accurate

        var lines: [String] = []
        for image in images {
            let observations = try await request.perform(on: image)
            lines += observations.compactMap { $0.topCandidates(1).first?.string }
        }
        return lines
    }
}
