import SwiftUI

/// 確認してから、アカウントとすべての記録を削除するボタン。
struct DeleteAccountButton: View {
    let onDeleted: () -> Void

    @EnvironmentObject var appState: AppState
    @State private var viewModel = DeleteAccountViewModel()
    @State private var showConfirm = false

    var body: some View {
        Button(role: .destructive) {
            showConfirm = true
        } label: {
            HStack(spacing: 8) {
                if viewModel.isDeleting {
                    ProgressView()
                }
                Label("アカウントを削除", systemImage: "trash")
                    .font(.subheadline)
            }
            .foregroundColor(.red)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(Color.red.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .disabled(viewModel.isDeleting)
        .alert("アカウントを削除しますか？", isPresented: $showConfirm) {
            Button("削除する", role: .destructive) {
                Task {
                    if await viewModel.delete(appState: appState) {
                        onDeleted()
                    }
                }
            }
            Button("キャンセル", role: .cancel) {}
        } message: {
            Text("訪問記録、レビュー、保存した図書館、本の記録、プロフィールがすべて消えます。元に戻せません。")
        }
        .alert(
            viewModel.errorMessage ?? "",
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) {}
        }
    }
}

#Preview {
    DeleteAccountButton {}
        .environmentObject(AppState())
        .padding()
}
