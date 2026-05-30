import AVKit
import AVFoundation
import Combine
import MediaPlayer
import Foundation

enum PlaybackStatus: Equatable {
    case idle
    case loading
    case ready
    case playing
    case paused
    case failed(String)

    var isLoading: Bool {
        if case .loading = self { return true }
        return false
    }

    static func == (lhs: PlaybackStatus, rhs: PlaybackStatus) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.loading, .loading), (.ready, .ready),
             (.playing, .playing), (.paused, .paused): return true
        case let (.failed(a), .failed(b)): return a == b
        default: return false
        }
    }
}

@MainActor
final class PlayerViewModel: NSObject, ObservableObject {

    // MARK: - Shared player instance passed to AVPlayerViewController
    let player = AVQueuePlayer()

    // MARK: - Published
    @Published var currentVideo: VideoItem?
    @Published var isPlaying = false
    @Published var currentTime: Double = 0
    @Published var duration: Double = 1
    @Published var bufferedDuration: Double = 0
    @Published var status: PlaybackStatus = .idle
    @Published var playbackRate: Float = 1.0
    @Published var isMuted = false
    @Published var isPiPPossible = false
    @Published var isPiPActive = false
    @Published var currentChapterIndex: Int = 0
    @Published var audioTracks: [AVMediaSelectionOption] = []
    @Published var subtitleTracks: [AVMediaSelectionOption] = []
    @Published var selectedAudioOption: AVMediaSelectionOption?
    @Published var selectedSubtitleOption: AVMediaSelectionOption?
    @Published var errorMessage: String?
    @Published var preferences = PlaybackPreferences.load()

    // MARK: - Private
    private var timeObserverToken: Any?
    private var pipController: AVPictureInPictureController?
    private var playerLayer: AVPlayerLayer?
    private var itemCancellables = Set<AnyCancellable>()
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Init
    override init() {
        super.init()
        setupAudioSession()
        setupPlayerObservers()
        setupRemoteCommandCenter()
        isPiPPossible = AVPictureInPictureController.isPictureInPictureSupported()
    }

    deinit {
        if let token = timeObserverToken {
            player.removeTimeObserver(token)
        }
    }

    // MARK: - Playback Control

    func play(video: VideoItem) {
        guard let url = video.url else { return }
        itemCancellables.removeAll()
        player.removeAllItems()
        currentVideo = video
        currentTime = 0
        duration = max(video.estimatedDuration, 1)
        currentChapterIndex = 0
        audioTracks = []
        subtitleTracks = []
        errorMessage = nil
        status = .loading

        let asset = AVURLAsset(url: url)
        let item = AVPlayerItem(asset: asset)
        player.insert(item, after: nil)
        observePlayerItem(item)
        player.play()
        player.rate = preferences.defaultRate
        playbackRate = preferences.defaultRate
        updateNowPlaying(for: video)
    }

    func togglePlayPause() {
        if player.rate > 0 {
            player.pause()
        } else {
            player.play()
            player.rate = playbackRate
        }
    }

    func seek(to seconds: Double) {
        let clamped = max(0, min(seconds, duration))
        let target = CMTime(seconds: clamped, preferredTimescale: 600)
        player.seek(to: target, toleranceBefore: .zero, toleranceAfter: .zero)
        currentTime = clamped
        updateNowPlayingPosition()
    }

    func skip(forward: Bool) {
        let delta = forward ? preferences.skipInterval : -preferences.skipInterval
        seek(to: currentTime + delta)
    }

    func seekToChapter(_ chapter: Chapter) {
        seek(to: chapter.startTime)
    }

    func setRate(_ rate: Float) {
        playbackRate = rate
        if player.rate > 0 { player.rate = rate }
        preferences.defaultRate = rate
        preferences.save()
    }

    func setMuted(_ muted: Bool) {
        isMuted = muted
        player.isMuted = muted
    }

    // MARK: - Track Selection

    func selectAudioTrack(_ option: AVMediaSelectionOption?) {
        guard let item = player.currentItem else { return }
        Task {
            guard let group = try? await item.asset.loadMediaSelectionGroup(for: .audible) else { return }
            item.select(option, in: group)
            await MainActor.run { selectedAudioOption = option }
        }
    }

    func selectSubtitle(_ option: AVMediaSelectionOption?) {
        guard let item = player.currentItem else { return }
        Task {
            guard let group = try? await item.asset.loadMediaSelectionGroup(for: .legible) else { return }
            item.select(option, in: group)
            await MainActor.run { selectedSubtitleOption = option }
        }
    }

    // MARK: - PiP

    func setupPiP(playerLayer layer: AVPlayerLayer) {
        guard AVPictureInPictureController.isPictureInPictureSupported() else { return }
        playerLayer = layer
        pipController = AVPictureInPictureController(playerLayer: layer)
        pipController?.delegate = self
        pipController?.canStartPictureInPictureAutomaticallyFromInline = true
    }

    func togglePiP() {
        guard let pip = pipController else { return }
        if pip.isPictureInPictureActive {
            pip.stopPictureInPicture()
        } else {
            pip.startPictureInPicture()
        }
    }

    // MARK: - Private Setup

    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(
                .playback,
                mode: .moviePlayback,
                options: [.allowAirPlay, .allowBluetoothHFP, .allowBluetoothA2DP]
            )
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func setupPlayerObservers() {
        let interval = CMTime(seconds: 0.25, preferredTimescale: 600)
        timeObserverToken = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self, !time.isIndefinite else { return }
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.currentTime = time.seconds
                self.syncChapterIndex()
                self.updateNowPlayingPosition()
            }
        }

        player.publisher(for: \.rate)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] rate in
                guard let self else { return }
                self.isPlaying = rate > 0
                if rate > 0 { self.status = .playing } else if self.status == .playing { self.status = .paused }
            }
            .store(in: &cancellables)

        player.publisher(for: \.isMuted)
            .receive(on: DispatchQueue.main)
            .assign(to: &$isMuted)

        NotificationCenter.default.publisher(for: AVPlayerItem.didPlayToEndTimeNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.status = .idle
                self?.isPlaying = false
                self?.currentTime = self?.duration ?? 0
            }
            .store(in: &cancellables)
    }

    private func observePlayerItem(_ item: AVPlayerItem) {
        item.publisher(for: \.duration)
            .compactMap { d -> Double? in
                guard d.isValid, !d.isIndefinite, d.seconds > 0 else { return nil }
                return d.seconds
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] secs in
                self?.duration = secs
            }
            .store(in: &itemCancellables)

        item.publisher(for: \.status)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] st in
                guard let self else { return }
                switch st {
                case .readyToPlay:
                    self.status = self.player.rate > 0 ? .playing : .ready
                    self.loadMediaTracks(from: item)
                case .failed:
                    let msg = item.error?.localizedDescription ?? "Playback failed"
                    self.status = .failed(msg)
                    self.errorMessage = msg
                default:
                    break
                }
            }
            .store(in: &itemCancellables)

        item.publisher(for: \.loadedTimeRanges)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] ranges in
                guard let self,
                      let last = ranges.last?.timeRangeValue else { return }
                self.bufferedDuration = (last.start + last.duration).seconds
            }
            .store(in: &itemCancellables)
    }

    private func loadMediaTracks(from item: AVPlayerItem) {
        let asset = item.asset
        Task {
            if let audioGroup = try? await asset.loadMediaSelectionGroup(for: .audible) {
                audioTracks = audioGroup.options
            }
            if let subGroup = try? await asset.loadMediaSelectionGroup(for: .legible) {
                subtitleTracks = subGroup.options
            }
        }
    }

    private func syncChapterIndex() {
        guard let chapters = currentVideo?.chapters, !chapters.isEmpty else { return }
        var idx = 0
        for (i, ch) in chapters.enumerated() {
            if ch.startTime <= currentTime { idx = i }
        }
        if currentChapterIndex != idx { currentChapterIndex = idx }
    }

    // MARK: - Now Playing Info

    private func updateNowPlaying(for video: VideoItem) {
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: video.title,
            MPMediaItemPropertyArtist: video.subtitle,
            MPNowPlayingInfoPropertyMediaType: MPNowPlayingInfoMediaType.video.rawValue,
            MPMediaItemPropertyPlaybackDuration: video.estimatedDuration,
            MPNowPlayingInfoPropertyPlaybackRate: Double(playbackRate),
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentTime
        ]
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }

    private func updateNowPlayingPosition() {
        var info = MPNowPlayingInfoCenter.default().nowPlayingInfo ?? [:]
        info[MPNowPlayingInfoPropertyElapsedPlaybackTime] = currentTime
        info[MPNowPlayingInfoPropertyPlaybackRate] = Double(player.rate)
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }

    private func setupRemoteCommandCenter() {
        let center = MPRemoteCommandCenter.shared()

        center.playCommand.addTarget { [weak self] _ in
            self?.player.play()
            return .success
        }
        center.pauseCommand.addTarget { [weak self] _ in
            self?.player.pause()
            return .success
        }
        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            self?.togglePlayPause()
            return .success
        }
        center.skipForwardCommand.preferredIntervals = [NSNumber(value: preferences.skipInterval)]
        center.skipForwardCommand.addTarget { [weak self] _ in
            self?.skip(forward: true)
            return .success
        }
        center.skipBackwardCommand.preferredIntervals = [NSNumber(value: preferences.skipInterval)]
        center.skipBackwardCommand.addTarget { [weak self] _ in
            self?.skip(forward: false)
            return .success
        }
        center.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let e = event as? MPChangePlaybackPositionCommandEvent else { return .commandFailed }
            self?.seek(to: e.positionTime)
            return .success
        }
    }
}

// MARK: - AVPictureInPictureControllerDelegate

extension PlayerViewModel: AVPictureInPictureControllerDelegate {
    nonisolated func pictureInPictureControllerWillStartPictureInPicture(_: AVPictureInPictureController) {
        Task { @MainActor in isPiPActive = true }
    }

    nonisolated func pictureInPictureControllerDidStopPictureInPicture(_: AVPictureInPictureController) {
        Task { @MainActor in isPiPActive = false }
    }

    nonisolated func pictureInPictureController(
        _: AVPictureInPictureController,
        failedToStartPictureInPictureWithError error: Error
    ) {
        Task { @MainActor in errorMessage = error.localizedDescription }
    }
}
