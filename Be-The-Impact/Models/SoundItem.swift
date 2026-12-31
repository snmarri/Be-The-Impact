//
//  SoundItem.swift
//  Be-The-Impact
//
//  أغراض البيت اللي لها صوت (لعبة أصوات حولنا)
//
import Foundation

/// كل غرض له صورة في Assets وملف صوت في المشروع
enum SoundItem: String, CaseIterable, Identifiable {
    case door, bell, spoons, tap

    var id: String { rawValue }

    /// اسم الصورة في Assets: item_door, item_bell ...
    /// لو الصورة ما انضافت للحين، يطلع مكانها علامة ؟
    var imageName: String { "item_\(rawValue)" }

    /// اسم ملف الصوت: sound_door.m4a (أو mp3 أو wav)
    var soundFile: String { "sound_\(rawValue)" }

    /// اسم الغرض (لـ VoiceOver)
    var name: String {
        switch self {
        case .door:   return "باب"
        case .bell:   return "جرس"
        case .spoons: return "ملاعق"
        case .tap:    return "حنفية"
        }
    }
}
