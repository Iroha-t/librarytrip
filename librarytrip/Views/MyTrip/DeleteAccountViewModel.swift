import Foundation

/// アカウント削除の進み具合と、失敗したときのメッセージを管理する。
@MainActor
@Observable
final class DeleteAccountViewModel {
    private(set) var isDeleting = false
    var errorMessage: String?

    /// 削除を実行して、成功したら true を返す。
    func delete(appState: AppState) async -> Bool {
        isDeleting = true
        defer { isDeleting = false }
        do {
            try await appState.deleteAccount()
            return true
        } catch {
            print("[DeleteAccount] ❌ \(error)")
            errorMessage = "削除できませんでした。通信の状態を確認して、もう一度試してください"
            return false
        }
    }
}
