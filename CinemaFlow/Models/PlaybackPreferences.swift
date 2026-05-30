import Foundation

struct PlaybackPreferences: Codable {
    var defaultRate: Float = 1.0
    var autoplay: Bool = true
    var pipEnabled: Bool = true
    var externalPlaybackEnabled: Bool = true
    var closeUpEnabled: Bool = false
    var skipInterval: Double = 15

    static let `default` = PlaybackPreferences()

    private static let key = "playback_preferences"

    static func load() -> PlaybackPreferences {
        guard let data = UserDefaults.standard.data(forKey: key),
              let prefs = try? JSONDecoder().decode(PlaybackPreferences.self, from: data)
        else { return .default }
        return prefs
    }

    func save() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        UserDefaults.standard.set(data, forKey: PlaybackPreferences.key)
    }
}
