import SwiftUI
import Observation

enum DalStep { case map, intro, find, listen, record, reward, ending }

struct DalItem {
    let image: String
    let rewardBear: String
    let floorPosition: CGPoint?
}

@Observable
final class DalLessonViewModel {
    let items: [DalItem] = [
        DalItem(image: "item_bucket",   rewardBear: "bear_bucket", floorPosition: CGPoint(x: 0.35, y: 0.78)),
        DalItem(image: "item_notebook", rewardBear: "bear_draw",   floorPosition: CGPoint(x: 0.64, y: 0.80)),
        DalItem(image: "item_bike",     rewardBear: "bear_bike",   floorPosition: nil)
    ]

    var step: DalStep = .map
    var itemIndex = 0

    var currentItem: DalItem { items[itemIndex] }

    func hasStar(_ i: Int) -> Bool {
        switch step {
        case .ending: return true
        case .reward: return i <= itemIndex
        default:      return i < itemIndex
        }
    }

    func isCurrent(_ i: Int) -> Bool {
        (step == .find || step == .listen || step == .record) && i == itemIndex
    }

    var floorItems: [DalItem] {
        if step == .reward && itemIndex == items.count - 1 { return [] }
        return items.prefix(itemIndex).filter { $0.floorPosition != nil }
    }

    func startWorld()      { itemIndex = 0; step = .intro }
    func goFind()          { step = .find }
    func goListen()        { step = .listen }
    func goRecord()        { step = .record }
    func finishRecording() { step = .reward }
    func goMap()           { step = .map }

    func next() {
        if itemIndex + 1 < items.count {
            itemIndex += 1
            step = .find
        } else {
            step = .ending
        }
    }
}
