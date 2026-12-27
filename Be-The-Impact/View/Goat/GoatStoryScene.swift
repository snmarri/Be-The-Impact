import SwiftUI

// قصة العنزة: تعبر القناة عشان تلعب مع أصحابها
// القارب (مربوط بقفل) ← المفتاح يفك القفل والقارب ينجرف بالنص ← المجداف توصل لأصحابها
struct GoatStoryScene: View {
    let viewModel: WorldViewModel

    @State private var keyAtLock = false // المفتاح وصل للقفل
    @State private var unlocked = false  // القفل انفتح
    @State private var drifted = false   // القارب انجرف لنص القناة
    @State private var rowed = false     // العنزة جدّفت لعند الجزيرة
    @State private var arrived = false   // نزلت وصارت تلعب مع أصحابها

    private var earned: Int { viewModel.earnedCount }
    private var isDone: Bool { earned == viewModel.items.count }

    // الأماكن على اللوحة (1376×1032)
    private let dockBox  = CGRect(x: 640, y: 690, width: 250, height: 133)  // القارب عند العمود
    private let driftBox = CGRect(x: 800, y: 651, width: 300, height: 168)  // نص القناة
    private let islandDock = CGPoint(x: -150, y: -45)                        // من نص القناة لعند الجزيرة
    private let lockBox  = CGRect(x: 557, y: 684, width: 97, height: 106)   // العمود مع القفل
    private let ropeKey  = CGPoint(x: 688, y: 166)                           // مكان المفتاح بالحبل فوق

    // قبل المفتاح، أو وقت المفتاح لسا ما فتح القفل
    private var lockClosed: Bool { earned < 2 || (earned == 2 && !unlocked) }

    // لمعة على الماي
    static let waterSparkles: [CGPoint] = [
        CGPoint(x: 300, y: 720), CGPoint(x: 420, y: 760), CGPoint(x: 610, y: 700),
        CGPoint(x: 760, y: 745), CGPoint(x: 980, y: 700), CGPoint(x: 1100, y: 760),
        CGPoint(x: 870, y: 770)
    ]

    var body: some View {
        ZStack(alignment: .topLeading) {
            Twinkles(spots: GoatStoryScene.waterSparkles)

            // أصحابها يلعبون على الجزيرة
            Image("friends_play")
                .resizable().scaledToFit()
                .place(x: 531, y: 484, width: 175, height: 143)
                .accessibilityLabel("أصحاب العنزة يلعبون")

            // ١) بعد القارب: القارب يطلع عند العمود ومربوط بالقفل
            if earned >= 1 && lockClosed {
                Image("boat")
                    .resizable().scaledToFit()
                    .bobbing()
                    .transition(.scale(scale: 0.2, anchor: .bottom).combined(with: .opacity))
                    .place(x: dockBox.minX, y: dockBox.minY,
                           width: dockBox.width, height: dockBox.height)
                    .accessibilityLabel("القارب مربوط")
            }

            // العمود مع القفل موجود من البداية لين المفتاح يفتحه
            if lockClosed {
                GoatLock()
                    .transition(.scale.combined(with: .opacity))
                    .place(x: lockBox.minX, y: lockBox.minY,
                           width: lockBox.width, height: lockBox.height)
            }

            // المفتاح يطير من الحبل لعند القفل
            if earned == 2 && !unlocked {
                Image("key")
                    .resizable().scaledToFit()
                    .frame(width: 70, height: 80)
                    .rotationEffect(.degrees(keyAtLock ? 0 : -30))
                    .position(x: keyAtLock ? lockBox.midX + 8 : ropeKey.x,
                              y: keyAtLock ? lockBox.midY + 10 : ropeKey.y)
                    .transition(.opacity)
                    .accessibilityLabel("المفتاح يفتح القفل")
            }

            // ٢) بعد ما ينفتح القفل: العنزة بالقارب، والقارب ينجرف لنص القناة (ما عندها مجداف)
            if earned == 2 && unlocked {
                Image("goat_boat")
                    .resizable().scaledToFit()
                    .bobbing()
                    .place(x: driftBox.minX, y: driftBox.minY,
                           width: driftBox.width, height: driftBox.height)
                    .offset(x: drifted ? 0 : dockBox.midX - driftBox.midX,
                            y: drifted ? 0 : dockBox.midY - driftBox.midY)
                    .transition(.opacity)
                    .accessibilityLabel("العنزة بالقارب، والقارب انجرف")
            }

            // ٣) بعد المجداف: تجدّف لعند الجزيرة، وبعدين تنزل تلعب مع أصحابها
            if isDone && !arrived {
                Image("goat_rowing")
                    .resizable().scaledToFit()
                    .bobbing()
                    .place(x: driftBox.minX, y: driftBox.minY,
                           width: driftBox.width, height: driftBox.height)
                    .offset(x: rowed ? islandDock.x : 0, y: rowed ? islandDock.y : 0)
                    .transition(.opacity)
                    .accessibilityLabel("العنزة تجدّف")
            }

            if isDone && arrived {
                // القارب واقف عند الجزيرة
                Image("boat")
                    .resizable().scaledToFit()
                    .place(x: driftBox.minX + islandDock.x, y: driftBox.minY + islandDock.y + 20,
                           width: 260, height: 138)
                    .transition(.opacity)
                    .accessibilityHidden(true)

                // العنزة تلعب مع أصحابها (نفس الحلم)
                Image("goat_jump")
                    .resizable().scaledToFit()
                    .place(x: 425, y: 480, width: 110, height: 150)
                    .transition(.scale(scale: 0.3, anchor: .bottom).combined(with: .opacity))
                    .accessibilityLabel("العنزة تلعب مع أصحابها")
            }

            // العنزة واقفة على الطرف (قبل ما تركب القارب)
            if lockClosed {
                Image(viewModel.step == .got ? "goat_jump" : "goat_sad")
                    .resizable().scaledToFit()
                    .alive(sad: viewModel.step == .find, active: !viewModel.isFocusStep)
                    .happyHop(trigger: earned)
                    .place(x: earned == 1 ? 820 : 860, y: 540, width: 260, height: 350)
                    .accessibilityLabel(viewModel.step == .got ? "العنزة فرحانة" : "العنزة")
            }
        }
        .animation(.easeInOut(duration: 0.8), value: earned >= 1)
        // المفتاح يروح للقفل ← القفل ينفتح ← العنزة تركب والقارب ينجرف
        .task(id: earned) {
            guard earned == 2 else { return }
            keyAtLock = false
            unlocked = false
            drifted = false
            // نستنى المفتاح يطير للحبل أول، وبعدين يروح للقفل
            try? await Task.sleep(for: .seconds(1.6))
            withAnimation(.easeInOut(duration: 1.2)) { keyAtLock = true }
            try? await Task.sleep(for: .seconds(1.4))
            withAnimation(.easeInOut(duration: 0.5)) { unlocked = true }
            try? await Task.sleep(for: .seconds(0.7))
            withAnimation(.easeInOut(duration: 2.2)) { drifted = true }
        }
        // تجدّف لعند الجزيرة، وبعدين تنزل تلعب
        .task(id: isDone) {
            guard isDone else {
                rowed = false
                arrived = false
                return
            }
            try? await Task.sleep(for: .seconds(0.5))
            withAnimation(.easeInOut(duration: 2.0)) { rowed = true }
            try? await Task.sleep(for: .seconds(2.2))
            withAnimation(.easeInOut(duration: 0.7)) { arrived = true }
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
