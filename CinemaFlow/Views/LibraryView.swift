import SwiftUI

struct LibraryView: View {
    @EnvironmentObject private var playerVM: PlayerViewModel
    @EnvironmentObject private var libraryVM: LibraryViewModel
    @EnvironmentObject private var queueVM: QueueViewModel

    @State private var selectedVideo: VideoItem?

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 24) {
                    if !libraryVM.recentlyPlayed.isEmpty {
                        recentSection
                    }
                    categoryFilterBar
                    videoGrid
                }
                .padding(.vertical)
            }
            .navigationTitle("CinemaFlow")
            .searchable(text: $libraryVM.searchQuery, prompt: "Search videos…")
            .sheet(item: $selectedVideo) { video in
                VideoDetailSheet(video: video)
                    .environmentObject(playerVM)
                    .environmentObject(queueVM)
                    .environmentObject(libraryVM)
            }
        }
    }

    // MARK: - Sections

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Recently Played")
                .font(.title3.weight(.semibold))
                .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(libraryVM.recentlyPlayed) { video in
                        Button { selectedVideo = video } label: {
                            VideoCardView(
                                video: video,
                                thumbnail: libraryVM.thumbnails[video.id],
                                isPlaying: playerVM.currentVideo?.id == video.id && playerVM.isPlaying
                            )
                            .frame(width: 220)
                        }
                        .buttonStyle(.plain)
                        .onAppear { libraryVM.loadThumbnail(for: video) }
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    private var categoryFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                CategoryChip(title: "All", icon: "square.grid.2x2", isSelected: libraryVM.selectedCategory == nil) {
                    libraryVM.selectedCategory = nil
                }
                ForEach(VideoItem.Category.allCases) { cat in
                    CategoryChip(title: cat.rawValue, icon: cat.systemImage, isSelected: libraryVM.selectedCategory == cat) {
                        libraryVM.selectedCategory = libraryVM.selectedCategory == cat ? nil : cat
                    }
                }
            }
            .padding(.horizontal)
        }
    }

    private var videoGrid: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 160), spacing: 12)],
            spacing: 12
        ) {
            ForEach(libraryVM.filteredCatalog) { video in
                Button { selectedVideo = video } label: {
                    VideoCardView(
                        video: video,
                        thumbnail: libraryVM.thumbnails[video.id],
                        isPlaying: playerVM.currentVideo?.id == video.id && playerVM.isPlaying
                    )
                }
                .buttonStyle(.plain)
                .onAppear { libraryVM.loadThumbnail(for: video) }
            }
        }
        .padding(.horizontal)
    }
}

// MARK: - CategoryChip

struct CategoryChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.subheadline.weight(isSelected ? .semibold : .regular))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isSelected ? Color.accentColor : Color(.systemGray5))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.25), value: isSelected)
    }
}

// MARK: - VideoDetailSheet

struct VideoDetailSheet: View {
    let video: VideoItem
    @EnvironmentObject private var playerVM: PlayerViewModel
    @EnvironmentObject private var queueVM: QueueViewModel
    @EnvironmentObject private var libraryVM: LibraryViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    thumbnailHeader
                    actionButtons
                    infoSection
                    if !video.chapters.isEmpty {
                        ChapterListView(
                            chapters: video.chapters,
                            currentIndex: playerVM.currentVideo?.id == video.id ? playerVM.currentChapterIndex : 0
                        ) { chapter in
                            if playerVM.currentVideo?.id == video.id {
                                playerVM.seekToChapter(chapter)
                                dismiss()
                            } else {
                                play()
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                    playerVM.seekToChapter(chapter)
                                }
                                dismiss()
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.bottom, 40)
            }
            .navigationTitle(video.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var thumbnailHeader: some View {
        ZStack {
            if let thumb = libraryVM.thumbnails[video.id] {
                Image(uiImage: thumb)
                    .resizable()
                    .aspectRatio(16 / 9, contentMode: .fill)
                    .frame(maxWidth: .infinity)
                    .clipped()
            } else {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: video.accentHex), Color(hex: video.accentHex).opacity(0.4)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .aspectRatio(16 / 9, contentMode: .fit)
                    .frame(maxWidth: .infinity)
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 56, weight: .light))
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
    }

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button {
                play()
                dismiss()
            } label: {
                Label("Play", systemImage: "play.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            Button {
                queueVM.enqueue(video)
            } label: {
                Image(systemName: queueVM.queue.contains(video) ? "text.badge.checkmark" : "text.badge.plus")
                    .font(.title3)
            }
            .buttonStyle(.bordered)
            .controlSize(.large)

            Button {
                queueVM.playNext(video: video)
            } label: {
                Image(systemName: "text.line.first.and.arrowtriangle.forward")
                    .font(.title3)
            }
            .buttonStyle(.bordered)
            .controlSize(.large)
        }
        .padding(.horizontal)
    }

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(video.subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 16) {
                Label(video.category.rawValue, systemImage: video.category.systemImage)
                Label(formatDuration(video.estimatedDuration), systemImage: "clock")
                Label("\(video.chapters.count) chapters", systemImage: "list.bullet")
            }
            .font(.caption)
            .foregroundStyle(Color(hex: video.accentHex))

            if !video.tags.isEmpty {
                FlowTagView(tags: video.tags)
            }
        }
        .padding(.horizontal)
    }

    private func play() {
        playerVM.play(video: video)
        libraryVM.recordPlayed(video: video)
        queueVM.play(video: video)
    }

    private func formatDuration(_ s: Double) -> String {
        let t = Int(s)
        let m = t / 60
        let sec = t % 60
        return String(format: "%d:%02d", m, sec)
    }
}

// MARK: - FlowTagView

struct FlowTagView: View {
    let tags: [String]

    var body: some View {
        var width: CGFloat = 0
        var height: CGFloat = 0
        return GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                ForEach(tags, id: \.self) { tag in
                    Text(tag)
                        .font(.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color(.systemGray5))
                        .clipShape(Capsule())
                        .alignmentGuide(.leading) { d in
                            if width + d.width > geo.size.width {
                                width = 0
                                height -= d.height + 6
                            }
                            let result = width
                            if tag == tags.last { width = 0 } else { width += d.width + 6 }
                            return result
                        }
                        .alignmentGuide(.top) { _ in height }
                }
            }
        }
        .frame(height: 60)
    }
}
