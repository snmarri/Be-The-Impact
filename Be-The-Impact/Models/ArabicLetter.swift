//
//  ArabicLetter.swift
//  Be-The-Impact
//
//  Created by SAFIA  on 14/07/1448 AH.
//
import Foundation

enum ArabicLetter: String, CaseIterable, Codable {
    case dal = "د"
    case meem = "م"
    case sheen = "ش"

    // اللي تنطقه الشخصية (بالفتحة عشان ما ينقرا اسم الحرف)
    var spokenText: String { rawValue + "َ" }

    // العالم اللي بعده
    var next: ArabicLetter? {
        switch self {
        case .dal: return .meem
        case .meem: return .sheen
        case .sheen: return nil
        }
    }
}
