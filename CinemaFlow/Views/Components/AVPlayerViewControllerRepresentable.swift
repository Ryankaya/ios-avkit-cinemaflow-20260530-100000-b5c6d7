import AVKit
import SwiftUI

struct AVPlayerViewControllerRepresentable: UIViewControllerRepresentable {
    let playerViewModel: PlayerViewModel

    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let vc = AVPlayerViewController()
        vc.player = playerViewModel.player
        vc.allowsPictureInPicturePlayback = playerViewModel.preferences.pipEnabled
        vc.showsPlaybackControls = true
        vc.videoGravity = .resizeAspect
        vc.updatesNowPlayingInfoCenter = false
        vc.delegate = context.coordinator
        context.coordinator.viewController = vc
        return vc
    }

    func updateUIViewController(_ vc: AVPlayerViewController, context: Context) {
        vc.allowsPictureInPicturePlayback = playerViewModel.preferences.pipEnabled
        vc.player?.allowsExternalPlayback = playerViewModel.preferences.externalPlaybackEnabled
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(playerViewModel: playerViewModel)
    }

    final class Coordinator: NSObject, AVPlayerViewControllerDelegate {
        weak var viewController: AVPlayerViewController?
        private let vm: PlayerViewModel

        init(playerViewModel: PlayerViewModel) {
            self.vm = playerViewModel
        }

        func playerViewControllerWillStartPictureInPicture(_ controller: AVPlayerViewController) {
            Task { @MainActor in vm.isPiPActive = true }
        }

        func playerViewControllerDidStartPictureInPicture(_ controller: AVPlayerViewController) {
            Task { @MainActor in vm.isPiPActive = true }
        }

        func playerViewControllerWillStopPictureInPicture(_ controller: AVPlayerViewController) {
            Task { @MainActor in vm.isPiPActive = false }
        }

        func playerViewControllerDidStopPictureInPicture(_ controller: AVPlayerViewController) {
            Task { @MainActor in vm.isPiPActive = false }
        }

        func playerViewController(
            _ controller: AVPlayerViewController,
            willBeginFullScreenPresentationWithAnimationCoordinator coordinator: any UIViewControllerTransitionCoordinator
        ) { }

        func playerViewController(
            _ controller: AVPlayerViewController,
            willEndFullScreenPresentationWithAnimationCoordinator coordinator: any UIViewControllerTransitionCoordinator
        ) { }
    }
}
