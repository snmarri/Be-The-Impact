import SwiftUI
import Observation

enum DalStep { case intro, find, listen, record, reward, ending }

struct DalItem {
    let image: String           // فقاعة التفكير
    let doneImage: String       // بعد ما ياخذها (الشريط والأرض)
    let shadowImage: String     // ظل الإطار الفاضي
    let rewardBear: String
    let floorPosition: CGPoint?
}

@Observable
final class DalLessonViewModel {
    let items: [DalItem] = [
        DalItem(image: "bucket", doneImage: "bucket_honey", shadowImage: "bucket_shadow",
                rewardBear: "bear_honey",
                floorPosition: CGPoint(x: 0.35, y: 0.78)),
        DalItem(image: "notebook", doneImage: "notebook", shadowImage: "notebook_shadow",
                rewardBear: "bear_writing",
                floorPosition: CGPoint(x: 0.64, y: 0.80)),
        DalItem(image: "bike", doneImage: "bike", shadowImage: "bike_shadow",
                rewardBear: "bear_bike",
                floorPosition: nil)
    ]

    var step: DalStep = .intro
    var itemIndex = 0
    var isRecording = false
    var soundLevel: Double = 0
    var failedTries = 0

    // ترجع للخريطة الرئيسية
    var onExit: (() -> Void)?
    var onFinish: (() -> Void)?

    private let speech = SpeechService()
    private let recorder = AudioRecorder()
    private let checker = SpeechChecker()

    var currentItem: DalItem { items[itemIndex] }

    /// يد التعليم تطلع بس في أول إنجازين، عشان الطفل يعرف وين يضغط
    var showsTutorial: Bool { itemIndex < 2 }

    func hasStar(_ i: Int) -> Bool {
        switch step {
        case .ending: return true
        case .reward: return i <= itemIndex
        default:      return i < itemIndex
        }
    }

    func isCurrent(_ i: Int) -> Bool {
        (step == .find || step == .listen || step == .record) && i == itemIndex
    }

    var floorItems: [DalItem] {
        if step == .reward && itemIndex == items.count - 1 { return [] }
        return items.prefix(itemIndex).filter { $0.floorPosition != nil }
    }

    func startWorld()      { itemIndex = 0; step = .intro }
    func goFind()          { step = .find }
    func goListen()        { step = .listen }
    func goRecord()        { step = .record }
    func finishRecording() { failedTries = 0; step = .reward }
    func goMap()           { onExit?() }
    func finish()          { onFinish?() }

    /// زر السماعة: الشخصية تنطق دَ، وبعدها يروح للتسجيل
    func listenTapped() async {
        speech.speak(.dal)
        try? await Task.sleep(for: .seconds(1.2))
        goRecord()
    }

    /// زر المايك: يسجل ثانيتين، والمودل يتحقق
    func recordAndCheck() async {
        guard !isRecording else { return }
        isRecording = true
        defer { isRecording = false }

        defer { soundLevel = 0 }

        guard let url = await recorder.record(onLevel: { [weak self] level in
            self?.soundLevel = level
        }) else {
            finishRecording()
            return
        }
        let result = await checker.check(audio: url, letter: .dal)
        if result.isCorrect {
            finishRecording()
        } else {
            // غلط: يرجع يسمع ويحاول مرة ثانية، وبعد محاولتين يكمل حتى لو غلط
            failedTries += 1
            if failedTries >= 2 { finishRecording() } else { goListen() }
        }
    }

    func next() {
        if itemIndex + 1 < items.count {
            itemIndex += 1
            step = .find
        } else {
            step = .ending
        }
    }
}
