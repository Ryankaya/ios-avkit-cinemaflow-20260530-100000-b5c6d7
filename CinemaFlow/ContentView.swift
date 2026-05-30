import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var playerVM: PlayerViewModel
    @EnvironmentObject private var libraryVM: LibraryViewModel
    @EnvironmentObject private var queueVM: QueueViewModel

    @State private var selectedTab: Tab = .library

    enum Tab: Hashable {
        case library, player, queue, settings
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                LibraryView()
                    .tabItem {
                        Label("Library", systemImage: "square.stack.fill")
                    }
                    .tag(Tab.library)

                PlayerView()
                    .tabItem {
                        Label("Player", systemImage: playerVM.isPlaying
                              ? "play.circle.fill"
                              : "play.circle")
                    }
                    .badge(playerVM.isPlaying ? "▶" : nil)
                    .tag(Tab.player)

                QueueView()
                    .tabItem {
                        Label("Queue", systemImage: "list.number")
                    }
                    .badge(queueVM.queue.count > 0 ? "\(queueVM.queue.count)" : nil)
                    .tag(Tab.queue)

                SettingsView()
                    .tabItem {
                        Label("Settings", systemImage: "gearshape.fill")
                    }
                    .tag(Tab.settings)
            }
        }
    }
}
