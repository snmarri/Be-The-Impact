//
//  SoundCardsViewModel.swift
//  Be-The-Impact
//
//  منطق لعبة أصوات حولنا:
//  1) التعلم: يقلب الكروت الأربعة ويسمع صوت كل غرض
//  2) المستوى الأول: يسمع صوت ويختار من كرتين
//  3) المستوى الثاني: يسمع صوت ويختار من ثلاث كروت
//
import Foundation
import Observation

enum SoundGameStep: Equatable {
    case learn                              // يقلب الكروت ويسمع
    case choose(level: Int, round: Int)     // level 1 = كرتين، level 2 = ثلاث كروت
    case done                               // خلص اللعبة
}

@MainActor
@Observable
final class SoundCardsViewModel {
    /// الكروت الأربعة في التعلم
    let items: [SoundItem] = SoundItem.allCases
    /// كم مرة يختار في كل مستوى
    let roundsPerLevel = 3

    private(set) var step: SoundGameStep = .learn

    // التعلم
    private(set) var flipped: SoundItem?            // الكرت المقلوب الحين
    private(set) var heard: Set<SoundItem> = []     // الأصوات اللي سمعها

    // الاختيار
    private(set) var options: [SoundItem] = []      // الكروت اللي قدامه
    private(set) var target: SoundItem?             // صاحب الصوت
    private(set) var correct: SoundItem?            // الكرت الصح بعد ما يختاره (يتوهج)
    private(set) var shakes: [SoundItem: Int] = [:] // كل غلط يهز الكرت

    private let player = SoundPlayer()
    private var task: Task<Void, Never>?

    /// القطة تفرح لما يختار صح أو يخلص
    var isHappy: Bool { correct != nil || step == .done }

    // MARK: - التعلم

    /// يقلب الكرت ويشغل صوته. لما يسمع الأربعة ينتقل للمستوى الأول
    func tapLearnCard(_ item: SoundItem) {
        guard step == .learn else { return }
        flipped = item
        heard.insert(item)
        let duration = player.play(item)

        guard heard.count == items.count else { return }
        task?.cancel()
        task = Task {
            try? await Task.sleep(for: .seconds(max(duration, 1.5) + 1.0))
            guard !Task.isCancelled else { return }
            startRound(level: 1, round: 1)
        }
    }

    // MARK: - الاختيار

    private func startRound(level: Int, round: Int) {
        let count = level == 1 ? 2 : 3
        let picked = Array(items.shuffled().prefix(count))
        options = picked
        target = picked.randomElement()
        correct = nil
        flipped = nil
        step = .choose(level: level, round: round)

        // يشغل الصوت لحاله بعد ما تطلع الكروت
        task?.cancel()
        task = Task {
            try? await Task.sleep(for: .seconds(0.8))
            guard !Task.isCancelled else { return }
            playTarget()
        }
    }

    /// زر السماعة: يعيد الصوت
    func playTarget() {
        guard let target, correct == nil else { return }
        player.play(target)
    }

    /// الطفل ضغط كرت
    func choose(_ item: SoundItem) {
        guard case .choose(let level, let round) = step, correct == nil, let target else { return }

        guard item == target else {
            // غلط: الكرت يهتز ويعيد الصوت
            shakes[item, default: 0] += 1
            task?.cancel()
            task = Task {
                try? await Task.sleep(for: .seconds(0.7))
                guard !Task.isCancelled else { return }
                playTarget()
            }
            return
        }

        // صح: الكرت يميل ويتوهج، وبعدين الجولة اللي بعدها
        correct = item
        task?.cancel()
        task = Task {
            try? await Task.sleep(for: .seconds(1.8))
            guard !Task.isCancelled else { return }
            if round < roundsPerLevel {
                startRound(level: level, round: round + 1)
            } else if level == 1 {
                startRound(level: 2, round: 1)
            } else {
                step = .done
            }
        }
    }

    /// يلعب من جديد
    func restart() {
        task?.cancel()
        player.stop()
        heard = []
        flipped = nil
        options = []
        target = nil
        correct = nil
        shakes = [:]
        step = .learn
    }

    func stop() {
        task?.cancel()
        player.stop()
    }
}
