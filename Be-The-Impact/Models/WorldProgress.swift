//
//  WorldProgress.swift
//  Be-The-Impact
//
//  Created by SAFIA  on 14/07/1448 AH.
//
import Foundation
import SwiftData

@Model
final class WorldProgress {
    var letterRaw: String = ""
    var completedSteps: Int = 0
    var isUnlocked: Bool = false
    var isCompleted: Bool = false

    init(letter: ArabicLetter, isUnlocked: Bool = false) {
        self.letterRaw = letter.rawValue
        self.isUnlocked = isUnlocked
    }
}
