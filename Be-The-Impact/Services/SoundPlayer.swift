//
//  SoundPlayer.swift
//  Be-The-Impact
//
//  يشغل صوت الغرض (باب، جرس...) في لعبة أصوات حولنا
//
import Foundation
import AVFoundation

final class SoundPlayer {
    private var player: AVAudioPlayer?

    init() {
        // الصوت يطلع حتى لو الجهاز على الصامت
        Task { await Self.prepareSession() }
    }

    /// يشغل صوت الغرض ويرجع مدته بالثواني (0 لو الملف مو موجود للحين)
    @discardableResult
    func play(_ item: SoundItem) -> Double {
        player?.stop()
        for ext in ["m4a", "mp3", "wav"] {
            if let url = Bundle.main.url(forResource: item.soundFile, withExtension: ext),
               let sound = try? AVAudioPlayer(contentsOf: url) {
                player = sound
                sound.play()
                return sound.duration
            }
        }
        return 0
    }

    func stop() {
        player?.stop()
    }

    /// تجهيز جلسة الصوت بعيد عن الـ main thread عشان الشاشة ما تعلق
    @concurrent
    nonisolated private static func prepareSession() async {
        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default)
        try? session.setActive(true)
        #endif
    }
}
