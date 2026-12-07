import SwiftUI

/// ブロックした投稿者を確認して、解除できる画面。
struct BlockedAuthorsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = BlockedAuthorsViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.authors.isEmpty {
                    emptyView
                } else {
                    authorList
                }
            }
            .background(Color.toshoCream)
            .navigationTitle("ブロックした投稿者")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("閉じる") { dismiss() }
                        .foregroundColor(.toshoRed)
                }
            }
        }
        .onAppear { viewModel.load() }
    }

    private var emptyView: some View {
        VStack(spacing: 10) {
            Image(systemName: "hand.raised")
                .font(.system(size: 34))
                .foregroundColor(.toshoSubtext.opacity(0.4))
            Text("ブロックしている投稿者はいません")
                .font(.subheadline)
                .foregroundColor(.toshoSubtext)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var authorList: some View {
        List(viewModel.authors) { author in
            row(author)
                .listRowBackground(Color.toshoCard)
        }
        .scrollContentBackground(.hidden)
    }

    private func row(_ author: BlockedAuthor) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(author.memo)
                    .font(.subheadline)
                    .foregroundColor(.toshoText)
                    .lineLimit(2)
                Text("\(author.blockedAt.formatted(date: .numeric, time: .omitted)) にブロック")
                    .font(.caption)
                    .foregroundColor(.toshoSubtext)
            }
            Spacer()
            Button("解除") { viewModel.unblock(author) }
                .font(.subheadline.bold())
                .foregroundColor(.toshoRed)
                .buttonStyle(.borderless)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    BlockedAuthorsView()
}
