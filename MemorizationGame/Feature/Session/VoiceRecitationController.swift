import AVFoundation
import Observation

@MainActor
@Observable
final class VoiceRecitationController {
    enum State: Equatable {
        case idle
        case preparingModel
        case listening
        case micDenied
        case failed
    }

    private(set) var state: State = .idle {
        didSet { RecitationTrace.emit("state", "\(oldValue) -> \(state)") }
    }
    private(set) var cursorIndex: Int?
    var onWordsMatched: (([Int]) -> Void)?
    var onMiss: ((Int) -> Void)?
    var onWordShown: ((Int) -> Void)?
    var onCompleted: (() -> Void)?

    private let capture = AudioCapture()
    private var listener: ConformerRecitation?
    private var owed: Set<Int> = []
    private var reached = 0
    private var endWord = 0
    private var misses: [Int: Int] = [:]
    private var endGrace: Task<Void, Never>?

    private static let missesBeforeShowing = 2
    private static let pauseAtEnd = Duration.seconds(1.5)
    private static let quietBeforeFinishing = Duration.seconds(5)

    var isListening: Bool { state == .listening }

    #if DEBUG
    func stageListeningForCapture(cursor: Int?) {
        state = .listening
        cursorIndex = cursor
    }
    #endif

    func prepare() {
        ConformerRecitation.preload()
    }

    func start(words: [String], hiddenIndices: [Int], span: Range<Int>) async {
        let startWord = span.lowerBound
        RecitationTrace.begin()
        RecitationTrace.emit("start", "words=\(words.count) span=\(span) hidden=\(hiddenIndices)")
        guard !hiddenIndices.isEmpty else { return }
        guard state == .idle || state == .failed || state == .micDenied else { return }
        guard await Self.micPermissionGranted() else {
            state = .micDenied
            return
        }
        state = .preparingModel
        do {
            let listener = try await ConformerRecitation.make(
                words: words,
                hidden: hiddenIndices,
                start: startWord,
                onCredits: { [weak self] in self?.credit($0) },
                onFlash: { [weak self] in self?.flash($0) }
            )
            guard state == .preparingModel else { return }
            self.listener = listener
            owed = Set(hiddenIndices)
            misses = [:]
            reached = startWord
            endWord = min(span.upperBound, words.count)
            cursorIndex = startWord
            try await capture.start(feeding: listener)
            guard state == .preparingModel else { return }
            state = .listening
        } catch {
            RecitationTrace.emit("start", "FAILED \(error)")
            state = .failed
            teardown()
        }
    }

    func updateHiddenIndices(_ hiddenIndices: [Int]) {
        guard state == .listening, let listener else { return }
        listener.updateHidden(hiddenIndices)
        owed = Set(hiddenIndices)
        advance()
    }

    func reveal(_ index: Int) -> Bool {
        guard state == .listening, owed.contains(index) else { return false }
        show(index)
        return true
    }

    func hasPassed(_ index: Int) -> Bool {
        index < reached
    }

    func stop() {
        guard state != .idle else { return }
        if state != .micDenied { state = .idle }
        teardown()
    }

    private func credit(_ indices: [Int]) {
        if let furthest = indices.max() { reached = max(reached, furthest + 1) }
        let fresh = indices.filter { owed.contains($0) }
        if !fresh.isEmpty {
            owed.subtract(fresh)
            onWordsMatched?(fresh)
        }
        advance()
    }

    private func advance() {
        guard state == .listening else { return }
        cursorIndex = min(reached, endWord - 1)
        let atEnd = reached >= endWord
        switch (atEnd, owed.isEmpty) {
        case (true, true): finish()
        case (true, false): finishAfter(Self.pauseAtEnd)
        case (false, true): finishAfter(Self.quietBeforeFinishing)
        case (false, false): endGrace?.cancel()
        }
    }

    private func finishAfter(_ wait: Duration) {
        endGrace?.cancel()
        endGrace = Task { [weak self] in
            try? await Task.sleep(for: wait)
            guard !Task.isCancelled, let self, self.state == .listening else { return }
            self.finish()
        }
    }

    private func finish() {
        let skipped = owed.sorted()
        RecitationTrace.emit("voice", "finished at \(reached)/\(endWord), showing skipped \(skipped)")
        owed = []
        skipped.forEach { onWordShown?($0) }
        stop()
        onCompleted?()
    }

    private func flash(_ index: Int) {
        guard state == .listening, owed.contains(index) else { return }
        onMiss?(index)
        misses[index, default: 0] += 1
        guard misses[index, default: 0] >= Self.missesBeforeShowing else { return }
        show(index)
    }

    private func show(_ index: Int) {
        owed.remove(index)
        listener?.updateHidden(Array(owed))
        onWordShown?(index)
        advance()
    }

    private func teardown() {
        endGrace?.cancel()
        endGrace = nil
        listener?.finish()
        listener = nil
        capture.stop()
        cursorIndex = nil
    }

    private static func micPermissionGranted() async -> Bool {
        switch AVAudioApplication.shared.recordPermission {
        case .granted: return true
        case .denied: return false
        default: return await AVAudioApplication.requestRecordPermission()
        }
    }
}
