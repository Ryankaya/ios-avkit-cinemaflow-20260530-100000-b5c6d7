import AVFoundation
import SwiftUI

struct TrackPickerSheet: View {
    @Binding var isPresented: Bool
    let audioTracks: [AVMediaSelectionOption]
    let subtitleTracks: [AVMediaSelectionOption]
    let selectedAudio: AVMediaSelectionOption?
    let selectedSubtitle: AVMediaSelectionOption?
    let onAudioSelect: (AVMediaSelectionOption?) -> Void
    let onSubtitleSelect: (AVMediaSelectionOption?) -> Void

    var body: some View {
        NavigationStack {
            List {
                Section("Audio") {
                    if audioTracks.isEmpty {
                        Text("No alternate audio tracks")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(audioTracks, id: \.self) { option in
                            trackRow(
                                title: option.displayName,
                                isSelected: option == selectedAudio
                            ) { onAudioSelect(option) }
                        }
                    }
                }

                Section("Subtitles") {
                    trackRow(
                        title: "Off",
                        isSelected: selectedSubtitle == nil
                    ) { onSubtitleSelect(nil) }

                    if subtitleTracks.isEmpty {
                        Text("No subtitle tracks")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(subtitleTracks, id: \.self) { option in
                            trackRow(
                                title: option.displayName,
                                isSelected: option == selectedSubtitle
                            ) { onSubtitleSelect(option) }
                        }
                    }
                }
            }
            .navigationTitle("Audio & Subtitles")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { isPresented = false }
                }
            }
        }
    }

    private func trackRow(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .foregroundStyle(.primary)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundStyle(Color.accentColor)
                }
            }
        }
    }
}
