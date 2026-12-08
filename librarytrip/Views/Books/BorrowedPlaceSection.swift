import SwiftUI

/// 本を借りた場所を、候補から選ぶか自分で入力する欄。Form の中で使う。
struct BorrowedPlaceSection: View {
    @Binding var place: String
    let candidates: [String]

    var body: some View {
        Section {
            TextField("例：武蔵野市", text: $place)

            if !candidates.isEmpty {
                FlowLayout(spacing: 8) {
                    ForEach(candidates, id: \.self) { candidate in
                        chip(candidate)
                    }
                }
                .padding(.vertical, 4)
            }
        } header: {
            Text("借りた場所")
        }
    }

    /// 候補1つ分のボタン。選んでいる候補をもう一度押すと、選択をやめる。
    private func chip(_ candidate: String) -> some View {
        let isSelected = place == candidate
        return Button {
            place = isSelected ? "" : candidate
        } label: {
            Text(candidate)
                .font(.subheadline)
                .foregroundColor(isSelected ? .white : .toshoBrown)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(isSelected ? Color.toshoBrown : Color.toshoBrown.opacity(0.12))
                .clipShape(Capsule())
        }
        .buttonStyle(.borderless)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    @Previewable @State var place = "武蔵野市"
    Form {
        BorrowedPlaceSection(place: $place, candidates: ["武蔵野市", "三鷹市", "杉並区"])
    }
}
