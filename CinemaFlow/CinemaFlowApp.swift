import AVKit
import SwiftUI

@main
struct CinemaFlowApp: App {
    @StateObject private var playerVM = PlayerViewModel()
    @StateObject private var libraryVM = LibraryViewModel()
    @StateObject private var queueVM = QueueViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(playerVM)
                .environmentObject(libraryVM)
                .environmentObject(queueVM)
                .onOpenURL { url in
                    // Deep-link: cinemaflow://play?url=<encoded-url>
                    guard url.scheme == "cinemaflow",
                          url.host == "play",
                          let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
                          let rawURL = components.queryItems?.first(where: { $0.name == "url" })?.value,
                          let videoURL = URL(string: rawURL)
                    else { return }
                    let video = VideoItem(
                        id: UUID(),
                        title: videoURL.lastPathComponent,
                        subtitle: "External",
                        category: .hlsTest,
                        urlString: rawURL,
                        estimatedDuration: 0,
                        chapters: [],
                        tags: [],
                        accentHex: "4F46E5"
                    )
                    playerVM.play(video: video)
                }
        }
    }
}
