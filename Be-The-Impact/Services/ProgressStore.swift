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

    func isWorldUnlocked(_ letter: LingSound) -> Bool {
        let raw = letter.rawValue
        let descriptor = FetchDescriptor<WorldProgress>(
            predicate: #Predicate { $0.letterRaw == raw && $0.isUnlocked }
        )
        return ((try? context.fetchCount(descriptor)) ?? 0) > 0
    }

    func completeStep(_ step: Int, in letter: LingSound) {
        guard let world = world(for: letter) else { return }
        world.completedSteps = max(world.completedSteps, step)
        save()
    }

    func completeWorld(_ letter: LingSound) {
        world(for: letter)?.isCompleted = true
        if let next = letter.next {
            world(for: next)?.isUnlocked = true
        }
        save()
    }

    /// كم عالم خلص (الخريطة تبدأ من هنا لما ينفتح التطبيق)
    var completedCount: Int {
        let descriptor = FetchDescriptor<WorldProgress>(
            predicate: #Predicate { $0.isCompleted }
        )
        let worlds = (try? context.fetch(descriptor)) ?? []
        // لو فيه نسخ مكررة، نعد كل حرف مرة وحدة
        return min(Set(worlds.map(\.letterRaw)).count, LingSound.allCases.count)
    }

    /// خلص كل العوالم: يرجع كل شي من البداية
    func resetAll() {
        let worlds = (try? context.fetch(FetchDescriptor<WorldProgress>())) ?? []
        for world in worlds {
            world.completedSteps = 0
            world.isCompleted = false
            world.isUnlocked = world.letterRaw == LingSound.mmm.rawValue
        }
        save()
    }

    // MARK: - داخلي

    private func world(for letter: LingSound) -> WorldProgress? {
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
        let worlds = (try? context.fetch(FetchDescriptor<WorldProgress>())) ?? []
        let valid = Set(LingSound.allCases.map(\.rawValue))

        // حفظ قديم بأسماء الحروف (د، م، ش): نمسحه
        for world in worlds where !valid.contains(world.letterRaw) {
            context.delete(world)
        }

        // نضيف أي صوت ما له حفظ
        let saved = Set(worlds.map(\.letterRaw))
        for sound in LingSound.allCases where !saved.contains(sound.rawValue) {
            context.insert(WorldProgress(letter: sound, isUnlocked: sound == .mmm))
        }
        save()
    }

    private func save() {
        try? context.save()
    }
}
