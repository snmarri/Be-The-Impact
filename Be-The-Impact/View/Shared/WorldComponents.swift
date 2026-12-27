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
                    rewardFrame(item: item, earned: index < earnedCount)
                        .offset(y: index == 1 ? 16 : 0)
                }
            }
            .padding(.top, 34)
        }
        .frame(width: 520, height: 160)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("جمعت \(earnedCount) من \(items.count)")
    }

    func rewardFrame(item: WorldItem, earned: Bool) -> some View {
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: 20)
                .fill(worldCream)
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(worldBrown, lineWidth: 5))
            Image(earned ? item.imageName : item.shadowImageName)
                .resizable()
                .scaledToFit()
                .padding(14)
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
