import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var playerVM: PlayerViewModel

    private let rateOptions: [Float] = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0]

    var body: some View {
        NavigationStack {
            Form {
                playbackSection
                pipSection
                networkSection
                aboutSection
            }
            .navigationTitle("Settings")
        }
    }

    // MARK: - Sections

    private var playbackSection: some View {
        Section("Playback") {
            HStack {
                Label("Default Speed", systemImage: "speedometer")
                Spacer()
                Picker("Speed", selection: $playerVM.preferences.defaultRate) {
                    ForEach(rateOptions, id: \.self) { rate in
                        Text(formatRate(rate)).tag(rate)
                    }
                }
                .pickerStyle(.menu)
                .onChange(of: playerVM.preferences.defaultRate) { _ in
                    playerVM.preferences.save()
                }
            }

            HStack {
                Label("Skip Interval", systemImage: "forward")
                Spacer()
                Picker("Skip", selection: $playerVM.preferences.skipInterval) {
                    ForEach([5.0, 10.0, 15.0, 30.0, 60.0], id: \.self) { val in
                        Text("\(Int(val))s").tag(val)
                    }
                }
                .pickerStyle(.menu)
                .onChange(of: playerVM.preferences.skipInterval) { _ in
                    playerVM.preferences.save()
                }
            }

            Toggle(isOn: $playerVM.preferences.autoplay) {
                Label("Autoplay", systemImage: "play.fill")
            }
            .onChange(of: playerVM.preferences.autoplay) { _ in
                playerVM.preferences.save()
            }
        }
    }

    private var pipSection: some View {
        Section("Picture in Picture") {
            Toggle(isOn: $playerVM.preferences.pipEnabled) {
                Label("Enable PiP", systemImage: "pip")
            }
            .onChange(of: playerVM.preferences.pipEnabled) { _ in
                playerVM.preferences.save()
            }

            if AVPictureInPictureController.isPictureInPictureSupported() {
                HStack {
                    Label("PiP Status", systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                    Spacer()
                    Text("Supported")
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var networkSection: some View {
        Section("Network & AirPlay") {
            Toggle(isOn: $playerVM.preferences.externalPlaybackEnabled) {
                Label("AirPlay / External Display", systemImage: "airplayvideo")
            }
            .onChange(of: playerVM.preferences.externalPlaybackEnabled) { newVal in
                playerVM.player.allowsExternalPlayback = newVal
                playerVM.preferences.save()
            }
        }
    }

    private var aboutSection: some View {
        Section("About") {
            LabeledContent("Feature") {
                Text("AVKit")
                    .foregroundStyle(.secondary)
            }
            LabeledContent("Framework") {
                Text("AVKit · AVFoundation · MediaPlayer")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.trailing)
            }
            LabeledContent("iOS Target") {
                Text("16.2+")
                    .foregroundStyle(.secondary)
            }
            LabeledContent("Architecture") {
                Text("MVVM · @MainActor")
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Apple Documentation")
                    .font(.subheadline.weight(.semibold))
                Link("AVKit Framework", destination: URL(string: "https://developer.apple.com/documentation/avkit")!)
                Link("AVPlayerViewController", destination: URL(string: "https://developer.apple.com/documentation/avkit/avplayerviewcontroller")!)
                Link("Picture in Picture", destination: URL(string: "https://developer.apple.com/documentation/avkit/adopting_picture_in_picture_in_a_standard_player")!)
            }
            .padding(.vertical, 4)
        }
    }

    private func formatRate(_ r: Float) -> String {
        if r == 1.0 { return "1× (Normal)" }
        return String(format: "%.2g×", r)
    }
}

// Expose isPictureInPictureSupported in view context
import AVKit
