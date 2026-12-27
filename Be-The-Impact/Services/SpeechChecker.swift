//
//  SpeechChecker.swift
//  Be-The-Impact
//
//  Created by SAFIA  on 14/07/1448 AH.
//
import Foundation
import SoundAnalysis
import CoreML

struct CheckResult {
    let isCorrect: Bool
    let heardLetter: ArabicLetter?   // الحرف اللي سمعه المودل
    let confidence: Double           // من 0 إلى 1
}

final class SpeechChecker {
    private let model: MLModel?
    private let minimumConfidence = 0.5

    init() {
        if let url = Bundle.main.url(forResource: "LetterClassifier", withExtension: "mlmodelc") {
            model = try? MLModel(contentsOf: url)
        } else {
            model = nil
        }
    }

    /// يتحقق هل الطفل نطق الحرف المطلوب في ملف الصوت
    func check(audio: URL, letter: ArabicLetter) async -> CheckResult {
        // لو المودل ما اشتغل، ما نوقف الطفل
        guard let model else {
            return CheckResult(isCorrect: true, heardLetter: letter, confidence: 1)
        }

        // التحليل يصير برا الـ Main thread عشان الشاشة ما تعلق
        let result = await Task.detached(priority: .userInitiated) {
            Self.classify(audio: audio, model: model)
        }.value

        guard let (label, confidence) = result else {
            return CheckResult(isCorrect: false, heardLetter: nil, confidence: 0)
        }
        let heard = ArabicLetter.allCases.first { $0.modelLabel == label }
        let isCorrect = heard == letter && confidence >= minimumConfidence
        return CheckResult(isCorrect: isCorrect, heardLetter: heard, confidence: confidence)
    }

    nonisolated private static func classify(audio: URL, model: MLModel) -> (String, Double)? {
        do {
            let analyzer = try SNAudioFileAnalyzer(url: audio)
            let request = try SNClassifySoundRequest(mlModel: model)
            let collector = ResultsCollector()
            try analyzer.add(request, withObserver: collector)
            analyzer.analyze() // يخلص قبل ما يكمل السطر اللي بعده
            return collector.best
        } catch {
            return nil
        }
    }
}

nonisolated private final class ResultsCollector: NSObject, SNResultsObserving {
    private var totals: [String: Double] = [:]
    private var windowCount = 0

    var best: (String, Double)? {
        guard windowCount > 0, let top = totals.max(by: { $0.value < $1.value }) else { return nil }
        return (top.key, top.value / Double(windowCount))
    }

    func request(_ request: SNRequest, didProduce result: SNResult) {
        guard let result = result as? SNClassificationResult else { return }
        windowCount += 1
        for item in result.classifications where item.identifier != "background" {
            totals[item.identifier, default: 0] += item.confidence
        }
    }

    func request(_ request: SNRequest, didFailWithError error: Error) {}
    func requestDidComplete(_ request: SNRequest) {}
}
