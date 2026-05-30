import AVKit
import SwiftUI

struct PlayerView: View {
    @EnvironmentObject private var playerVM: PlayerViewModel
    @EnvironmentObject private var libraryVM: LibraryViewModel

    @State private var showTrackPicker = false
    @State private var showChapters = false
    @State private var controlsVisible = true
    @State private var controlsTimer: Task<Void, Never>?

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                ZStack(alignment: .bottom) {
                    Color.black.ignoresSafeArea()

                    if playerVM.currentVideo != nil {
                        AVPlayerViewControllerRepresentable(playerViewModel: playerVM)
                            .ignoresSafeArea()
                    } else {
                        emptyState(geo: geo)
                    }
                }
            }
            .navigationTitle("Now Playing")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.black, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    AirPlayButton(tintColor: .white)
                        .frame(width: 36, height: 36)

                    if playerVM.isPiPPossible {
                        Button {
                            playerVM.togglePiP()
                        } label: {
                            Image(systemName: playerVM.isPiPActive
                                  ? "pip.exit"
                                  : "pip.enter")
                                .foregroundStyle(.white)
                        }
                    }

                    if !playerVM.audioTracks.isEmpty || !playerVM.subtitleTracks.isEmpty {
                        Button { showTrackPicker = true } label: {
                            Image(systemName: "captions.bubble")
                                .foregroundStyle(.white)
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showTrackPicker) {
            TrackPickerSheet(
                isPresented: $showTrackPicker,
                audioTracks: playerVM.audioTracks,
                subtitleTracks: playerVM.subtitleTracks,
                selectedAudio: playerVM.selectedAudioOption,
                selectedSubtitle: playerVM.selectedSubtitleOption,
                onAudioSelect: playerVM.selectAudioTrack,
                onSubtitleSelect: playerVM.selectSubtitle
            )
            .presentationDetents([.medium])
        }
        .sheet(isPresented: $showChapters) {
            if let video = playerVM.currentVideo {
                NavigationStack {
                    ChapterListView(
                        chapters: video.chapters,
                        currentIndex: playerVM.currentChapterIndex
                    ) { ch in
                        playerVM.seekToChapter(ch)
                        showChapters = false
                    }
                    .navigationTitle("Chapters")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Done") { showChapters = false }
                        }
                    }
                }
                .presentationDetents([.medium, .large])
            }
        }
        .alert("Playback Error", isPresented: Binding(
            get: { playerVM.errorMessage != nil },
            set: { if !$0 { playerVM.errorMessage = nil } }
        )) {
            Button("OK") { playerVM.errorMessage = nil }
        } message: {
            Text(playerVM.errorMessage ?? "")
        }
    }

    // MARK: - Empty State

    private func emptyState(geo: GeometryProxy) -> some View {
        VStack(spacing: 20) {
            Image(systemName: "play.tv.fill")
                .font(.system(size: 64, weight: .ultraLight))
                .foregroundStyle(.white.opacity(0.3))

            Text("No video selected")
                .font(.title3)
                .foregroundStyle(.white.opacity(0.5))

            Text("Choose a video from the Library tab")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.3))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Mini Player Bar

struct MiniPlayerBar: View {
    @EnvironmentObject private var playerVM: PlayerViewModel

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color(hex: playerVM.currentVideo?.accentHex ?? "4F46E5").opacity(0.5))
                .frame(width: 44, height: 44)
                .overlay {
                    Image(systemName: "play.rectangle.fill")
                        .foregroundStyle(.white.opacity(0.6))
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(playerVM.currentVideo?.title ?? "")
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .foregroundStyle(.primary)
                Text(playerVM.currentVideo?.subtitle ?? "")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Button { playerVM.skip(forward: false) } label: {
                Image(systemName: "gobackward.15")
                    .font(.title3)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.primary)

            Button { playerVM.togglePlayPause() } label: {
                Image(systemName: playerVM.isPlaying ? "pause.fill" : "play.fill")
                    .font(.title2)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.primary)

            Button { playerVM.skip(forward: true) } label: {
                Image(systemName: "goforward.15")
                    .font(.title3)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.primary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) {
            GeometryReader { geo in
                Rectangle()
                    .fill(Color(hex: playerVM.currentVideo?.accentHex ?? "4F46E5"))
                    .frame(
                        width: geo.size.width * (playerVM.duration > 0 ? playerVM.currentTime / playerVM.duration : 0),
                        height: 2
                    )
            }
            .frame(height: 2)
        }
    }
}
