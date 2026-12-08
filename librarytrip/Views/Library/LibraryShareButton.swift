import SwiftUI

/// 図書館の名前・住所・公式サイトを、他のアプリに送るボタン。
struct LibraryShareButton: View {
    let library: Library

    private var message: String {
        [library.name, library.address, library.urlPC]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
            .joined(separator: "\n")
    }

    var body: some View {
        ShareLink(item: message) {
            Image(systemName: "square.and.arrow.up")
                .foregroundColor(.toshoRed)
        }
    }
}

#Preview {
    LibraryShareButton(library: Library(
        name: "武蔵野市立吉祥寺図書館",
        prefecture: "東京都",
        city: "武蔵野市",
        address: "東京都武蔵野市吉祥寺本町1-21-13",
        latitude: 35.705,
        longitude: 139.578,
        openingHours: "要確認",
        closedDays: "要確認",
        collectionCount: 0,
        urlPC: "https://www.library.musashino.tokyo.jp"
    ))
}
