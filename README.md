# CinemaFlow — AVKit Demo

A production-quality iOS video player app demonstrating the **AVKit** and **AVFoundation** frameworks in an MVVM architecture.

## Feature Highlights

### AVKit
- **`AVPlayerViewController`** embedded via `UIViewControllerRepresentable` — native iOS transport controls, full-screen support, and accessibility built-in
- **Picture-in-Picture** (`allowsPictureInPicturePlayback`, `AVPictureInPictureController`) — float the video over any other app; `canStartPictureInPictureAutomaticallyFromInline = true`
- **AirPlay / External Display** — `AVRoutePickerView` wrapped in SwiftUI gives the native AirPlay popup; `allowsExternalPlayback` on `AVPlayer`
- **`AVPlayerViewControllerDelegate`** — callbacks for PiP lifecycle, full-screen transitions

### AVFoundation
- **`AVQueuePlayer`** — shared player instance drives both the embedded view controller and the custom mini-player bar
- **`AVURLAsset` + `AVPlayerItem`** — KVO publishers for `.duration`, `.status`, `.loadedTimeRanges` (buffer progress)
- **`AVAssetImageGenerator`** — async thumbnail generation with `maximumSize` caching; falls back to a procedural placeholder
- **`AVMediaSelectionGroup` + `AVMediaSelectionOption`** — runtime enumeration and selection of audio and subtitle tracks
- **`addPeriodicTimeObserver`** — 250 ms cadence for scrubber, chapter auto-advance, and Now Playing sync
- **`AVAudioSession`** — `.playback` / `.moviePlayback` category keeps audio running in background; supports AirPlay and Bluetooth A2DP

### MediaPlayer Integration
- **`MPNowPlayingInfoCenter`** — lock-screen metadata (title, artist, duration, elapsed time, playback rate)
- **`MPRemoteCommandCenter`** — play/pause/toggle, skip-forward/backward (configurable interval), scrubber via `MPChangePlaybackPositionCommandEvent`

### Architecture — MVVM + Combine
| Layer | Responsibilities |
|-------|-----------------|
| **Models** | `VideoItem`, `Chapter`, `PlaybackPreferences` — value types, `Codable` |
| **ViewModels** | `PlayerViewModel` `@MainActor`, `LibraryViewModel`, `QueueViewModel` — `ObservableObject` with `@Published` |
| **Views** | SwiftUI, pure rendering; no business logic |

Reactive pipeline: `AVPlayerItem` KVO → Combine `publisher(for:)` → `@Published` → SwiftUI re-render.

## Apple Documentation

- [AVKit Framework Reference](https://developer.apple.com/documentation/avkit)
- [AVPlayerViewController](https://developer.apple.com/documentation/avkit/avplayerviewcontroller)
- [Adopting Picture in Picture in a Standard Player](https://developer.apple.com/documentation/avkit/adopting_picture_in_picture_in_a_standard_player)
- [AVPictureInPictureController](https://developer.apple.com/documentation/avkit/avpictureinpicturecontroller)
- [AVRoutePickerView](https://developer.apple.com/documentation/avkit/avroutepickerview)
- [AVQueuePlayer](https://developer.apple.com/documentation/avfoundation/avqueueplayer)
- [AVAssetImageGenerator](https://developer.apple.com/documentation/avfoundation/avassetimagegenerator)
- [MPNowPlayingInfoCenter](https://developer.apple.com/documentation/mediaplayer/mpnowplayinginfocenter)
- [MPRemoteCommandCenter](https://developer.apple.com/documentation/mediaplayer/mpremotecommandcenter)

## Requirements

- iOS 16.2+
- Xcode 15+
- Swift 5.9

## Build

```bash
xcodegen generate
open CinemaFlow.xcodeproj
```

Select a simulator (iPhone 15+) and press **Run**. Network access is required to stream HLS sample content.
