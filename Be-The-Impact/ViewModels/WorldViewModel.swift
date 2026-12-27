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
    var lastHeardLetter: ArabicLetter?

    let listensNeeded = 3
    let triesBeforeHint = 2
    let triesBeforeMovingOn = 3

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

    func speakerTapped() {
        speech.speak(world.letter)
        listenCount += 1
        if listenCount >= listensNeeded {
            step = .record
        }
    }

    /// الطفل ضغط المايك: نسجل، والمودل يتحقق
    func micTapped() async {
        guard !isRecording else { return }
        isRecording = true
        defer { isRecording = false }

        guard let url = await recorder.record() else {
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
            failedTries += 1
            // بعد ٣ محاولات يكمل، عشان الطفل ما يزهق
            if failedTries >= triesBeforeMovingOn {
                earnItem()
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
