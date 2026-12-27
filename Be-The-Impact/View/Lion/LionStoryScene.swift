import SwiftUI

// قصة الشبل: المشهد يتغير كل ما كسب الطفل أداة
struct LionStoryScene: View {
    let viewModel: WorldViewModel

    private let lanternSpots: [CGPoint] = [
        CGPoint(x: 421, y: 252), CGPoint(x: 577, y: 295), CGPoint(x: 657, y: 329),
        CGPoint(x: 463, y: 340), CGPoint(x: 382, y: 382), CGPoint(x: 572, y: 385)
    ]
    private let swingTimes: [Double] = [1.6, 1.9, 1.7, 2.0, 1.8, 1.5]

    private var friendsArrived: Bool {
        viewModel.isEarned(0) && !(viewModel.step == .got && viewModel.itemIndex == 0)
    }
    private var showBlanket: Bool { viewModel.isEarned(0) && !viewModel.isFocusStep }

    private var cubPose: String {
        let index = viewModel.itemIndex
        if viewModel.step == .got {
            return ["cub_wonder", "cub_clap", "cub_dance"][index]
        } else {
            return index == 0 ? "cub_sad" : "cub_wave"
        }
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            backdrop

            Image(cubPose)
                .resizable().scaledToFit()
                .alive(sad: cubPose == "cub_sad" && viewModel.step == .find,
                       active: !viewModel.isFocusStep)
                .happyHop(trigger: viewModel.earnedCount)
                .accessibilityLabel(viewModel.step == .got ? "الشبل فرحان" : "الشبل")
                .place(x: 811, y: 555, width: 248, height: 327)

            if viewModel.step == .got && viewModel.itemIndex == 0 {
                arrivingFriends
            }
        }
    }

    // يراعات تطير حول الشجرة
    private let fireflies: [CGPoint] = [
        CGPoint(x: 360, y: 300), CGPoint(x: 720, y: 260), CGPoint(x: 300, y: 520),
        CGPoint(x: 760, y: 480), CGPoint(x: 540, y: 200), CGPoint(x: 640, y: 600),
        CGPoint(x: 420, y: 640), CGPoint(x: 250, y: 400)
    ]

    var backdrop: some View {
        ZStack(alignment: .topLeading) {
            Twinkles(spots: fireflies, color: Color(red: 1, green: 0.93, blue: 0.55),
                     size: 9, drift: 12)

            Image(viewModel.isEarned(0) ? "tree_lit" : "tree_dark")
                .resizable().scaledToFit()
                .id(viewModel.isEarned(0))
                .transition(.opacity)
                .accessibilityHidden(true)
                .place(x: 330, y: 140, width: 420, height: 555)

            if viewModel.isEarned(0) {
                ForEach(0..<lanternSpots.count, id: \.self) { index in
                    LionLantern(swingTime: swingTimes[index])
                        .place(x: lanternSpots[index].x, y: lanternSpots[index].y,
                               width: 50, height: 66)
                }
                .transition(.opacity)
            }

            if showBlanket {
                Ellipse()
                    .fill(worldCoral)
                    .overlay(Ellipse().stroke(worldBrown.opacity(0.5), lineWidth: 5))
                    .overlay(Ellipse().stroke(worldCream.opacity(0.8), lineWidth: 4).padding(16))
                    .accessibilityHidden(true)
                    .place(x: 470, y: 790, width: 380, height: 90)
            }

            if viewModel.isEarned(1) {
                Image("cake")
                    .resizable().scaledToFit()
                    .transition(.scale(scale: 0.2, anchor: .bottom).combined(with: .opacity))
                    .accessibilityLabel("الكيكة")
                    .place(x: 585, y: 705, width: 150, height: 150)
            }

            if friendsArrived {
                Image("goat")
                    .resizable().scaledToFit()
                    .transition(.opacity)
                    .place(x: 990, y: 600, width: 150, height: 210)
                Image("bunny")
                    .resizable().scaledToFit()
                    .place(x: 380, y: 730, width: 70, height: 130)
                Image("duck")
                    .resizable().scaledToFit()
                    .place(x: 1150, y: 740, width: 80, height: 90)
            }
        }
    }

    // الأصحاب يوصلون لما تنور الشجرة
    var arrivingFriends: some View {
        ZStack(alignment: .topLeading) {
            Image("bunny")
                .resizable().scaledToFit()
                .transition(.opacity)
                .place(x: 1098, y: 628, width: 34, height: 62)
            Image("goat")
                .resizable().scaledToFit()
                .transition(.opacity)
                .place(x: 1147, y: 595, width: 76, height: 103)
            Image("duck")
                .resizable().scaledToFit()
                .transition(.opacity)
                .place(x: 1224, y: 638, width: 36, height: 46)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("الأصحاب وصلوا")
    }
}
