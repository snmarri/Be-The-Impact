//
//  SoundCardsView.swift
//  Be-The-Impact
//
//  لعبة أصوات حولنا (نفس تصميم Sketch: صفحة Stage 2 - Sounds)
//  1) التعلم: ٤ كروت مقلوبة، يضغط الكرت ينقلب ويسمع صوته
//  2) المستوى الأول: زر السماعة + كرتين، يختار صاحب الصوت
//  3) المستوى الثاني: زر السماعة + ثلاث كروت
//
import SwiftUI

struct SoundCardsView: View {
    var onExit: () -> Void

    @State private var viewModel = SoundCardsViewModel()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geo in
            let size = geo.size

            ZStack {
                Image("sound_background")
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.width, height: size.height)
                    .clipped()
                    .accessibilityHidden(true)

                switch viewModel.step {
                case .learn:
                    learnLayer(size)
                case .choose(let level, _):
                    chooseLayer(level: level, size: size)
                case .done:
                    doneLayer(size)
                }

                HomeButton {
                    viewModel.stop()
                    onExit()
                }
                .position(x: size.width * 0.06, y: size.height * 0.075)
            }
            .frame(width: size.width, height: size.height)
            .animation(.easeInOut(duration: 0.4), value: viewModel.step)
        }
        .ignoresSafeArea()
        // يثبت الأماكن مثل Sketch حتى لو التطبيق عربي
        .environment(\.layoutDirection, .leftToRight)
        .onDisappear { viewModel.stop() }
    }

    // MARK: - التعلم (٤ كروت)

    private func learnLayer(_ size: CGSize) -> some View {
        let xs: [CGFloat] = [0.123, 0.290, 0.456, 0.623]

        return ZStack {
            ForEach(Array(viewModel.items.enumerated()), id: \.element) { index, item in
                let isUp = viewModel.flipped == item
                Button {
                    viewModel.tapLearnCard(item)
                } label: {
                    FlipCard(item: item, isFaceUp: isUp, reduceMotion: reduceMotion)
                }
                .buttonStyle(PressScaleStyle())
                .soundPlace(x: xs[index], y: 0.516, width: 0.146, in: size)
                .accessibilityLabel(isUp ? item.name : "كرت مقلوب")
                .accessibilityHint("اضغط عشان تسمع الصوت")
            }

            cat(size)
        }
    }

    // MARK: - الاختيار (كرتين أو ثلاث)

    private func chooseLayer(level: Int, size: CGSize) -> some View {
        let isTwo = level == 1
        let xs: [CGFloat] = isTwo ? [0.376, 0.625] : [0.211, 0.4215, 0.632]
        let cardWidth: CGFloat = isTwo ? 0.22 : 0.189
        let cardY: CGFloat = isTwo ? 0.54 : 0.531

        return ZStack {
            SpeakerPill { viewModel.playTarget() }
                .soundPlace(x: isTwo ? 0.5 : 0.4215, y: 0.21, width: 0.182, in: size)

            ForEach(Array(viewModel.options.enumerated()), id: \.element) { index, item in
                if index < xs.count {
                    Button {
                        viewModel.choose(item)
                    } label: {
                        ChoiceCard(item: item,
                                   isCorrect: viewModel.correct == item,
                                   shakes: viewModel.shakes[item, default: 0],
                                   reduceMotion: reduceMotion)
                    }
                    .buttonStyle(PressScaleStyle())
                    .soundPlace(x: xs[index], y: cardY, width: cardWidth, in: size)
                    .accessibilityLabel(item.name)
                }
            }

            cat(size)
        }
    }

    // MARK: - النهاية

    private func doneLayer(_ size: CGSize) -> some View {
        ZStack {
            SoundPicture(name: "cat_cheer")
                .soundPlace(x: 0.5, y: 0.55, width: 0.28, in: size)
                .accessibilityHidden(true)

            Sparkles(color: SoundColor.sparkleGold)
                .soundPlace(x: 0.5, y: 0.5, width: 0.45, in: size)

            Button(action: viewModel.restart) {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 96, height: 96)
                    .background(Circle().fill(SoundColor.pillGreen))
                    .shadow(color: .black.opacity(0.25), radius: 8, y: 5)
            }
            .buttonStyle(PressScaleStyle())
            .position(x: size.width * 0.88, y: size.height * 0.86)
            .accessibilityLabel("العب مرة ثانية")
        }
    }

    // MARK: - القطة

    private func cat(_ size: CGSize) -> some View {
        let isLearning = viewModel.step == .learn
        return SoundPicture(name: viewModel.isHappy ? "cat_cheer" : "cat_listen")
            .soundPlace(x: isLearning ? 0.839 : 0.863,
                        y: isLearning ? 0.643 : 0.737,
                        width: isLearning ? 0.25 : 0.205, in: size)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

// MARK: - الكروت

/// كرت التعلم: ظهره نجمة، ولما ينقلب يطلع الغرض مع توهج ذهبي
private struct FlipCard: View {
    let item: SoundItem
    let isFaceUp: Bool
    let reduceMotion: Bool

    var body: some View {
        ZStack {
            Image("sound_card_back")
                .resizable()
                .opacity(isFaceUp ? 0 : 1)

            ItemCardFace(item: item, showsSoundIcon: true)
                .rotation3DEffect(.degrees(reduceMotion ? 0 : 180), axis: (x: 0, y: 1, z: 0))
                .opacity(isFaceUp ? 1 : 0)
        }
        .aspectRatio(201.0 / 326.0, contentMode: .fit)
        .rotation3DEffect(.degrees(isFaceUp && !reduceMotion ? 180 : 0),
                          axis: (x: 0, y: 1, z: 0), perspective: 0.5)
        .shadow(color: isFaceUp ? SoundColor.glowGold : .black.opacity(0.15),
                radius: isFaceUp ? 18 : 6, y: isFaceUp ? 0 : 3)
        .overlay {
            if isFaceUp {
                Sparkles(color: SoundColor.sparkleGold)
                    .padding(-24)
                    .allowsHitTesting(false)
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: isFaceUp)
    }
}

/// كرت الاختيار: لما يكون صح يميل ويتوهج، ولما يكون غلط يهتز
private struct ChoiceCard: View {
    let item: SoundItem
    let isCorrect: Bool
    let shakes: Int
    let reduceMotion: Bool

    var body: some View {
        ItemCardFace(item: item)
            .aspectRatio(303.0 / 391.0, contentMode: .fit)
            .shadow(color: isCorrect ? SoundColor.glowPeach : .black.opacity(0.15),
                    radius: isCorrect ? 22 : 6, y: isCorrect ? 0 : 3)
            .overlay {
                if isCorrect {
                    ZStack {
                        WiggleLines()
                            .stroke(SoundColor.wiggle, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                            .padding(.horizontal, -22)
                        Sparkles(color: SoundColor.sparklePeach)
                            .padding(-24)
                    }
                    .allowsHitTesting(false)
                }
            }
            .rotationEffect(.degrees(isCorrect && !reduceMotion ? 8 : 0))
            .scaleEffect(isCorrect ? 1.05 : 1)
            .animation(.spring(response: 0.45, dampingFraction: 0.55), value: isCorrect)
            .keyframeAnimator(initialValue: CGFloat(0), trigger: shakes) { card, x in
                card.offset(x: reduceMotion ? 0 : x)
            } keyframes: { _ in
                KeyframeTrack {
                    CubicKeyframe(-12, duration: 0.08)
                    CubicKeyframe(12, duration: 0.08)
                    CubicKeyframe(-8, duration: 0.08)
                    CubicKeyframe(8, duration: 0.08)
                    CubicKeyframe(0, duration: 0.08)
                }
            }
    }
}

/// وجه الكرت: إطار كريمي وصورة الغرض بالنص
private struct ItemCardFace: View {
    let item: SoundItem
    var showsSoundIcon = false

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width

            ZStack {
                RoundedRectangle(cornerRadius: w * 0.08)
                    .fill(SoundColor.cardCream)
                RoundedRectangle(cornerRadius: w * 0.08)
                    .strokeBorder(SoundColor.cardBorder, lineWidth: max(2, w * 0.012))
                RoundedRectangle(cornerRadius: w * 0.05)
                    .strokeBorder(SoundColor.cardInner, lineWidth: max(1, w * 0.007))
                    .padding(w * 0.06)

                art(w)
                    .padding(.horizontal, w * 0.15)
                    .padding(.vertical, w * 0.17)

                if showsSoundIcon {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.system(size: w * 0.12))
                        .foregroundStyle(SoundColor.iconGold)
                        .position(x: w * 0.84, y: w * 0.15)
                }
            }
        }
    }

    @ViewBuilder
    private func art(_ w: CGFloat) -> some View {
        if soundImageExists(item.imageName) {
            Image(item.imageName)
                .resizable()
                .scaledToFit()
        } else {
            // الصورة ما انضافت للحين
            RoundedRectangle(cornerRadius: w * 0.05)
                .strokeBorder(SoundColor.cardBorder, style: StrokeStyle(lineWidth: 2, dash: [8, 6]))
                .overlay {
                    Text("?")
                        .font(.system(size: w * 0.3, weight: .bold))
                        .foregroundStyle(SoundColor.cardBorder)
                }
        }
    }
}

/// زر السماعة الأخضر
private struct SpeakerPill: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Capsule()
                .fill(SoundColor.pillGreen)
                .aspectRatio(250.0 / 113.0, contentMode: .fit)
                .overlay {
                    GeometryReader { geo in
                        Image(systemName: "speaker.wave.3.fill")
                            .resizable()
                            .scaledToFit()
                            .foregroundStyle(.white)
                            .frame(height: geo.size.height * 0.5)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                .shadow(color: .black.opacity(0.25), radius: 8, y: 5)
        }
        .buttonStyle(PressScaleStyle())
        .accessibilityLabel("اسمع الصوت")
    }
}

/// نجوم صغيرة حول الكرت
private struct Sparkles: View {
    let color: Color

    /// مكان كل نجمة (x, y) وحجمها، نسب من الكرت
    private static let spots: [CGRect] = [
        CGRect(x: 0.92, y: 0.04, width: 0.10, height: 0),
        CGRect(x: 0.04, y: 0.30, width: 0.08, height: 0),
        CGRect(x: 0.97, y: 0.62, width: 0.07, height: 0),
        CGRect(x: 0.10, y: 0.96, width: 0.06, height: 0)
    ]

    private func star(_ spot: CGRect, in size: CGSize) -> some View {
        Image(systemName: "sparkle")
            .resizable()
            .scaledToFit()
            .foregroundStyle(color)
            .frame(width: size.width * spot.width)
            .position(x: size.width * spot.minX, y: size.height * spot.minY)
    }

    var body: some View {
        GeometryReader { geo in
            ForEach(Self.spots.indices, id: \.self) { i in
                star(Self.spots[i], in: geo.size)
            }
        }
        .accessibilityHidden(true)
    }
}

/// خطوط الاهتزاز يمين ويسار الكرت الصح
private struct WiggleLines: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let midY = rect.midY
        for (x, dir) in [(rect.minX, CGFloat(-1)), (rect.maxX, CGFloat(1))] {
            path.move(to: CGPoint(x: x, y: midY - 40))
            path.addQuadCurve(to: CGPoint(x: x, y: midY + 40),
                              control: CGPoint(x: x + dir * 14, y: midY))
            path.move(to: CGPoint(x: x + dir * 10, y: midY - 22))
            path.addQuadCurve(to: CGPoint(x: x + dir * 10, y: midY + 22),
                              control: CGPoint(x: x + dir * 18, y: midY))
        }
        return path
    }
}

/// صورة من Assets
private struct SoundPicture: View {
    let name: String

    var body: some View {
        Image(name)
            .resizable()
            .scaledToFit()
    }
}

// MARK: - مساعدات

enum SoundColor {
    static let cardCream = Color(red: 0.98, green: 0.96, blue: 0.89)
    static let cardBorder = Color(red: 0.91, green: 0.84, blue: 0.69)
    static let cardInner = Color(red: 0.90, green: 0.85, blue: 0.74)
    static let iconGold = Color(red: 0.79, green: 0.63, blue: 0.35)
    static let pillGreen = Color(red: 0.17, green: 0.31, blue: 0.27)
    static let glowGold = Color(red: 0.95, green: 0.75, blue: 0.36).opacity(0.85)
    static let glowPeach = Color(red: 0.95, green: 0.64, blue: 0.51).opacity(0.9)
    static let sparkleGold = Color(red: 0.94, green: 0.80, blue: 0.47)
    static let sparklePeach = Color(red: 0.95, green: 0.71, blue: 0.56)
    static let wiggle = Color(red: 0.79, green: 0.72, blue: 0.61)
}

private func soundImageExists(_ name: String) -> Bool {
    #if canImport(UIKit)
    return UIImage(named: name) != nil
    #else
    return NSImage(named: name) != nil
    #endif
}

private extension View {
    /// x وy وwidth نسب من الشاشة (0 إلى 1)، نفس أماكن Sketch
    func soundPlace(x: CGFloat, y: CGFloat, width: CGFloat, in size: CGSize) -> some View {
        self
            .frame(width: size.width * width)
            .position(x: size.width * x, y: size.height * y)
    }
}

#Preview(traits: .landscapeLeft) {
    SoundCardsView(onExit: {})
}
