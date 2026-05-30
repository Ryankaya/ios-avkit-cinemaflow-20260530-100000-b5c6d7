import Foundation

struct Chapter: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    let title: String
    let startTime: Double

    var formattedTime: String {
        let total = Int(startTime)
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%d:%02d", m, s)
    }
}
