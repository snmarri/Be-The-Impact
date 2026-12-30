import Foundation
import AVFoundation

// الشخصية تنطق الصوت الممدود (مممم، آآآ، شششش)
// لو فيه ملف صوت مسجل في المشروع (sound_bear / sound_goat / sound_lion) نشغله،
// ولو ما فيه، الجهاز يقرأ الصوت بالقراءة الآلية مؤقتاً
final class SpeechService {
    private let synthesizer = AVSpeechSynthesizer()
    private var player: AVAudioPlayer?

    func speak(_ letter: ArabicLetter) {
        #if os(iOS)
        try? AVAudioSession.sharedInstance().setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
        try? AVAudioSession.sharedInstance().setActive(true)
        #endif

        synthesizer.stopSpeaking(at: .immediate)
        player?.stop()

        // 1) الصوت المسجل
        for ext in ["m4a", "mp3", "wav"] {
            if let url = Bundle.main.url(forResource: letter.soundFile, withExtension: ext),
               let sound = try? AVAudioPlayer(contentsOf: url) {
                player = sound
                sound.play()
                return
            }
        }

        // 2) القراءة الآلية (مؤقتاً لين نسجل الأصوات)
        let utterance = AVSpeechUtterance(string: letter.stretchedText)
        utterance.voice = AVSpeechSynthesisVoice(language: "ar-SA")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.45
        synthesizer.speak(utterance)
    }
}
