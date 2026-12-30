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
    var holdProgress: Double = 0      // كم امتلأ خط الصوت وقت الطفل يمد الصوت (0 ← 1)
    private var voicedTime = 0.0
    var lastHeardLetter: ArabicLetter?

    let listensNeeded = 1
    let triesBeforeHint = 1
    let triesBeforeMovingOn = 2
    let holdSeconds = 1.5             // الطفل لازم يمد الصوت ثانية ونص تقريباً
    let voiceLevel = 0.25             // أعلى من كذا = الطفل يتكلم

    // يتنادى لما الطفل يكسب أداة أو يخلص العالم (للحفظ)
    var onItemEarned: ((Int) -> Void)?
    var onWorldFinished: (() -> Void)?

    private let speech = SpeechService()
    private let recorder = AudioRecorder()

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
        // الصوت ممدود، فنستنى لين يخلص قبل ما نروح للمايك
        try? await Task.sleep(for: .seconds(2.2))
        if step == .listen && listenCount >= listensNeeded {
            step = .record
        }
    }

    /// الطفل ضغط المايك: نسجل، ونحسب كم ثانية مد الصوت
    /// خط الصوت يمتلي وهو يمد، ولو مده ثانية ونص = صح
    func micTapped() async {
        guard !isRecording else { return }
        isRecording = true
        holdProgress = 0
        voicedTime = 0
        defer { isRecording = false }
        defer { soundLevel = 0 }

        let url = await recorder.record(seconds: 2.5, onLevel: { [weak self] level in
            self?.heard(level)
        })
        guard url != nil else {
            // ما فيه إذن مايك أو صار خطأ: ما نوقف الطفل
            recordingFinished(success: true)
            return
        }
        recordingFinished(success: holdProgress >= 1)
    }

    /// يتنادى كل 0.05 ثانية وقت التسجيل
    private func heard(_ level: Double) {
        soundLevel = level
        if level > voiceLevel { voicedTime += 0.05 }
        holdProgress = min(1, voicedTime / holdSeconds)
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
