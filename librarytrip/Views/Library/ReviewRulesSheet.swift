import SwiftUI

/// レビューを初めて公開する前に、利用ルールを読んで同意してもらう画面。
struct ReviewRulesSheet: View {
    let onAgree: () -> Void
    @Environment(\.dismiss) private var dismiss

    private let rules = [
        "人を傷つける言葉や、差別する言葉を書かない",
        "性的な内容や、暴力的な内容を書かない",
        "名前・住所・電話番号などの個人情報を書かない",
        "宣伝や、図書館に関係のない内容を書かない"
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("公開したレビューは、他の人も読みます。次のルールを守ってください。")
                        .font(.subheadline)
                        .foregroundColor(.toshoText)

                    ForEach(rules, id: \.self) { rule in
                        Label(rule, systemImage: "checkmark.circle.fill")
                            .font(.subheadline)
                            .foregroundColor(.toshoText)
                    }

                    Text("ルールに違反する投稿や、通報された投稿は、削除することがあります。")
                        .font(.caption)
                        .foregroundColor(.toshoSubtext)

                    Text("お問い合わせ：\(AppContact.email)")
                        .font(.caption)
                        .foregroundColor(.toshoSubtext)
                        .textSelection(.enabled)

                    Button {
                        onAgree()
                        dismiss()
                    } label: {
                        Text("同意して公開する")
                            .font(.subheadline.bold())
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(Color.toshoRed)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.top, 8)
                }
                .padding(20)
            }
            .background(Color.toshoCream)
            .navigationTitle("利用ルール")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("キャンセル") { dismiss() }
                        .foregroundColor(.toshoSubtext)
                }
            }
        }
    }
}

#Preview {
    ReviewRulesSheet {}
}
