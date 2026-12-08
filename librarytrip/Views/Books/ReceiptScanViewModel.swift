import CoreGraphics
import Foundation

/// レシート読み取りの流れ（撮影 → 読み取り → 確認）と、登録する本を管理する。
@MainActor
@Observable
final class ReceiptScanViewModel {
    /// 確認画面の1行分。
    struct Item: Identifiable {
        let id = UUID()
        var title: String
        var isSelected = true
    }

    enum Phase {
        case camera
        case recognizing
        case review
        case failed(String)
    }

    var phase: Phase = .camera
    var items: [Item] = []
    var dueDate = Date()
    var borrowedPlace = ""
    private(set) var foundDueDate = false

    /// 登録する対象（チェックがあって、タイトルが空でないもの）。
    var selectedTitles: [String] {
        items
            .filter(\.isSelected)
            .map { $0.title.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    /// 撮った写真から文字を読み取り、確認画面の内容を作る。
    func recognize(_ images: [CGImage]) async {
        phase = .recognizing
        do {
            let result = ReceiptParser.parse(try await ReceiptTextRecognizer.lines(in: images))
            items = result.titles.map { Item(title: $0) }
            if items.isEmpty { items = [Item(title: "")] }
            foundDueDate = result.dueDate != nil
            // 読み取れなかったときは、よくある貸出期間の2週間後を仮に入れる
            dueDate = result.dueDate ?? Calendar.current.date(byAdding: .day, value: 14, to: Date()) ?? Date()
            phase = .review
        } catch {
            print("[ReceiptScan] ❌ \(error)")
            phase = .failed("文字を読み取れませんでした。明るい場所で、もう一度撮ってください")
        }
    }

    /// 読み取れなかった本を手で書き足すための空の行を増やす。
    func addEmptyItem() {
        items.append(Item(title: ""))
    }

    /// 選んだタイトルを「借り中」の本にする。
    func makeBooks() -> [Book] {
        let place = borrowedPlace.trimmingCharacters(in: .whitespaces)
        return selectedTitles.map {
            Book(
                title: $0,
                author: "",
                borrowedPlace: place.isEmpty ? nil : place,
                borrowDate: Date(),
                returnDueDate: dueDate,
                status: .borrowed
            )
        }
    }
}
