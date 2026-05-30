import AVFoundation
import UIKit
import Combine
import Foundation

@MainActor
final class LibraryViewModel: ObservableObject {

    @Published var catalog: [VideoItem] = VideoItem.sampleCatalog
    @Published var selectedCategory: VideoItem.Category? = nil
    @Published var searchQuery: String = ""
    @Published var thumbnails: [UUID: UIImage] = [:]
    @Published var recentlyPlayed: [VideoItem] = []

    private let thumbnailService = ThumbnailService()

    var filteredCatalog: [VideoItem] {
        var list = catalog
        if let cat = selectedCategory {
            list = list.filter { $0.category == cat }
        }
        if !searchQuery.isEmpty {
            list = list.filter {
                $0.title.localizedCaseInsensitiveContains(searchQuery) ||
                $0.subtitle.localizedCaseInsensitiveContains(searchQuery) ||
                $0.tags.contains(where: { $0.localizedCaseInsensitiveContains(searchQuery) })
            }
        }
        return list
    }

    var featuredItems: [VideoItem] {
        catalog.filter { $0.category == .featured }
    }

    func loadThumbnail(for video: VideoItem) {
        guard thumbnails[video.id] == nil, let url = video.url else { return }
        Task {
            let image = await thumbnailService.generateThumbnail(url: url, at: 1.0)
            if let img = image {
                thumbnails[video.id] = img
            }
        }
    }

    func recordPlayed(video: VideoItem) {
        recentlyPlayed.removeAll(where: { $0.id == video.id })
        recentlyPlayed.insert(video, at: 0)
        if recentlyPlayed.count > 10 { recentlyPlayed = Array(recentlyPlayed.prefix(10)) }
    }
}

final class ThumbnailService {
    private var cache: [URL: UIImage] = [:]

    func generateThumbnail(url: URL, at seconds: Double) async -> UIImage? {
        if let cached = cache[url] { return cached }
        let asset = AVURLAsset(url: url)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 480, height: 270)
        let time = CMTime(seconds: seconds, preferredTimescale: 600)
        do {
            let (image, _) = try await generator.image(at: time)
            let uiImage = UIImage(cgImage: image)
            cache[url] = uiImage
            return uiImage
        } catch {
            return placeholderThumbnail()
        }
    }

    private func placeholderThumbnail() -> UIImage? {
        let size = CGSize(width: 480, height: 270)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            UIColor(red: 0.1, green: 0.1, blue: 0.15, alpha: 1).setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            let config = UIImage.SymbolConfiguration(pointSize: 48, weight: .light)
            if let icon = UIImage(systemName: "play.circle.fill", withConfiguration: config) {
                let iconSize = icon.size
                let origin = CGPoint(
                    x: (size.width - iconSize.width) / 2,
                    y: (size.height - iconSize.height) / 2
                )
                icon.withTintColor(.white.withAlphaComponent(0.3)).draw(at: origin)
            }
        }
    }
}
