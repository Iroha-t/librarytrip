import SwiftUI
import PhotosUI

struct MyPageView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @AppStorage("username") private var username = ""

    @State private var showMyTrip = false
    @State private var showBookRecords = false
    @State private var showBlockedAuthors = false
    @State private var showEditNickname = false
    @State private var nicknameInput = ""
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var avatarImage: UIImage?

    private var readCount: Int {
        appState.books.filter { $0.status == .read }.count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    profileHeader
                        .padding(.top, 16)

                    statsRow
                        .padding(.horizontal, 20)

                    menuSection
                        .padding(.horizontal, 20)

                    DeleteAccountButton { dismiss() }
                        .padding(.horizontal, 20)

                    Spacer().frame(height: 40)
                }
            }
            .background(Color.toshoCream)
            .navigationTitle("マイページ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("閉じる") { dismiss() }
                        .foregroundColor(.toshoRed)
                }
            }
        }
        .sheet(isPresented: $showMyTrip) {
            MyTripView()
                .environmentObject(appState)
        }
        .sheet(isPresented: $showBlockedAuthors) {
            BlockedAuthorsView()
        }
        .sheet(isPresented: $showBookRecords) {
            BookRecordsView()
                .environmentObject(appState)
        }
    }

    // MARK: - Profile Header

    private var profileHeader: some View {
        VStack(spacing: 10) {
            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                ZStack(alignment: .bottomTrailing) {
                    if let image = avatarImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 76, height: 76)
                            .clipShape(Circle())
                    } else {
                        Circle()
                            .fill(Color.toshoRed.opacity(0.10))
                            .frame(width: 76, height: 76)
                            .overlay(
                                Image(systemName: "person.fill")
                                    .font(.system(size: 32))
                                    .foregroundColor(.toshoRed)
                            )
                    }
                    // カメラバッジ
                    Image(systemName: "camera.fill")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 24, height: 24)
                        .background(Color.toshoRed)
                        .clipShape(Circle())
                        .shadow(radius: 2)
                }
            }
            HStack(spacing: 6) {
                Text("\(username)さん")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.toshoText)
                Button {
                    nicknameInput = username
                    showEditNickname = true
                } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 13))
                        .foregroundColor(.toshoSubtext)
                }
            }
            Text("図書館をめぐって、本と出会おう")
                .font(.system(size: 12))
                .foregroundColor(.toshoSubtext)
        }
        .onChange(of: selectedPhotoItem) { _, newItem in
            Task {
                guard let data = try? await newItem?.loadTransferable(type: Data.self),
                      let original = UIImage(data: data) else { return }
                avatarImage = AvatarStore.save(original)
            }
        }
        .onAppear {
            avatarImage = AvatarStore.load()
        }
        .alert("ニックネームを変更", isPresented: $showEditNickname) {
            TextField("ニックネーム", text: $nicknameInput)
            Button("キャンセル", role: .cancel) {}
            Button("保存") {
                let trimmed = nicknameInput.trimmingCharacters(in: .whitespaces)
                if !trimmed.isEmpty { username = trimmed }
            }
        } message: {
            Text("新しいニックネームを入力してください")
        }
    }

    // MARK: - Stats Row

    private var statsRow: some View {
        HStack(spacing: 0) {
            statItem(value: "\(appState.visitedLibraryIds.count)", label: "訪問")
            divider
            statItem(value: "\(appState.wishlistLibraryIds.count)", label: "保存")
            divider
            statItem(value: "\(readCount)", label: "読了本")
        }
        .padding(.vertical, 16)
        .background(Color.toshoCard)
        .clipShape(RoundedRectangle(cornerRadius: ToshoTheme.cornerRadius, style: .continuous))
        .shadow(color: .black.opacity(ToshoTheme.shadowOpacity), radius: ToshoTheme.shadowRadius, y: 3)
    }

    private var divider: some View {
        Rectangle()
            .fill(Color.toshoSubtext.opacity(0.15))
            .frame(width: 1, height: 36)
    }

    private func statItem(value: String, label: String) -> some View {
        VStack(spacing: 5) {
            Text(value)
                .font(.system(size: 24, weight: .black))
                .foregroundColor(.toshoRed)
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.toshoSubtext)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Menu Section

    private var menuSection: some View {
        VStack(spacing: 0) {
            menuRow(
                icon: "checkmark.seal.fill",
                label: "訪問記録",
                description: "訪問した図書館とレビューを見る"
            ) {
                showMyTrip = true
            }
            Divider().padding(.leading, 60)
            menuRow(
                icon: "books.vertical.fill",
                label: "本の記録",
                description: "読んでいる本・読んだ本を管理する"
            ) {
                showBookRecords = true
            }
            Divider().padding(.leading, 60)
            menuRow(
                icon: "hand.raised.fill",
                label: "ブロックした投稿者",
                description: "ブロックの確認と解除"
            ) {
                showBlockedAuthors = true
            }
            Divider().padding(.leading, 60)
            menuRow(
                icon: "envelope.fill",
                label: "お問い合わせ",
                description: AppContact.email
            ) {
                if let url = AppContact.mailURL {
                    openURL(url)
                }
            }
        }
        .background(Color.toshoCard)
        .clipShape(RoundedRectangle(cornerRadius: ToshoTheme.cornerRadius, style: .continuous))
        .shadow(color: .black.opacity(ToshoTheme.shadowOpacity), radius: ToshoTheme.shadowRadius, y: 3)
    }

    private func menuRow(icon: String, label: String, description: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(Color.toshoRed.opacity(0.10))
                        .frame(width: 36, height: 36)
                    Image(systemName: icon)
                        .font(.system(size: 14))
                        .foregroundColor(.toshoRed)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.toshoText)
                    Text(description)
                        .font(.system(size: 11))
                        .foregroundColor(.toshoSubtext)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(.toshoSubtext)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
    }
}

#Preview {
    MyPageView()
        .environmentObject(AppState())
}
