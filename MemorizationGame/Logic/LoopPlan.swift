import Foundation

enum LoopStage: Equatable {
    case learn(Int)
    case join(ClosedRange<Int>)
    case done

    var paragraphs: ClosedRange<Int>? {
        switch self {
        case .learn(let paragraph): paragraph...paragraph
        case .join(let span): span
        case .done: nil
        }
    }
}

struct LoopPlan {
    let anchor: Int
    let paragraphCount: Int

    var opening: LoopStage {
        .learn(anchor)
    }

    func stage(after finished: LoopStage) -> LoopStage {
        guard let span = finished.paragraphs else { return .done }
        let start = span.lowerBound - anchor
        let end = span.upperBound - anchor
        let size = end - start + 1
        if end == last {
            return start == 0 ? .done : join(from: start - Self.lowestBlock(of: start), through: end)
        }
        if (start / size) % 2 == 1 {
            return join(from: start - size, through: end)
        }
        return .learn(anchor + end + 1)
    }

    private var last: Int { paragraphCount - 1 - anchor }

    private func join(from start: Int, through end: Int) -> LoopStage {
        .join((anchor + start)...(anchor + end))
    }

    private static func lowestBlock(of offset: Int) -> Int {
        offset & -offset
    }
}
