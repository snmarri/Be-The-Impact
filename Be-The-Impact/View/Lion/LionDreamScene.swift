import SwiftUI

// حلم الشبل (نفس تصميم عالم الشبل)
struct LionDreamScene: View {
    var body: some View {
        ZStack(alignment: .topLeading) {
            Image("tree_dark")
                .resizable().scaledToFit()
                .place(x: 330, y: 140, width: 420, height: 555)
                .accessibilityHidden(true)

            Image("cub_sad")
                .resizable().scaledToFit()
                .alive(sad: true)
                .place(x: 820, y: 560, width: 230, height: 322)
                .accessibilityLabel("الشبل حزين")

            Image("cat_point")
                .resizable().scaledToFit()
                .alive()
                .catTilt()
                .place(x: 40, y: 600, width: 250, height: 359)
                .accessibilityLabel("القطة تأشر")

            cloud
        }
    }

    var cloud: some View {
        ZStack(alignment: .topLeading) {
            CloudShape()
                .fill(.white)
                .shadow(color: .black.opacity(0.15), radius: 10, y: 4)
                .place(x: 690, y: 214, width: 460, height: 316)

            Circle().fill(.white).place(x: 876, y: 516, width: 28, height: 28)
            Circle().fill(.white).place(x: 862, y: 552, width: 16, height: 16)

            Image("tree").resizable().scaledToFit()
                .place(x: 810, y: 272, width: 110, height: 160)

            Ellipse().fill(worldCoral)
                .place(x: 790, y: 432, width: 300, height: 30)

            Image("goat").resizable().scaledToFit()
                .place(x: 790, y: 342, width: 74, height: 106)
            Image("bunny").resizable().scaledToFit()
                .place(x: 866, y: 378, width: 40, height: 74)
            Image("cake").resizable().scaledToFit()
                .place(x: 912, y: 354, width: 76, height: 96)
            Image("cub_dance").resizable().scaledToFit()
                .place(x: 996, y: 326, width: 84, height: 126)
            Image("duck").resizable().scaledToFit()
                .place(x: 812, y: 414, width: 36, height: 44)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("الشبل يحلم بحفلة مع أصحابه")
    }
}
