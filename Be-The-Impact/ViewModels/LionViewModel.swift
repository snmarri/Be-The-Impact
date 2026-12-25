//
//  LionViewModel.swift
//  Be-The-Impact
//
//  Created by Tasneem Awad on 15/07/1448 AH.
//

import Foundation
import Observation

@Observable
class LionViewModel {
    var step: LionStep = .dream
    var itemIndex = 0
    var listenCount = 0
    var earnedCount = 0
    var failedTries = 0
    var worldFinished = false

    let items = LionItem.all
    let listensNeeded = 3
    let triesBeforeHint = 2

    var currentItem: LionItem {
        items[itemIndex]
    }

    var isLastItem: Bool {
        itemIndex == items.count - 1
    }
    var shouldSuggestListening: Bool {
        failedTries >= triesBeforeHint
    }

    func isEarned(_ index: Int) -> Bool {
        index < earnedCount
    }

    func nextTapped() {
        switch step {
        case .dream:
            step = .find
        case .find:
            step = .listen
        case .got:
            if isLastItem {
                worldFinished = true
            } else {
                itemIndex += 1
                listenCount = 0
                step = .find
            }
        case .listen, .record:
            break
        }
    }

    func speakerTapped() {
        listenCount += 1
        if listenCount >= listensNeeded {
            step = .record
        }
    }

    func recordingFinished(success: Bool) {
        if success {
            earnedCount += 1
            failedTries = 0
            step = .got
        } else {
            failedTries += 1
        }
    }

    func backToListening() {
        failedTries = 0
        listenCount = listensNeeded - 1
        step = .listen
    }
    
    }

