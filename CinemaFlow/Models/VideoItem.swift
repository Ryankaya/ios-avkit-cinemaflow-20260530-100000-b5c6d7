import Foundation

struct VideoItem: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    let title: String
    let subtitle: String
    let category: Category
    let urlString: String
    let estimatedDuration: Double
    let chapters: [Chapter]
    let tags: [String]
    let accentHex: String

    enum Category: String, Codable, CaseIterable, Identifiable {
        case featured = "Featured"
        case documentary = "Documentary"
        case shortFilm = "Short Film"
        case hlsTest = "HLS Streams"

        var id: String { rawValue }

        var systemImage: String {
            switch self {
            case .featured:    return "star.fill"
            case .documentary: return "camera.fill"
            case .shortFilm:   return "film.fill"
            case .hlsTest:     return "antenna.radiowaves.left.and.right"
            }
        }
    }

    var url: URL? { URL(string: urlString) }

    static func == (lhs: VideoItem, rhs: VideoItem) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

extension VideoItem {
    static let sampleCatalog: [VideoItem] = [
        VideoItem(
            id: UUID(uuidString: "11111111-0000-0000-0000-000000000001")!,
            title: "Advanced HLS Stream",
            subtitle: "Apple Developer Test Content",
            category: .hlsTest,
            urlString: "https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_adv_example_ts/master.m3u8",
            estimatedDuration: 180,
            chapters: [
                Chapter(id: UUID(uuidString: "21111111-0000-0000-0000-000000000001")!, title: "Intro", startTime: 0),
                Chapter(id: UUID(uuidString: "21111111-0000-0000-0000-000000000002")!, title: "Act I", startTime: 45),
                Chapter(id: UUID(uuidString: "21111111-0000-0000-0000-000000000003")!, title: "Act II", startTime: 100),
                Chapter(id: UUID(uuidString: "21111111-0000-0000-0000-000000000004")!, title: "Finale", startTime: 155)
            ],
            tags: ["HLS", "Multi-bitrate", "Test"],
            accentHex: "4F46E5"
        ),
        VideoItem(
            id: UUID(uuidString: "11111111-0000-0000-0000-000000000002")!,
            title: "HEVC HLS Stream",
            subtitle: "High-Efficiency Video Coding Demo",
            category: .hlsTest,
            urlString: "https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_adv_example_hevc_ts/master.m3u8",
            estimatedDuration: 180,
            chapters: [
                Chapter(id: UUID(uuidString: "21111111-0000-0000-0000-000000000005")!, title: "Opening", startTime: 0),
                Chapter(id: UUID(uuidString: "21111111-0000-0000-0000-000000000006")!, title: "Main", startTime: 60),
                Chapter(id: UUID(uuidString: "21111111-0000-0000-0000-000000000007")!, title: "Close", startTime: 140)
            ],
            tags: ["HEVC", "H.265", "HLS"],
            accentHex: "0EA5E9"
        ),
        VideoItem(
            id: UUID(uuidString: "11111111-0000-0000-0000-000000000003")!,
            title: "Image-Based HLS",
            subtitle: "Trick Play Thumbnail Track Demo",
            category: .featured,
            urlString: "https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_ts/master.m3u8",
            estimatedDuration: 180,
            chapters: [
                Chapter(id: UUID(uuidString: "21111111-0000-0000-0000-000000000008")!, title: "Start", startTime: 0),
                Chapter(id: UUID(uuidString: "21111111-0000-0000-0000-000000000009")!, title: "Scene 2", startTime: 60),
                Chapter(id: UUID(uuidString: "21111111-0000-0000-0000-000000000010")!, title: "Scene 3", startTime: 120)
            ],
            tags: ["Trick Play", "Thumbnails", "Featured"],
            accentHex: "10B981"
        ),
        VideoItem(
            id: UUID(uuidString: "11111111-0000-0000-0000-000000000004")!,
            title: "Basic BipBop 4×3",
            subtitle: "Classic Apple Streaming Test",
            category: .documentary,
            urlString: "https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_4x3/bipbop_4x3.m3u8",
            estimatedDuration: 20,
            chapters: [
                Chapter(id: UUID(uuidString: "21111111-0000-0000-0000-000000000011")!, title: "Full Stream", startTime: 0)
            ],
            tags: ["4:3", "Classic", "Short"],
            accentHex: "F59E0B"
        ),
        VideoItem(
            id: UUID(uuidString: "11111111-0000-0000-0000-000000000005")!,
            title: "16:9 BipBop Stream",
            subtitle: "Widescreen Adaptive Bitrate",
            category: .shortFilm,
            urlString: "https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_16x9/bipbop_16x9.m3u8",
            estimatedDuration: 20,
            chapters: [
                Chapter(id: UUID(uuidString: "21111111-0000-0000-0000-000000000012")!, title: "Full Stream", startTime: 0)
            ],
            tags: ["16:9", "Widescreen", "ABR"],
            accentHex: "EF4444"
        )
    ]
}
