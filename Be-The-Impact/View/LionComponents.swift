//
//  LionComponents.swift
//  Be-The-Impact
//
//  Created by Tasneem Awad on 15/07/1448 AH.
//

import SwiftUI

let lionBrown = Color(red: 0.48, green: 0.31, blue: 0.18)
let lionCream = Color(red: 0.98, green: 0.95, blue: 0.88)
let lionCoral = Color(red: 0.91, green: 0.44, blue: 0.32)
let lionTeal = Color(red: 0.16, green: 0.62, blue: 0.56)

struct LionLetterSign: View {
    let letter: ArabicLetter

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(lionBrown)
            RoundedRectangle(cornerRadius: 16)
                .fill(lionCream)
                .padding(14)
            Text(letter.rawValue)
                .font(.system(size: 110, weight: .bold, design: .rounded))
                .foregroundStyle(.black.opacity(0.85))
                .offset(y: 12)
            Capsule()
                .fill(lionCoral)
                .frame(width: 60, height: 16)
                .rotationEffect(.degrees(-18))
                .offset(y: -52)
        }
        .frame(width: 220, height: 190)
    }
}

struct LionRope: View {
    let items: [LionItem]
    let earnedCount: Int

    var body: some View {
        ZStack(alignment: .top) {
            Path { path in
                path.move(to: CGPoint(x: 4, y: 8))
                path.addQuadCurve(to: CGPoint(x: 516, y: 8),
                                  control: CGPoint(x: 260, y: 52))
            }
            .stroke(lionBrown, style: StrokeStyle(lineWidth: 6, lineCap: .round))

            HStack(spacing: 60) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    rewardFrame(item: item, earned: index < earnedCount)
                        .offset(y: index == 1 ? 16 : 0)
                }
            }
            .padding(.top, 34)
        }
        .frame(width: 520, height: 160)
    }

    func rewardFrame(item: LionItem, earned: Bool) -> some View {
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: 20)
                .fill(lionCream)
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(lionBrown, lineWidth: 5))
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
struct LionCloudShape: Shape {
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
struct LionLantern: View {
    let swingTime: Double

    var body: some View {
        Image("lantern")
            .resizable().scaledToFit()
            .background(
                Circle()
                    .fill(Color(red: 1, green: 0.85, blue: 0.45))
                    .frame(width: 95, height: 95)
                    .blur(radius: 20)
                    .phaseAnimator([0.35, 0.75]) { glow, amount in
                        glow.opacity(amount)
                    } animation: { _ in
                        .easeInOut(duration: 1.4)
                    }
            )
            .phaseAnimator([false, true]) { lantern, swingRight in
                lantern.rotationEffect(.degrees(swingRight ? 5 : -5), anchor: .top)
            } animation: { _ in
                .easeInOut(duration: swingTime)
            }
    }
}
struct LionConfetti: View {
    struct Piece: Identifiable {
        let id = UUID()
        let color: Color
        let endX: CGFloat
        let endY: CGFloat
        let spin: Double
        let size: CGFloat
    }

    @State private var pieces: [Piece] = (0..<70).map { _ in
        Piece(color: [lionCoral, lionTeal, .yellow, .pink, .white].randomElement()!,
              endX: .random(in: -60...1100),
              endY: .random(in: -650...150),
              spin: .random(in: -720...720),
              size: .random(in: 12...24))
    }
    @State private var burst = false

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
        .onAppear {
            withAnimation(.easeOut(duration: 2.4)) {
                burst = true
            }
        }
    }
}
