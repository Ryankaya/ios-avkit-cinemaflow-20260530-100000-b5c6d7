import SwiftUI

struct ChapterListView: View {
    let chapters: [Chapter]
    let currentIndex: Int
    let onSelect: (Chapter) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Chapters")
                .font(.headline)
                .padding(.horizontal)
                .padding(.top, 16)
                .padding(.bottom, 8)

            ForEach(Array(chapters.enumerated()), id: \.element.id) { index, chapter in
                Button {
                    onSelect(chapter)
                } label: {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(index == currentIndex ? Color.accentColor : Color(.systemGray5))
                                .frame(width: 32, height: 32)
                            Text("\(index + 1)")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(index == currentIndex ? .white : .secondary)
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text(chapter.title)
                                .font(.subheadline)
                                .foregroundStyle(index == currentIndex ? .primary : .secondary)
                                .fontWeight(index == currentIndex ? .semibold : .regular)
                            Text(chapter.formattedTime)
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }

                        Spacer()

                        if index == currentIndex {
                            Image(systemName: "speaker.wave.2.fill")
                                .font(.caption)
                                .foregroundStyle(Color.accentColor)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                    .background(index == currentIndex ? Color.accentColor.opacity(0.08) : Color.clear)
                }
                .buttonStyle(.plain)

                if index < chapters.count - 1 {
                    Divider().padding(.leading, 56)
                }
            }
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
