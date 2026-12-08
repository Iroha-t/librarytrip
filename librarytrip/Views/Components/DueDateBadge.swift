import SwiftUI

/// 返却期限まであと何日かを、色つきの小さなラベルで表示する。
struct DueDateBadge: View {
    let book: Book

    private var text: String {
        guard let days = book.daysUntilDue else { return "" }
        if days < 0 { return "返却期限超過" }
        if days == 0 { return "今日が返却期限" }
        return "返却まで\(days)日"
    }

    private var color: Color {
        if book.isOverdue { return .red }
        return (book.daysUntilDue ?? 0) <= 3 ? .orange : .toshoGreen
    }

    var body: some View {
        if book.daysUntilDue != nil {
            HStack(spacing: 4) {
                Image(systemName: book.isOverdue ? "exclamationmark.triangle.fill" : "clock")
                    .font(.caption2)
                Text(text)
                    .font(.caption)
            }
            .foregroundColor(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.12))
            .clipShape(Capsule())
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        DueDateBadge(book: Book(title: "本", author: "", returnDueDate: Date().addingTimeInterval(60 * 60 * 24 * 10)))
        DueDateBadge(book: Book(title: "本", author: "", returnDueDate: Date()))
        DueDateBadge(book: Book(title: "本", author: "", returnDueDate: Date().addingTimeInterval(-60 * 60 * 24 * 2)))
    }
    .padding()
}
