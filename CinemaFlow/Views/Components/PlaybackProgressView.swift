import SwiftUI

struct PlaybackProgressView: View {
    let current: Double
    let duration: Double
    let buffered: Double
    let chapters: [Chapter]
    let onSeek: (Double) -> Void

    @State private var isDragging = false
    @State private var dragValue: Double = 0

    private var displayTime: Double { isDragging ? dragValue : current }
    private var progress: Double { duration > 0 ? displayTime / duration : 0 }
    private var bufferedProgress: Double { duration > 0 ? buffered / duration : 0 }

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Track background
                    Capsule()
                        .fill(Color.white.opacity(0.2))
                        .frame(height: isDragging ? 6 : 3)

                    // Buffered
                    Capsule()
                        .fill(Color.white.opacity(0.35))
                        .frame(width: geo.size.width * bufferedProgress, height: isDragging ? 6 : 3)

                    // Played
                    Capsule()
                        .fill(Color.white)
                        .frame(width: geo.size.width * progress, height: isDragging ? 6 : 3)

                    // Chapter markers
                    ForEach(chapters.dropFirst()) { ch in
                        let x = geo.size.width * (ch.startTime / max(duration, 1))
                        Rectangle()
                            .fill(Color.white.opacity(0.5))
                            .frame(width: 2, height: isDragging ? 10 : 6)
                            .offset(x: x - 1)
                    }

                    // Thumb
                    Circle()
                        .fill(Color.white)
                        .frame(width: isDragging ? 18 : 12, height: isDragging ? 18 : 12)
                        .offset(x: geo.size.width * progress - (isDragging ? 9 : 6))
                        .shadow(color: .black.opacity(0.3), radius: 2)
                }
                .frame(height: 18)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            isDragging = true
                            let ratio = max(0, min(1, value.location.x / geo.size.width))
                            dragValue = ratio * duration
                        }
                        .onEnded { _ in
                            onSeek(dragValue)
                            isDragging = false
                        }
                )
            }
            .frame(height: 18)
            .animation(.spring(response: 0.2), value: isDragging)

            HStack {
                Text(formatTime(displayTime))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.white.opacity(0.8))
                Spacer()
                Text(formatTime(duration))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.white.opacity(0.5))
            }
        }
    }

    private func formatTime(_ seconds: Double) -> String {
        let t = Int(max(0, seconds))
        let h = t / 3600
        let m = (t % 3600) / 60
        let s = t % 60
        if h > 0 { return String(format: "%d:%02d:%02d", h, m, s) }
        return String(format: "%d:%02d", m, s)
    }
}
