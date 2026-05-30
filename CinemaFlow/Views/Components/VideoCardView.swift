import SwiftUI

struct VideoCardView: View {
    let video: VideoItem
    let thumbnail: UIImage?
    let isPlaying: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            thumbnailSection
            infoSection
        }
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(isPlaying ? accentColor.opacity(0.8) : Color.clear, lineWidth: 2)
        )
        .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 3)
    }

    private var thumbnailSection: some View {
        ZStack {
            if let img = thumbnail {
                Image(uiImage: img)
                    .resizable()
                    .aspectRatio(16 / 9, contentMode: .fill)
            } else {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [accentColor.opacity(0.6), accentColor.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .aspectRatio(16 / 9, contentMode: .fit)
                Image(systemName: "play.rectangle.fill")
                    .font(.system(size: 32, weight: .light))
                    .foregroundStyle(.white.opacity(0.6))
            }

            if isPlaying {
                Color.black.opacity(0.35)
                HStack(spacing: 4) {
                    ForEach(0 ..< 3) { i in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(accentColor)
                            .frame(width: 4, height: CGFloat(10 + i * 6))
                            .animation(.easeInOut(duration: 0.5).repeatForever().delay(Double(i) * 0.15), value: isPlaying)
                    }
                }
            }

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Text(formattedDuration)
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(.black.opacity(0.6))
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                        .padding(8)
                }
            }
        }
        .clipped()
    }

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(video.title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(2)
                .foregroundStyle(.primary)

            Text(video.subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            HStack(spacing: 6) {
                Label(video.category.rawValue, systemImage: video.category.systemImage)
                    .font(.caption2)
                    .foregroundStyle(accentColor)
                Spacer()
                if !video.chapters.isEmpty {
                    Label("\(video.chapters.count)", systemImage: "list.bullet.below.rectangle")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
    }

    private var formattedDuration: String {
        let t = Int(video.estimatedDuration)
        let h = t / 3600
        let m = (t % 3600) / 60
        let s = t % 60
        if h > 0 { return String(format: "%d:%02d:%02d", h, m, s) }
        return String(format: "%d:%02d", m, s)
    }

    private var accentColor: Color {
        Color(hex: video.accentHex)
    }
}

// MARK: - Hex Color

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted))
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xff) / 255
        let g = Double((rgb >>  8) & 0xff) / 255
        let b = Double( rgb        & 0xff) / 255
        self.init(red: r, green: g, blue: b)
    }
}
