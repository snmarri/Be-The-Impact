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
    func record(seconds: Double = 2.0) async -> URL? {
        guard await requestPermission() else { return nil }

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

        do {
            let recorder = try AVAudioRecorder(url: fileURL, settings: settings)
            self.recorder = recorder
            recorder.record()
            try await Task.sleep(for: .seconds(seconds))
            recorder.stop()
            self.recorder = nil
            return fileURL
        } catch {
            recorder?.stop()
            recorder = nil
            return nil
        }
    }
}
