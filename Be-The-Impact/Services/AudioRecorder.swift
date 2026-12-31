import Foundation
import AVFoundation

// يسجل صوت الطفل في ملف مؤقت عشان SpeechChecker يحلله
final class AudioRecorder {
    private var recorder: AVAudioRecorder?

    private var fileURL: URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("child_letter.wav")
    }

    /// يطلب إذن المايك (مرة وحدة بس، أول مرة)
    func requestPermission() async -> Bool {
        await AVAudioApplication.requestRecordPermission()
    }

    /// يسجل لمدة محددة ويرجع رابط الملف
    /// onLevel: يرجع قوة الصوت (0 هادي ← 1 عالي) كل شوي، عشان أعمدة الصوت تتحرك مع صوت الطفل
    func record(seconds: Double = 2.0, onLevel: ((Double) -> Void)? = nil) async -> URL? {
        guard await requestPermission() else { return nil }

        do {
            // تجهيز المايك يصير بالخلفية عشان الشاشة ما تعلق
            let recorder = try await Self.startRecorder(url: fileURL)
            self.recorder = recorder

            // كل 0.05 ثانية نقيس قوة الصوت
            let steps = Int(seconds / 0.05)
            for _ in 0..<steps {
                try await Task.sleep(for: .seconds(0.05))
                recorder.updateMeters()
                let decibels = Double(recorder.averagePower(forChannel: 0))
                // -45 أو أقل = هدوء (0)، -5 أو أعلى = صوت عالي (1)
                let level = min(1, max(0, (decibels + 45) / 40))
                onLevel?(level)
            }

            recorder.stop()
            onLevel?(0)
            self.recorder = nil
            return fileURL
        } catch {
            recorder?.stop()
            recorder = nil
            return nil
        }
    }

    /// يجهز جلسة الصوت ويبدأ التسجيل بعيد عن الـ main thread
    @concurrent
    nonisolated private static func startRecorder(url: URL) async throws -> AVAudioRecorder {
        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
        try? session.setActive(true)
        #endif

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatLinearPCM),
            AVSampleRateKey: 16_000,
            AVNumberOfChannelsKey: 1,
            AVLinearPCMBitDepthKey: 16,
            AVLinearPCMIsFloatKey: false
        ]

        let recorder = try AVAudioRecorder(url: url, settings: settings)
        recorder.isMeteringEnabled = true
        recorder.record()
        return recorder
    }
}
