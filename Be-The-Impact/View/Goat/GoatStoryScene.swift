import SwiftUI

// قصة العنزة: المشهد يتغير كل ما كسب الطفل أداة
// القارب ← المفتاح يفتح القفل ← المظلة وقت المطر
struct GoatStoryScene: View {
    let viewModel: WorldViewModel

    private var isDone: Bool { viewModel.earnedCount == viewModel.items.count }
    private var isRaining: Bool { viewModel.itemIndex == 2 && !isDone }

    private var goatPose: String {
        if isDone { return "goat_umbrella_boat" }
        if isRaining { return "goat_wet_boat" }
        return viewModel.step == .got ? "goat_jump" : "goat_sad"
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            if isRaining {
                Color.black.opacity(0.35)
                    .frame(width: 1376, height: 1032)
                    .transition(.opacity)
                GoatRain()
                    .frame(width: 1376, height: 1032)
                    .transition(.opacity)
            }

            if isDone {
                Image("rainbow")
                    .resizable().scaledToFit()
                    .opacity(0.7)
                    .transition(.opacity)
                    .place(x: 406, y: 296, width: 482, height: 253)
                    .accessibilityHidden(true)
                Image("bunny")
                    .resizable().scaledToFit()
                    .transition(.opacity)
                    .place(x: 451, y: 545, width: 62, height: 96)
                Image("duck")
                    .resizable().scaledToFit()
                    .transition(.opacity)
                    .place(x: 698, y: 580, width: 62, height: 78)
            } else {
                // أصحابها يلعبون بعيد
                Image("friends_play")
                    .resizable().scaledToFit()
                    .place(x: 531, y: 484, width: 175, height: 143)
                    .accessibilityHidden(true)
            }

            // القارب ينتظر (مربوط بالقفل) لين تركب فيه العنزة وقت المطر
            if (1...2).contains(viewModel.earnedCount) && !isRaining {
                Image("boat")
                    .resizable().scaledToFit()
                    .transition(.scale(scale: 0.2, anchor: .bottom).combined(with: .opacity))
                    .place(x: 323, y: 628, width: 234, height: 127)
                    .accessibilityLabel("القارب")
            }

            // القفل يختفي بعد المفتاح
            if viewModel.earnedCount < 2 {
                GoatLock()
                    .transition(.scale.combined(with: .opacity))
                    .place(x: 557, y: 684, width: 97, height: 106)
            }

            goat
        }
    }

    // العنزة يمين، وبعيد عن زر التالي
    @ViewBuilder
    private var goat: some View {
        if isDone {
            Image(goatPose)
                .resizable().scaledToFit()
                .place(x: 840, y: 490, width: 300, height: 388)
                .accessibilityLabel("العنزة فرحانة بالقارب والمظلة")
        } else if isRaining {
            Image(goatPose)
                .resizable().scaledToFit()
                .place(x: 850, y: 520, width: 280, height: 349)
                .accessibilityLabel("العنزة مبلولة")
        } else {
            Image(goatPose)
                .resizable().scaledToFit()
                .place(x: 860, y: 540, width: 260, height: 350)
                .accessibilityLabel(viewModel.step == .got ? "العنزة فرحانة" : "العنزة")
        }
    }
}

// العمود الخشبي مع القفل (نفس التصميم)
struct GoatLock: View {
    var body: some View {
        Image("lock_post")
            .resizable().scaledToFit()
            .accessibilityLabel("القارب مقفل")
    }
}

// المطر وقت البحث عن المظلة
private struct GoatRain: View {
    var body: some View {
        Canvas { context, size in
            for index in 0..<50 {
                let x = CGFloat((index * 61) % 97) / 97 * size.width
                let y = CGFloat((index * 29) % 89) / 89 * size.height
                var drop = Path()
                drop.move(to: CGPoint(x: x, y: y))
                drop.addLine(to: CGPoint(x: x - 10, y: y + 32))
                context.stroke(drop, with: .color(.white.opacity(0.7)), lineWidth: 3)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
