import SwiftUI

/// 開館時間や休館日がアプリ内に無い図書館で、外の情報を開くための行。
struct OpeningHoursButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let isLoading: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .frame(width: 28)
                    .foregroundColor(.toshoGreen)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline.bold())
                        .foregroundColor(.toshoText)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.toshoSubtext)
                }
                Spacer()
                if isLoading {
                    ProgressView()
                } else {
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.toshoSubtext)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
    }
}

#Preview {
    VStack(spacing: 0) {
        OpeningHoursButton(icon: "clock", title: "開館時間を見る", subtitle: "調べています...", isLoading: true) {}
        Divider()
        OpeningHoursButton(icon: "calendar.badge.minus", title: "休館日を見る", subtitle: "公式サイトを開きます", isLoading: false) {}
    }
    .background(Color.toshoCard)
    .padding()
}
