import SwiftUI

let worldBrown = Color(red: 0.48, green: 0.31, blue: 0.18)
let worldCream = Color(red: 0.98, green: 0.95, blue: 0.88)
let worldCoral = Color(red: 0.91, green: 0.44, blue: 0.32)
let worldTeal = Color(red: 0.16, green: 0.62, blue: 0.56)

// ألوان زر السماعة والمايك (نفس عالم الدب)
let worldButtonTeal = Color(red: 0.29, green: 0.62, blue: 0.56)
let worldButtonCoral = Color(red: 0.88, green: 0.46, blue: 0.36)

struct LetterSign: View {
    let letter: ArabicLetter

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(worldBrown)
            RoundedRectangle(cornerRadius: 16)
                .fill(worldCream)
                .padding(14)
            Text(letter.rawValue)
                .font(.system(size: 110, weight: .bold, design: .rounded))
                .foregroundStyle(.black.opacity(0.85))
                .offset(y: letterOffset)
            Capsule()
                .fill(worldCoral)
                .frame(width: 60, height: 16)
                .rotationEffect(.degrees(-18))
                .offset(y: -52)
        }
        .frame(width: 220, height: 190)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("حرف \(letter.rawValue)")
    }

    // كل حرف شكله مختلف (م له ذيل تحت، ش له نقط فوق)
    // فنحركه شوي عشان يطلع بنص اللوحة
    private var letterOffset: CGFloat {
        switch letter {
        case .meem:  return -10
        case .dal:   return 4
        case .sheen: return 10
        }
    }
}

struct RewardRope: View {
    let items: [WorldItem]
    let earnedCount: Int
    var newItemIndex: Int? = nil   // الإطار اللي يومض أخضر (الإنجاز الجديد)

    // الإنجاز الجديد يبقى ظل لين يوصل الإنجاز الطاير
    @State private var newRevealed = false

    var body: some View {
        ZStack(alignment: .top) {
            Path { path in
                path.move(to: CGPoint(x: 4, y: 8))
                path.addQuadCurve(to: CGPoint(x: 516, y: 8),
                                  control: CGPoint(x: 260, y: 52))
            }
            .stroke(worldBrown, style: StrokeStyle(lineWidth: 6, lineCap: .round))

            HStack(spacing: 60) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    rewardFrame(item: item,
                                earned: index < earnedCount && (index != newItemIndex || newRevealed),
                                isNew: index == newItemIndex)
                        .offset(y: index == 1 ? 16 : 0)
                }
            }
            .padding(.top, 34)
        }
        .frame(width: 520, height: 160)
        .task(id: newItemIndex) {
            newRevealed = false
            guard newItemIndex != nil else { return }
            // الإنجاز الطاير يوصل بعد 1.2 ثانية
            try? await Task.sleep(for: .seconds(1.2))
            withAnimation(.easeOut(duration: 0.2)) { newRevealed = true }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("جمعت \(earnedCount) من \(items.count)")
    }

    func rewardFrame(item: WorldItem, earned: Bool, isNew: Bool) -> some View {
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: 20)
                .fill(worldCream)
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(worldBrown, lineWidth: 5))
            if isNew {
                NewItemPulse(cornerRadius: 20)
                    .padding(5)
            }
            Image(earned ? item.imageName : item.shadowImageName)
                .resizable()
                .scaledToFit()
                .padding(14)
                // يخلي الصورة بنص الإطار (الصور العريضة مثل القارب كانت تطلع فوق)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            if earned {
                Image(systemName: "star.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(.yellow)
                    .offset(x: 8, y: -8)
            }
        }
        .frame(width: 108, height: 108)
    }
}

struct CloudShape: Shape {
    func path(in rect: CGRect) -> Path {
        let sx = rect.width / 250
        let sy = rect.height / 170

        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * sx, y: rect.minY + y * sy)
        }

        var path = Path()
        path.move(to: p(60, 150))
        path.addQuadCurve(to: p(20, 115), control: p(20, 150))
        path.addQuadCurve(to: p(30, 70), control: p(0, 90))
        path.addQuadCurve(to: p(75, 35), control: p(30, 30))
        path.addQuadCurve(to: p(135, 20), control: p(95, 5))
        path.addQuadCurve(to: p(195, 40), control: p(175, 0))
        path.addQuadCurve(to: p(230, 90), control: p(240, 45))
        path.addQuadCurve(to: p(210, 145), control: p(250, 125))
        path.addQuadCurve(to: p(160, 150), control: p(190, 160))
        path.addQuadCurve(to: p(100, 152), control: p(130, 165))
        path.addQuadCurve(to: p(60, 150), control: p(80, 162))
        path.closeSubpath()
        return path
    }
}

struct Confetti: View {
    struct Piece: Identifiable {
        let id = UUID()
        let color: Color
        let endX: CGFloat
        let endY: CGFloat
        let spin: Double
        let size: CGFloat
    }

    @State private var pieces: [Piece] = (0..<70).map { _ in
        Piece(color: [worldCoral, worldTeal, .yellow, .pink, .white].randomElement()!,
              endX: .random(in: -60...1100),
              endY: .random(in: -650...150),
              spin: .random(in: -720...720),
              size: .random(in: 12...24))
    }
    @State private var burst = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            ForEach(pieces) { piece in
                RoundedRectangle(cornerRadius: 3)
                    .fill(piece.color)
                    .frame(width: piece.size, height: piece.size * 0.6)
                    .rotationEffect(.degrees(burst ? piece.spin : 0))
                    .offset(x: burst ? piece.endX : 0, y: burst ? piece.endY : 0)
                    .opacity(burst ? 0 : 1)
            }
        }
        .opacity(reduceMotion ? 0 : 1)
        .accessibilityHidden(true)
        .onAppear {
            withAnimation(.easeOut(duration: 2.4)) {
                burst = true
            }
        }
    }
}

// وميض أخضر داخل إطار الإنجاز الجديد
struct NewItemPulse: View {
    var cornerRadius: CGFloat
    @State private var pulses = 0

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(Color(red: 0.40, green: 0.78, blue: 0.40))
            // يومض ٣ مرات وبعدين يختفي
            .keyframeAnimator(initialValue: 0.0, trigger: pulses) { glow, amount in
                glow.opacity(amount)
            } keyframes: { _ in
                KeyframeTrack {
                    CubicKeyframe(0.55, duration: 0.35)
                    CubicKeyframe(0, duration: 0.35)
                    CubicKeyframe(0.55, duration: 0.35)
                    CubicKeyframe(0, duration: 0.35)
                    CubicKeyframe(0.55, duration: 0.35)
                    CubicKeyframe(0, duration: 0.35)
                }
            }
            .onAppear {
                // يستنى لين يوصل الإنجاز الطاير للحبل، وبعدين يومض
                Task {
                    try? await Task.sleep(for: .seconds(1.2))
                    pulses += 1
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

// MARK: - حركات تخلي العالم حي

extension View {
    /// الشخصية "تتنفس" (تكبر وتصغر شوي). لو حزينة تتمايل يمين ويسار
    /// active: false = ما تتحرك (مثلاً وقت شاشة السماع والمايك)
    func alive(sad: Bool = false, active: Bool = true) -> some View {
        phaseAnimator([false, true]) { view, phase in
            view
                .scaleEffect(active && phase ? 1.02 : 1, anchor: .bottom)
                .rotationEffect(.degrees(active && sad ? (phase ? 2 : -2) : 0), anchor: .bottom)
        } animation: { _ in
            .easeInOut(duration: 1.8)
        }
    }

    /// القطة كل كم ثانية تميل راسها
    func catTilt(active: Bool = true) -> some View {
        phaseAnimator([0, 1, 2, 3]) { view, phase in
            view.rotationEffect(.degrees(active && phase == 3 ? 6 : 0), anchor: .bottom)
        } animation: { phase in
            phase == 3 || phase == 0 ? .easeInOut(duration: 0.4) : .easeInOut(duration: 1.2)
        }
    }

    /// قفزة فرح صغيرة كل ما تغيّر trigger (يعني كل ما كسب الطفل إنجاز)
    func happyHop<T: Equatable>(trigger: T) -> some View {
        keyframeAnimator(initialValue: 0.0, trigger: trigger) { view, height in
            view.offset(y: height)
        } keyframes: { _ in
            KeyframeTrack {
                CubicKeyframe(-30, duration: 0.2)
                CubicKeyframe(0, duration: 0.2)
                CubicKeyframe(-16, duration: 0.15)
                CubicKeyframe(0, duration: 0.15)
            }
        }
    }

    /// القارب يتمايل فوق الماي
    func bobbing() -> some View {
        phaseAnimator([false, true]) { view, up in
            view
                .offset(y: up ? -5 : 3)
                .rotationEffect(.degrees(up ? 1.5 : -1.5))
        } animation: { _ in
            .easeInOut(duration: 1.6)
        }
    }
}

// الإنجاز يطير من نص الشاشة لإطاره بالحبل
struct FlyingReward: View {
    let imageName: String
    let from: CGPoint
    let to: CGPoint
    var startSize: CGFloat = 200
    var endSize: CGFloat = 80

    @State private var landed = false
    @State private var gone = false

    var body: some View {
        Image(imageName)
            .resizable().scaledToFit()
            .frame(width: landed ? endSize : startSize, height: landed ? endSize : startSize)
            .position(landed ? to : from)
            .opacity(gone ? 0 : 1)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .task {
                try? await Task.sleep(for: .seconds(0.3))
                withAnimation(.easeInOut(duration: 0.9)) { landed = true }
                try? await Task.sleep(for: .seconds(0.9))
                withAnimation(.easeOut(duration: 0.25)) { gone = true }
            }
    }
}

// نقاط تلمع: لمعة الماي، أو يراعات بالغابة (drift = تتحرك شوي)
struct Twinkles: View {
    let spots: [CGPoint]
    var color: Color = .white
    var size: CGFloat = 10
    var drift: CGFloat = 0

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(spots.indices, id: \.self) { index in
                Circle()
                    .fill(color)
                    .frame(width: size, height: size)
                    .shadow(color: color, radius: size)
                    .phaseAnimator([false, true]) { dot, on in
                        dot
                            .opacity(on ? 1 : 0.1)
                            .offset(x: on ? drift : -drift, y: on ? -drift : drift)
                    } animation: { _ in
                        .easeInOut(duration: 1.2 + Double(index % 4) * 0.4)
                    }
                    .position(spots[index])
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
