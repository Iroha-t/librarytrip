import SwiftUI
import VisionKit

/// 貸出レシートを撮って、借りた本をまとめて登録する画面。
struct ReceiptScanSheet: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = ReceiptScanViewModel()

    var body: some View {
        switch viewModel.phase {
        case .camera where VNDocumentCameraViewController.isSupported:
            DocumentCameraView(
                onScan: { images in Task { await viewModel.recognize(images) } },
                onCancel: { dismiss() },
                onFail: { viewModel.phase = .failed("カメラを使えませんでした。設定アプリでカメラを許可してください") }
            )
            .ignoresSafeArea()
        default:
            NavigationStack {
                content
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.toshoCream)
                    .navigationTitle("借りた本を登録")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button("キャンセル") { dismiss() }
                        }
                    }
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
        case .camera:
            Text("この端末ではカメラの読み取りを使えません")
                .foregroundColor(.toshoSubtext)
        case .recognizing:
            LoadingCard(message: "文字を読み取っています...")
                .padding(20)
        case .failed(let message):
            ErrorCard(message: message) { viewModel.phase = .camera }
                .padding(20)
        case .review:
            reviewForm
        }
    }

    private var reviewForm: some View {
        Form {
            Section {
                ForEach($viewModel.items) { $item in
                    HStack(spacing: 12) {
                        Button {
                            item.isSelected.toggle()
                        } label: {
                            Image(systemName: item.isSelected ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(item.isSelected ? .toshoRed : .toshoSubtext)
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel(item.isSelected ? "登録する" : "登録しない")
                        TextField("タイトル", text: $item.title, axis: .vertical)
                    }
                }
                Button("行を追加") { viewModel.addEmptyItem() }
            } header: {
                Text("読み取った本")
            } footer: {
                Text("本のタイトルではない行は、チェックを外してください。文字の間違いは直せます。")
            }

            Section {
                DatePicker("返却期限", selection: $viewModel.dueDate, displayedComponents: .date)
                    .environment(\.locale, Locale(identifier: "ja_JP"))
            } footer: {
                if !viewModel.foundDueDate {
                    Text("返却期限を読み取れなかったので、2週間後を入れています。確認してください。")
                }
            }

            BorrowedPlaceSection(place: $viewModel.borrowedPlace, candidates: appState.borrowedPlaceCandidates)

            Section {
                Button("\(viewModel.selectedTitles.count)冊を登録する") {
                    appState.books.append(contentsOf: viewModel.makeBooks())
                    dismiss()
                }
                .bold()
                .disabled(viewModel.selectedTitles.isEmpty)
            }
        }
        .scrollContentBackground(.hidden)
    }
}

#Preview {
    ReceiptScanSheet()
        .environmentObject(AppState())
}
