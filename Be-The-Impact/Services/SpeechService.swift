import Foundation
import AVFoundation

// الشخصية تنطق الحرف (بالفتحة عشان ما ينقرا اسم الحرف)
final class SpeechService {
    private let synthesizer = AVSpeechSynthesizer()

    func speak(_ letter: ArabicLetter) {
        #if os(iOS)
        try? AVAudioSession.sharedInstance().setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
        try? AVAudioSession.sharedInstance().setActive(true)
        #endif

        synthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: letter.spokenText)
        utterance.voice = AVSpeechSynthesisVoice(language: "ar-SA")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.45
        synthesizer.speak(utterance)
    }
}
