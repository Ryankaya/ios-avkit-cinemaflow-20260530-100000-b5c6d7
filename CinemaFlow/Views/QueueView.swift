import SwiftUI

struct QueueView: View {
    @EnvironmentObject private var playerVM: PlayerViewModel
    @EnvironmentObject private var queueVM: QueueViewModel
    @EnvironmentObject private var libraryVM: LibraryViewModel

    var body: some View {
        NavigationStack {
            Group {
                if queueVM.queue.isEmpty {
                    emptyQueueView
                } else {
                    queueList
                }
            }
            .navigationTitle("Queue")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    if !queueVM.queue.isEmpty {
                        Button { queueVM.shuffle() } label: {
                            Image(systemName: "shuffle")
                        }
                        Button(role: .destructive) { queueVM.clear() } label: {
                            Image(systemName: "trash")
                        }
                    }
                }
            }
        }
    }

    // MARK: - Queue List

    private var queueList: some View {
        List {
            if let current = queueVM.currentItem {
                Section("Now Playing") {
                    queueRow(video: current, isCurrent: true)
                }
            }

            if !queueVM.nextItems.isEmpty {
                Section("Up Next") {
                    ForEach(Array(queueVM.nextItems.enumerated()), id: \.element.id) { _, video in
                        queueRow(video: video, isCurrent: false)
                    }
                    .onDelete { offsets in
                        let adjustedOffsets = IndexSet(
                            offsets.map { $0 + queueVM.currentIndex + 1 }
                        )
                        queueVM.remove(at: adjustedOffsets)
                    }
                    .onMove { from, to in
                        queueVM.move(from: from, to: to)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .environment(\.editMode, .constant(.active))
    }

    private func queueRow(video: VideoItem, isCurrent: Bool) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(hex: video.accentHex).opacity(0.3))
                    .frame(width: 52, height: 36)

                if let thumb = libraryVM.thumbnails[video.id] {
                    Image(uiImage: thumb)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 52, height: 36)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                } else {
                    Image(systemName: "play.fill")
                        .font(.caption)
                        .foregroundStyle(Color(hex: video.accentHex))
                }

                if isCurrent && playerVM.isPlaying {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.black.opacity(0.4))
                        .frame(width: 52, height: 36)
                    HStack(spacing: 2) {
                        ForEach(0 ..< 3) { i in
                            RoundedRectangle(cornerRadius: 1)
                                .fill(.white)
                                .frame(width: 3, height: CGFloat(6 + i * 3))
                        }
                    }
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(video.title)
                    .font(.subheadline)
                    .lineLimit(1)
                    .foregroundStyle(isCurrent ? Color.accentColor : .primary)
                    .fontWeight(isCurrent ? .semibold : .regular)
                Text(video.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            if isCurrent {
                Image(systemName: playerVM.isPlaying ? "speaker.wave.2.fill" : "pause.fill")
                    .font(.caption)
                    .foregroundStyle(Color.accentColor)
            }
        }
        .onTapGesture {
            if !isCurrent {
                queueVM.play(video: video)
                playerVM.play(video: video)
                libraryVM.recordPlayed(video: video)
            }
        }
        .onAppear { libraryVM.loadThumbnail(for: video) }
    }

    // MARK: - Empty State

    private var emptyQueueView: some View {
        VStack(spacing: 20) {
            Image(systemName: "list.bullet.rectangle")
                .font(.system(size: 56, weight: .ultraLight))
                .foregroundStyle(.secondary)

            Text("Your queue is empty")
                .font(.title3)
                .foregroundStyle(.secondary)

            Text("Add videos from the Library to start watching")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
