import SwiftUI
import Observation

enum DalStep { case intro, find, listen, record, reward, ending }

struct DalItem {
    let image: String           // فقاعة التفكير
    let doneImage: String       // بعد ما ياخذها (الشريط)
    let shadowImage: String     // ظل الإطار الفاضي
    let rewardBear: String
    let floorPosition: CGPoint?
}

@Observable
final class DalLessonViewModel {
    // القصة: سيكل الدب خربان. ناقصه العجلة والكرسي والسلة
    // الطفل يساعده يلقاها، وكل قطعة تركب في السيكل، وبعدها يروح لجدته
    let items: [DalItem] = [
        DalItem(image: "wheel", doneImage: "wheel", shadowImage: "wheel_shadow",
                rewardBear: "bear", floorPosition: nil),
        DalItem(image: "seat", doneImage: "seat", shadowImage: "seat_shadow",
                rewardBear: "bear", floorPosition: nil),
        DalItem(image: "basket", doneImage: "basket", shadowImage: "basket_shadow",
                rewardBear: "bear", floorPosition: nil)
    ]

    // صور السيكل وهو ينصلح خطوة خطوة (نفس المقاس، فتتبدل بمكانها)
    let bikeStages = ["bike_broken", "bike_no_seat", "bike_no_basket", "bike"]

    // وين تركب كل قطعة على صورة السيكل (نسبة من عرض وطول الصورة)
    let partPositions: [CGPoint] = [
        CGPoint(x: 0.82, y: 0.725),   // العجلة الأمامية
        CGPoint(x: 0.36, y: 0.33),    // الكرسي (مع العمود)
        CGPoint(x: 0.81, y: 0.29)     // السلة
    ]

    var step: DalStep = .intro
    var itemIndex = 0
    var isRecording = false
    var soundLevel: Double = 0
    var holdProgress: Double = 0      // كم امتلأ خط الصوت وقت الطفل يمد الصوت (0 ← 1)
    var failedTries = 0

    let holdSeconds = 1.5             // الطفل لازم يمد الصوت ثانية ونص تقريباً
    let voiceLevel = 0.25             // أعلى من كذا = الطفل يتكلم
    private var voicedTime = 0.0

    // ترجع للخريطة الرئيسية
    var onExit: (() -> Void)?
    var onFinish: (() -> Void)?

    private let speech = SpeechService()
    private let recorder = AudioRecorder()

    var currentItem: DalItem { items[itemIndex] }

    /// يد التعليم تطلع بس في أول إنجازين، عشان الطفل يعرف وين يضغط
    var showsTutorial: Bool { itemIndex < 2 }

    /// كم قطعة ركبت في السيكل
    var fixedParts: Int {
        switch step {
        case .ending: return items.count
        case .reward: return itemIndex + 1
        default:      return itemIndex
        }
    }

    var bikeImage: String { bikeStages[fixedParts] }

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

    // ما فيه أغراض على الأرض في قصة السيكل (القطع تركب في السيكل)
    var floorItems: [DalItem] {
        items.prefix(itemIndex).filter { $0.floorPosition != nil }
    }

    func startWorld()      { itemIndex = 0; step = .intro }
    func goFind()          { step = .find }
    func goListen()        { step = .listen }
    func goRecord()        { holdProgress = 0; step = .record }
    func finishRecording() { failedTries = 0; step = .reward }
    func goMap()           { onExit?() }
    func finish()          { onFinish?() }

    /// زر السماعة: الشخصية تنطق مممم، وبعدها يروح للمايك
    func listenTapped() async {
        speech.speak(.dal)
        // الصوت ممدود، فنستنى لين يخلص
        try? await Task.sleep(for: .seconds(2.2))
        goRecord()
    }

    /// زر المايك: نسجل، ونحسب كم ثانية مد الطفل الصوت
    /// خط الصوت يمتلي وهو يمد، ولو مده ثانية ونص = صح
    func recordAndCheck() async {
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
            finishRecording()
            return
        }
        if holdProgress >= 1 {
            finishRecording()
        } else {
            // ما مده كفاية: يرجع يسمع ويحاول مرة ثانية، وبعد محاولتين يكمل
            failedTries += 1
            if failedTries >= 2 { finishRecording() } else { goListen() }
        }
    }

    /// يتنادى كل 0.05 ثانية وقت التسجيل
    private func heard(_ level: Double) {
        soundLevel = level
        if level > voiceLevel { voicedTime += 0.05 }
        holdProgress = min(1, voicedTime / holdSeconds)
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
