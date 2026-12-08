import Foundation
import SwiftData

/// 本の記録1冊分の保存用データ。
@Model
final class BookRecord {
    var bookId: UUID
    var order: Int
    var title: String
    var author: String
    var isbn: String?
    var coverImageURL: String?
    var genre: String
    var borrowedFrom: UUID?
    var borrowedPlace: String?
    var borrowDate: Date?
    var returnDueDate: Date?
    var returnedDate: Date?
    var status: String
    var rating: Int?
    var memo: String
    var isPersonal: Bool

    init(book: Book, order: Int) {
        bookId = book.id
        self.order = order
        title = book.title
        author = book.author
        isbn = book.isbn
        coverImageURL = book.coverImageURL
        genre = book.genre.rawValue
        borrowedFrom = book.borrowedFrom
        borrowedPlace = book.borrowedPlace
        borrowDate = book.borrowDate
        returnDueDate = book.returnDueDate
        returnedDate = book.returnedDate
        status = book.status.rawValue
        rating = book.rating
        memo = book.memo
        isPersonal = book.isPersonal
    }

    /// 画面で使う形に戻す。
    var book: Book {
        Book(
            id: bookId,
            title: title,
            author: author,
            isbn: isbn,
            coverImageURL: coverImageURL,
            genre: BookGenre(rawValue: genre) ?? .other,
            borrowedFrom: borrowedFrom,
            borrowedPlace: borrowedPlace,
            borrowDate: borrowDate,
            returnDueDate: returnDueDate,
            returnedDate: returnedDate,
            status: BookStatus(rawValue: status) ?? .borrowed,
            rating: rating,
            memo: memo,
            isPersonal: isPersonal
        )
    }
}

/// 本の記録を、スマホ本体（SwiftData）に保存・読み込みする。
@MainActor
enum BookStore {
    private static let container = try? ModelContainer(for: BookRecord.self)

    /// 保存されている本を、登録した順で読み込む。
    static func load() -> [Book] {
        guard let context = container?.mainContext else { return [] }
        let descriptor = FetchDescriptor<BookRecord>(sortBy: [SortDescriptor(\.order)])
        return ((try? context.fetch(descriptor)) ?? []).map(\.book)
    }

    /// 今の一覧で、保存内容を置き換える。
    static func save(_ books: [Book]) {
        guard let context = container?.mainContext else { return }
        do {
            for record in try context.fetch(FetchDescriptor<BookRecord>()) {
                context.delete(record)
            }
            for (index, book) in books.enumerated() {
                context.insert(BookRecord(book: book, order: index))
            }
            try context.save()
        } catch {
            print("[BookStore] ❌ save: \(error)")
        }
    }
}
