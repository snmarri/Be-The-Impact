//
//  MeemViewModel.swift
//  Be-The-Impact
//
//  Created by SAFIA  on 16/07/1448 AH.
//
import Foundation
import Observation

/// خطوات القصة. الرقم هو ترتيب الغرض: 0 القارب، 1 المفتاح، 2 المظلة
enum MeemStep: Equatable {
    case intro            // M1
    case find(Int)        // M2, M6, M10: وش تحتاج العنزة؟
    case listen(Int)      // M3, M7, M11: يسمع الحرف
    case recording(Int)   // M4, M8, M12: ينطق الحرف
    case got(Int)         // M5, M9: لقت الغرض
    case done             // M13
}

@MainActor
@Observable
final class MeemViewModel {
    let items = ["boat", "key", "umbrella"]

    private(set) var step: MeemStep = .intro
    private(set) var collected = 0
    private(set) var failedTries = 0

    private let speech = SpeechService()
    private let recorder = AudioRecorder()
    private let checker = SpeechChecker()

    /// الغرض المطلوب الحين
    var currentItem: Int? {
        switch step {
        case .find(let index), .listen(let index), .recording(let index): return index
        case .intro, .got, .done: return nil
        }
    }

    var isRecording: Bool {
        if case .recording = step { return true }
        return false
    }

    var isListening: Bool {
        if case .listen = step { return true }
        return false
    }

    /// شاشة السماع أو النطق (الخلفية غامقة)
    var isPracticing: Bool { isListening || isRecording }

    var isHappy: Bool {
        switch step {
        case .got, .done: return true
        case .intro, .find, .listen, .recording: return false
        }
    }

    /// تمطر وقت البحث عن المظلة
    var isRaining: Bool { currentItem == 2 }

    /// الزر الأخضر
    func next() {
        switch step {
        case .intro: step = .find(0)
        case .find(let index): step = .listen(index)
        case .got(let index): step = .find(index + 1)
        case .listen, .recording, .done: break
        }
    }

    /// زر المايك
    func startRecording() {
        guard case .listen(let index) = step else { return }
        step = .recording(index)
    }

    /// زر السماعة: الشخصية تنطق مَ
    func speak() {
        speech.speak(.meem)
    }

    /// زر المايك: يسجل ثانيتين، والمودل يتحقق
    func micTapped() async {
        guard isListening else { return }
        startRecording()
        guard let url = await recorder.record() else {
            finishRecording(success: true)   // ما فيه إذن مايك: ما نوقف الطفل
            return
        }
        let result = await checker.check(audio: url, letter: .meem)
        finishRecording(success: result.isCorrect)
    }

    func finishRecording(success: Bool) {
        guard case .recording(let index) = step else { return }
        guard success || failedTries >= 2 else {   // بعد ٣ محاولات يكمل
            failedTries += 1
            step = .listen(index)   // يسمع ويحاول مرة ثانية
            return
        }
        failedTries = 0
        collected = index + 1
        step = collected == items.count ? .done : .got(index)
    }
}


