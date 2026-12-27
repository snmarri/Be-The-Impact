import SwiftUI

extension Color {
    static let dalCream = Color(red: 0.97, green: 0.93, blue: 0.84)
    static let dalBrown = Color(red: 0.62, green: 0.41, blue: 0.22)
    static let dalDark  = Color(red: 0.20, green: 0.14, blue: 0.10)
    static let dalCoral = Color(red: 0.88, green: 0.46, blue: 0.36)
    static let dalGreen = Color(red: 0.35, green: 0.64, blue: 0.33)
    static let dalTeal  = Color(red: 0.29, green: 0.62, blue: 0.56)
}

// لوحة الحرف
struct DalLetterSign: View {
    var size: CGFloat
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.14).fill(Color.dalBrown)
            RoundedRectangle(cornerRadius: size * 0.10)
                .fill(Color.dalCream)
                .padding(size * 0.05)
            Capsule().fill(Color.dalCoral)
                .frame(width: size * 0.22, height: size * 0.05)
                .rotationEffect(.degrees(-12))
                .offset(y: -size * 0.30)
            Text("د")
                .font(.system(size: size * 0.55, weight: .bold))
                .foregroundStyle(Color.dalDark)
                .offset(y: size * 0.05)
        }
        .frame(width: size, height: size)
    }
}

// شريط الأغراض الثلاثة فوق
struct ItemStrip: View {
    var vm: DalLessonViewModel

    // الإنجاز الجديد يبقى ظل لين يوصل الإنجاز الطاير
    @State private var newRevealed = false

    private var newIndex: Int? { vm.step == .reward ? vm.itemIndex : nil }

    private func shows(_ i: Int) -> Bool {
        vm.hasStar(i) && (i != newIndex || newRevealed)
    }

    var body: some View {
        HStack(spacing: 18) {
            ForEach(Array(vm.items.enumerated()), id: \.offset) { i, item in
                ZStack {
                    RoundedRectangle(cornerRadius: 14).fill(Color.dalCream)
                    if vm.step == .reward && i == vm.itemIndex {
                        NewItemPulse(cornerRadius: 14)
                            .padding(4)
                    }
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(vm.isCurrent(i) ? Color.yellow : Color.dalBrown, lineWidth: 4)

                    Image(shows(i) ? item.doneImage : item.shadowImage)
                        .resizable().scaledToFit().padding(10)
                }
                .frame(width: 76, height: 76)
                .overlay(alignment: .topTrailing) {
                    if shows(i) {
                        Image(systemName: "star.fill")
                            .foregroundStyle(.yellow)
                            .offset(x: 8, y: -8)
                    }
                }
            }
        }
        .task(id: newIndex) {
            newRevealed = false
            guard newIndex != nil else { return }
            try? await Task.sleep(for: .seconds(1.2))
            withAnimation(.easeOut(duration: 0.2)) { newRevealed = true }
        }
    }
}

// الأغراض اللي تبقى على الأرض
struct FloorItems: View {
    var vm: DalLessonViewModel
    var w: CGFloat
    var h: CGFloat

    var body: some View {
        ForEach(Array(vm.floorItems.enumerated()), id: \.offset) { _, item in
            if let p = item.floorPosition {
                Image(item.doneImage)
                    .resizable().scaledToFit()
                    .transition(.scale(scale: 0.2, anchor: .bottom).combined(with: .opacity))
                    .frame(height: h * 0.10)
                    .position(x: w * p.x, y: h * p.y)
            }
        }
    }
}

// فقاعة التفكير
struct ThoughtBubble<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(.horizontal, 40)
            .padding(.vertical, 28)
            .background(Ellipse().fill(.white).shadow(radius: 4))
            .overlay(alignment: .bottomLeading) {
                ZStack {
                    Circle().fill(.white).frame(width: 18, height: 18).offset(x: 6, y: 34)
                    Circle().fill(.white).frame(width: 10, height: 10).offset(x: -8, y: 52)
                }
            }
    }
}

// زر السهم الأخضر
struct ArrowButton: View {
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: "arrow.right")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 92, height: 92)
                .background(Circle().fill(Color.dalGreen))
                .shadow(color: .black.opacity(0.25), radius: 4, y: 4)
        }
        .buttonStyle(.plain)
    }
}

// زر الخريطة
struct MapButton: View {
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: "map")
                .font(.title3)
                .foregroundStyle(Color.dalBrown)
                .frame(width: 54, height: 54)
                .background(Circle().fill(Color.dalCream))
                .shadow(radius: 3)
        }
        .buttonStyle(.plain)
    }
}

// هالة نابضة حول المايك والسماعة
struct PulseHalo: View {
    var color: Color
    @State private var on = false

    var body: some View {
        Circle()
            .fill(color.opacity(0.35))
            .scaleEffect(on ? 1.25 : 1.0)
            .opacity(on ? 0.25 : 0.7)
            .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: on)
            .onAppear { on = true }
    }
}

// أعمدة الصوت
struct DalSoundBars: View {
    /// قوة صوت الطفل: 0 ساكت ← 1 عالي
    var level: Double = 0

    // العمود اللي بالنص أطول، واللي على الأطراف أقصر
    private let shape: [CGFloat] = [0.5, 0.8, 1.0, 0.8, 0.5]

    var body: some View {
        HStack(alignment: .bottom, spacing: 6) {
            ForEach(0..<5, id: \.self) { i in
                Capsule()
                    .fill(i % 2 == 0 ? Color.white : Color.yellow)
                    .frame(width: 10, height: 8 + 40 * shape[i] * CGFloat(level))
            }
        }
        .frame(height: 48, alignment: .bottom)
        .animation(.easeOut(duration: 0.1), value: level)
    }
}

// ثلاث نجوم كبيرة تحت الشريط
struct BigStars: View {
    var size: CGFloat
    @State private var on = false

    var body: some View {
        HStack(spacing: size * 0.35) {
            ForEach(0..<3, id: \.self) { _ in
                Image(systemName: "star.fill")
                    .font(.system(size: size))
                    .foregroundStyle(.yellow)
                    .shadow(radius: 2)
            }
        }
        .scaleEffect(on ? 1.0 : 0.3)
        .opacity(on ? 1 : 0)
        .animation(.spring(response: 0.5, dampingFraction: 0.55), value: on)
        .onAppear { on = true }
    }
}

// يد التعليم: تتحرك وتأشر على الزر اللي لازم الطفل يضغطه
struct TutorialHand: View {
    enum Direction { case up, down }

    var pointing: Direction
    var size: CGFloat

    var body: some View {
        Image(systemName: pointing == .down ? "hand.point.down.fill" : "hand.point.up.fill")
            .font(.system(size: size))
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.35), radius: 4, y: 2)
            .phaseAnimator([false, true]) { hand, pressing in
                hand
                    .offset(y: pressing ? (pointing == .down ? 14 : -14) : 0)
                    .scaleEffect(pressing ? 0.92 : 1)
            } animation: { _ in
                .easeInOut(duration: 0.55)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
