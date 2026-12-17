import SwiftUI
import Observation

@MainActor
@Observable
final class RecitationLoop {
    private(set) var isBetweenRounds = false
    private(set) var fresh: Set<Int> = []
    private(set) var plan: LoopPlan?
    private(set) var stage: LoopStage = .done
    var roundWasHidden = false
    private var steps: [DispatchWorkItem] = []

    func beginBetweenRounds() {
        cancelSteps()
        isBetweenRounds = true
    }

    func begin(_ plan: LoopPlan) {
        self.plan = plan
        stage = plan.opening
    }

    func advanceStage() {
        guard let plan else { return }
        stage = plan.stage(after: stage)
    }

    func markFresh(_ index: Int) {
        fresh.insert(index)
    }

    func settleFresh() {
        fresh = []
    }

    func endBetweenRounds() {
        isBetweenRounds = false
    }

    func after(_ seconds: Double, _ action: @escaping @MainActor () -> Void) {
        let item = DispatchWorkItem { MainActor.assumeIsolated { action() } }
        steps.append(item)
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: item)
    }

    func stop() {
        cancelSteps()
        isBetweenRounds = false
        fresh = []
    }

    private func cancelSteps() {
        steps.forEach { $0.cancel() }
        steps = []
    }

    static func stops(for words: [Int], in layout: PageLayout, viewportHeight: CGFloat) -> [[Int]] {
        let reach = viewportHeight * Motion.loopStopReach
        var stops: [[Int]] = []
        for word in words.sorted() where layout.wordFrames.indices.contains(word) {
            if let first = stops.last?.first, layout.wordFrames[word].maxY - layout.wordFrames[first].minY <= reach {
                stops[stops.count - 1].append(word)
            } else {
                stops.append([word])
            }
        }
        return stops
    }
}
