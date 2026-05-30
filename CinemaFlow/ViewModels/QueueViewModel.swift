import Foundation
import Combine

@MainActor
final class QueueViewModel: ObservableObject {

    @Published var queue: [VideoItem] = []
    @Published var currentIndex: Int = 0

    var currentItem: VideoItem? {
        guard queue.indices.contains(currentIndex) else { return nil }
        return queue[currentIndex]
    }

    var nextItems: [VideoItem] {
        guard currentIndex + 1 < queue.count else { return [] }
        return Array(queue[(currentIndex + 1)...])
    }

    var hasNext: Bool { currentIndex + 1 < queue.count }
    var hasPrevious: Bool { currentIndex > 0 }

    func enqueue(_ video: VideoItem) {
        guard !queue.contains(video) else { return }
        queue.append(video)
    }

    func playNext(video: VideoItem) {
        let insertIdx = currentIndex + 1
        queue.removeAll(where: { $0.id == video.id })
        if insertIdx <= queue.count {
            queue.insert(video, at: min(insertIdx, queue.count))
        } else {
            queue.append(video)
        }
    }

    func remove(at offsets: IndexSet) {
        queue.remove(atOffsets: offsets)
        currentIndex = min(currentIndex, max(0, queue.count - 1))
    }

    func move(from source: IndexSet, to destination: Int) {
        queue.move(fromOffsets: source, toOffset: destination)
    }

    func clear() {
        queue.removeAll()
        currentIndex = 0
    }

    func advanceToNext() {
        guard hasNext else { return }
        currentIndex += 1
    }

    func rewindToPrevious() {
        guard hasPrevious else { return }
        currentIndex -= 1
    }

    func play(video: VideoItem) {
        if let idx = queue.firstIndex(of: video) {
            currentIndex = idx
        } else {
            queue.insert(video, at: currentIndex)
        }
    }

    func shuffle() {
        var rest = queue
        if let current = currentItem {
            rest.removeAll(where: { $0.id == current.id })
            rest.shuffle()
            queue = [current] + rest
            currentIndex = 0
        } else {
            queue.shuffle()
        }
    }
}
