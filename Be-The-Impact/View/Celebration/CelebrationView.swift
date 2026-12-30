//
//  CelebrationView.swift
//  Be-The-Impact
//
//  الاحتفال الأخير: بعد ما الطفل يخلص الثلاث عوالم،
//  كل الحيوانات يحتفلون مع بعض (يقفزون، وقصاصات ملونة)
//
import SwiftUI

struct CelebrationView: View {
    var onDone: () -> Void

    @State private var beat = 0          // كل نبضة: نص الحيوانات يقفزون
    @State private var bursts = 0        // كل كم ثانية دفعة قصاصات جديدة

    // الحيوانات من اليسار لليمين: (الصورة، مكانها، طولها)
    private let dancers: [(image: String, x: CGFloat, height: CGFloat)] = [
        ("duck", 0.09, 0.14),
        ("goat_jump", 0.26, 0.30),
        ("bear", 0.43, 0.32),
        ("cat_cheer", 0.60, 0.36),
        ("cub_dance", 0.77, 0.31),
        ("bunny", 0.92, 0.16)
    ]

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                Image("BackGround")
                    .resizable().scaledToFill()
                    .frame(width: w, height: h).clipped()

                // الحيوانات يقفزون بالتناوب
                ForEach(Array(dancers.enumerated()), id: \.offset) { i, d in
                    Image(d.image)
                        .resizable().scaledToFit()
                        .frame(height: h * d.height)
                        .happyHop(trigger: (beat + i) / 2)
                        .position(x: w * d.x, y: h * (0.88 - d.height / 2))
                }

                // قصاصات ملونة تتجدد
                Confetti()
                    .id(bursts)
                    .position(x: w * 0.08, y: h * 0.72)
                Confetti()
                    .id(bursts + 1000)
                    .position(x: w * 0.45, y: h * 0.80)

                ArrowButton { onDone() }
                    .accessibilityLabel("التالي")
                    .position(x: w * 0.92, y: h * 0.12)
            }
            .frame(width: w, height: h)
        }
        .environment(\.layoutDirection, .leftToRight)
        .ignoresSafeArea()
        .task {
            // نبضات القفز والقصاصات لين الطفل يضغط التالي
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(0.45))
                beat += 1
                if beat % 6 == 0 { bursts += 1 }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("كل الحيوانات يحتفلون معك")
    }
}

#Preview(traits: .landscapeLeft) {
    CelebrationView(onDone: {})
}
