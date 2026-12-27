import Foundation
import Observation

@Observable
final class WorldViewModel {
    let world: World

    var step: WorldStep = .dream
    var itemIndex = 0
    var listenCount = 0
    var earnedCount = 0
    var failedTries = 0
    var worldFinished = false
    var isRecording = false
    var soundLevel: Double = 0
    var lastHeardLetter: ArabicLetter?

    let listensNeeded = 1
    let triesBeforeHint = 1
    let triesBeforeMovingOn = 2

    // يتنادى لما الطفل يكسب أداة أو يخلص العالم (للحفظ)
    var onItemEarned: ((Int) -> Void)?
    var onWorldFinished: (() -> Void)?

    private let speech = SpeechService()
    private let recorder = AudioRecorder()
    private let checker = SpeechChecker()

    init(world: World) {
        self.world = world
    }

    var items: [WorldItem] { world.items }
    var currentItem: WorldItem { items[itemIndex] }
    var isLastItem: Bool { itemIndex == items.count - 1 }
    var isFocusStep: Bool { step == .listen || step == .record }
    var shouldSuggestListening: Bool { failedTries >= triesBeforeHint }

    func isEarned(_ index: Int) -> Bool {
        index < earnedCount
    }

    func nextTapped() {
        switch step {
        case .dream:
            step = .find
        case .find:
            step = .listen
        case .got:
            if isLastItem {
                worldFinished = true
                onWorldFinished?()
            } else {
                itemIndex += 1
                listenCount = 0
                step = .find
            }
        case .listen, .record:
            break
        }
    }

    /// زر السماعة: الشخصية تنطق الحرف، وبعدها يروح للمايك (نفس عالم الدب)
    func speakerTapped() async {
        guard step == .listen else { return }
        speech.speak(world.letter)
        listenCount += 1
        try? await Task.sleep(for: .seconds(1.2))
        if step == .listen && listenCount >= listensNeeded {
            step = .record
        }
    }

    /// الطفل ضغط المايك: نسجل، والمودل يتحقق
    func micTapped() async {
        guard !isRecording else { return }
        isRecording = true
        defer { isRecording = false }

        defer { soundLevel = 0 }

        guard let url = await recorder.record(onLevel: { [weak self] level in
            self?.soundLevel = level
        }) else {
            // ما فيه إذن مايك أو صار خطأ: ما نوقف الطفل
            recordingFinished(success: true)
            return
        }
        let result = await checker.check(audio: url, letter: world.letter)
        lastHeardLetter = result.heardLetter
        recordingFinished(success: result.isCorrect)
    }

    func recordingFinished(success: Bool) {
        if success {
            earnItem()
        } else {
            // غلط: يرجع يسمع ويحاول مرة ثانية، وبعد محاولتين يكمل حتى لو غلط
            failedTries += 1
            if failedTries >= triesBeforeMovingOn {
                earnItem()
            } else {
                listenCount = 0
                step = .listen
            }
        }
    }

    func backToListening() {
        failedTries = 0
        listenCount = listensNeeded - 1
        step = .listen
    }

    private func earnItem() {
        earnedCount += 1
        failedTries = 0
        step = .got
        onItemEarned?(earnedCount)
    }
}
