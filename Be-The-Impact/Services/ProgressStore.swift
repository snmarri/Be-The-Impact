//
//  ProgressStore.swift
//  Be-The-Impact
//
//  Created by SAFIA  on 14/07/1448 AH.
//
import Foundation
import SwiftData
import Observation

@Observable
final class ProgressStore {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
        createWorldsIfNeeded()
    }

    // MARK: - للبنات

    func isWorldUnlocked(_ letter: ArabicLetter) -> Bool {
        let raw = letter.rawValue
        let descriptor = FetchDescriptor<WorldProgress>(
            predicate: #Predicate { $0.letterRaw == raw && $0.isUnlocked }
        )
        return ((try? context.fetchCount(descriptor)) ?? 0) > 0
    }

    func completeStep(_ step: Int, in letter: ArabicLetter) {
        guard let world = world(for: letter) else { return }
        world.completedSteps = max(world.completedSteps, step)
        save()
    }

    func completeWorld(_ letter: ArabicLetter) {
        world(for: letter)?.isCompleted = true
        if let next = letter.next {
            world(for: next)?.isUnlocked = true
        }
        save()
    }

    // MARK: - داخلي

    private func world(for letter: ArabicLetter) -> WorldProgress? {
        let raw = letter.rawValue
        let descriptor = FetchDescriptor<WorldProgress>(
            predicate: #Predicate { $0.letterRaw == raw }
        )
        let matches = (try? context.fetch(descriptor)) ?? []
        // لو فيه نسخ مكررة من iCloud، ناخذ اللي فيها أكثر تقدم
        return matches.max { first, second in
            (first.isCompleted ? 1 : 0, first.completedSteps) <
            (second.isCompleted ? 1 : 0, second.completedSteps)
        }
    }

    private func createWorldsIfNeeded() {
        let existing = (try? context.fetchCount(FetchDescriptor<WorldProgress>())) ?? 0
        guard existing == 0 else { return }
        for letter in ArabicLetter.allCases {
            context.insert(WorldProgress(letter: letter, isUnlocked: letter == .dal))
        }
        save()
    }

    private func save() {
        try? context.save()
    }
}
