import SwiftUI

/// ホーム画面に出す、借りている本の一覧カード。
struct HomeBorrowedBooksList: View {
    let books: [Book]
    let onSelect: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach(books) { book in
                Button(action: onSelect) {
                    row(book)
                }
                .buttonStyle(.plain)

                if book.id != books.last?.id {
                    Divider().padding(.leading, 72)
                }
            }
        }
        .background(Color.toshoCard)
        .clipShape(RoundedRectangle(cornerRadius: ToshoTheme.cornerRadius, style: .continuous))
        .shadow(color: .black.opacity(ToshoTheme.shadowOpacity), radius: ToshoTheme.shadowRadius, y: 3)
    }

    /// 本1冊分の行。
    private func row(_ book: Book) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.toshoBrown.opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: "book.closed.fill")
                    .font(.system(size: 18))
                    .foregroundColor(.toshoBrown)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(book.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.toshoText)
                    .lineLimit(2)
                if let place = book.borrowedPlace {
                    Text(place)
                        .font(.system(size: 11))
                        .foregroundColor(.toshoSubtext)
                }
            }

            Spacer(minLength: 8)

            DueDateBadge(book: book)
                .fixedSize()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
    }
}

#Preview {
    HomeBorrowedBooksList(
        books: [
            Book(title: "銀河鉄道の夜", author: "", borrowedPlace: "武蔵野市", returnDueDate: Date().addingTimeInterval(60 * 60 * 24 * 2), status: .borrowed),
            Book(title: "坊っちゃん", author: "", returnDueDate: Date().addingTimeInterval(60 * 60 * 24 * 12), status: .borrowed)
        ],
        onSelect: {}
    )
    .padding()
    .background(Color.toshoCream)
}
