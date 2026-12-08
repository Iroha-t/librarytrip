import Foundation
import UserNotifications

/// 返却期限の前の日に送る通知1件分。
struct ReturnReminderPlan {
    let identifier: String
    let fireDate: DateComponents
    let body: String
}

/// 借りている本の返却期限を、前の日にスマホの通知で知らせる。
@MainActor
enum ReturnReminder {
    /// 通知する時刻（前の日の朝9時）。
    private static let hour = 9
    private static let prefix = "return-"
    private static var lastUpdate: Task<Void, Never>?

    /// 今の本の一覧に合わせて、通知の予約を作り直す。
    static func update(for books: [Book]) {
        let previous = lastUpdate
        let plans = plans(for: books)
        lastUpdate = Task {
            await previous?.value
            await replace(with: plans)
        }
    }

    /// 返却日ごとに1件ずつ、これから送る通知を組み立てる。
    static func plans(for books: [Book], now: Date = Date(), calendar: Calendar = .current) -> [ReturnReminderPlan] {
        var titlesByDay: [Date: [String]] = [:]
        for book in books where book.returnedDate == nil && (book.status == .borrowed || book.status == .reading) {
            guard let due = book.returnDueDate else { continue }
            titlesByDay[calendar.startOfDay(for: due), default: []].append(book.title)
        }

        return titlesByDay.keys.sorted().compactMap { day in
            guard let titles = titlesByDay[day], let first = titles.first,
                  let dayBefore = calendar.date(byAdding: .day, value: -1, to: day),
                  let fire = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: dayBefore),
                  fire > now else { return nil }
            let body = titles.count == 1
                ? "「\(first)」の返却期限は明日です"
                : "明日が返却期限の本が\(titles.count)冊あります（「\(first)」など）"
            return ReturnReminderPlan(
                identifier: prefix + String(Int(day.timeIntervalSince1970)),
                fireDate: calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fire),
                body: body
            )
        }
    }

    /// 前の予約を消して、新しく予約する。許可がまだなら、ここで聞く。
    private static func replace(with plans: [ReturnReminderPlan]) async {
        let center = UNUserNotificationCenter.current()
        let old = await center.pendingNotificationRequests()
            .map(\.identifier)
            .filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: old)

        guard !plans.isEmpty,
              (try? await center.requestAuthorization(options: [.alert, .sound])) == true else { return }

        for plan in plans {
            let content = UNMutableNotificationContent()
            content.title = "もうすぐ返却期限です"
            content.body = plan.body
            content.sound = .default
            let trigger = UNCalendarNotificationTrigger(dateMatching: plan.fireDate, repeats: false)
            do {
                try await center.add(UNNotificationRequest(identifier: plan.identifier, content: content, trigger: trigger))
            } catch {
                print("[ReturnReminder] ❌ add: \(error)")
            }
        }
    }
}
