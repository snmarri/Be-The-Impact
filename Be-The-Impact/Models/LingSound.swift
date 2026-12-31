//
//  LingSound.swift
//  Be-The-Impact
//
//  Created by SAFIA  on 14/07/1448 AH.
//
//  أصوات لينق اللي في التطبيق: كل صوت له عالم
//  mmm (مممم) = الدب، aaa (آآآ) = العنزة، shh (شششش) = الشبل
//
import Foundation

enum LingSound: String, CaseIterable, Codable {
    case mmm
    case aaa
    case shh

    // اسم الصوت في المودل (نفس أسماء مجلدات الداتا)
    // ⚠️ المودل الحالي متدرب على dal/meem/sheen، غيروها لما تدربون المودل الجديد على أصوات لينق
    var modelLabel: String {
        switch self {
        case .mmm: return "dal"
        case .aaa: return "meem"
        case .shh: return "sheen"
        }
    }

    // العالم اللي بعده
    var next: LingSound? {
        switch self {
        case .mmm: return .aaa
        case .aaa: return .shh
        case .shh: return nil
        }
    }
}
