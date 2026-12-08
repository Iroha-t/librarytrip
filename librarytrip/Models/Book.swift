import Foundation

struct Book: Identifiable {
    let id: UUID
    var title: String
    var author: String
    var isbn: String?
    var coverImageURL: String?
    var genre: BookGenre
    var borrowedFrom: UUID?
    var borrowedPlace: String?
    var borrowDate: Date?
    var returnDueDate: Date?
    var returnedDate: Date?
    var status: BookStatus
    var rating: Int?
    var memo: String
    var isPersonal: Bool

    init(
        id: UUID = UUID(),
        title: String,
        author: String,
        isbn: String? = nil,
        coverImageURL: String? = nil,
        genre: BookGenre = .other,
        borrowedFrom: UUID? = nil,
        borrowedPlace: String? = nil,
        borrowDate: Date? = nil,
        returnDueDate: Date? = nil,
        returnedDate: Date? = nil,
        status: BookStatus = .reading,
        rating: Int? = nil,
        memo: String = "",
        isPersonal: Bool = false
    ) {
        self.id = id
        self.title = title
        self.author = author
        self.isbn = isbn
        self.coverImageURL = coverImageURL
        self.genre = genre
        self.borrowedFrom = borrowedFrom
        self.borrowedPlace = borrowedPlace
        self.borrowDate = borrowDate
        self.returnDueDate = returnDueDate
        self.returnedDate = returnedDate
        self.status = status
        self.rating = rating
        self.memo = memo
        self.isPersonal = isPersonal
    }

    /// 返却期限の日を過ぎているか（期限の当日は含まない）。
    var isOverdue: Bool {
        guard let days = daysUntilDue else { return false }
        return days < 0
    }

    /// 今日から返却期限の日まで、時刻を気にせず日付だけで数えた日数。
    var daysUntilDue: Int? {
        guard let due = returnDueDate, returnedDate == nil else { return nil }
        let calendar = Calendar.current
        return calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: Date()),
            to: calendar.startOfDay(for: due)
        ).day
    }
}

enum BookStatus: String, CaseIterable {
    case reading = "読書中"
    case borrowed = "借り中"
    case returned = "返却済み"
    case read = "読了"
    case wantToRead = "読みたい"
}

enum BookGenre: String, CaseIterable {
    case novel = "小説"
    case manga = "漫画"
    case science = "科学・理工"
    case history = "歴史"
    case art = "芸術"
    case children = "絵本・児童書"
    case travel = "旅行"
    case business = "ビジネス"
    case selfHelp = "自己啓発"
    case photo = "写真集"
    case reference = "辞典・参考書"
    case other = "その他"

    var color: String {
        switch self {
        case .novel: return "genreNovel"
        case .manga: return "genreManga"
        case .science: return "genreScience"
        case .history: return "genreHistory"
        case .art: return "genreArt"
        case .children: return "genreChildren"
        case .travel: return "genreTravel"
        case .business: return "genreBusiness"
        case .selfHelp: return "genreSelf"
        case .photo: return "genrePhoto"
        case .reference: return "genreRef"
        case .other: return "genreOther"
        }
    }
}

