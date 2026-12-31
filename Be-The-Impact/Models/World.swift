import Foundation

// بيانات كل عالم: الكود واحد، والعوالم تختلف بالبيانات بس
struct World {
    let letter: LingSound
    let background: String
    let character: String      // بداية أسماء صور الشخصية، مثل "cub" ← cub_sad و cub_dance
    let items: [WorldItem]
}

extension World {
    static let lion = World(
        letter: .shh,
        background: "forest_night_soft",
        character: "cub",
        items: [
            // بالحبل: فانوس، وبالغيمة: الشجرة منورة بالفوانيس
            WorldItem(imageName: "lantern", bubbleImage: "tree"),
            WorldItem(imageName: "cake"),
            WorldItem(imageName: "plates")
        ]
    )

    // عالم الدب له شاشاته الخاصة (MmmLessonView)، وهذي بياناته للمرجع
    static let bear = World(
        letter: .mmm,
        background: "Bear background",
        character: "bear",
        items: [
            WorldItem(imageName: "wheel"),
            WorldItem(imageName: "seat"),
            WorldItem(imageName: "basket")
        ]
    )

    static let goat = World(
        letter: .aaa,
        background: "canal_soft",
        character: "goat",
        items: [
            WorldItem(imageName: "boat"),
            WorldItem(imageName: "key"),
            WorldItem(imageName: "oar")
        ]
    )

    static let all: [World] = [.bear, .goat, .lion]
}
