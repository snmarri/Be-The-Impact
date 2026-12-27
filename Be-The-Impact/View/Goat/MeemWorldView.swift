//
//  MeemWorldView.swift
//  Be-The-Impact
//
//  Created by SAFIA  on 16/07/1448 AH.
//

import SwiftUI

/// عالم الميم كامل: من M1 إلى M13
struct MeemWorldView: View {
    @State private var viewModel = MeemViewModel()
    private let onExit: () -> Void
    private let onFinish: () -> Void

    /// onExit: طلع بدري من زر الخريطة
    /// onFinish: خلص العالم كله. إذا ما انكتبت تشتغل onExit بدالها
    init(onExit: @escaping () -> Void = {}, onFinish: (() -> Void)? = nil) {
        self.onExit = onExit
        self.onFinish = onFinish ?? onExit
    }

    var body: some View {
        GeometryReader { geo in
            let size = geo.size

            ZStack {
                background(size)
                scene(size)
                rope(size)
                cards(size)

                if viewModel.isPracticing {
                    practiceLayer(size)
                } else {
                    controls(size)
                }
            }
            .frame(width: size.width, height: size.height)
            .animation(.easeInOut(duration: 0.4), value: viewModel.step)
        }
        .ignoresSafeArea()
        // يثبت الأماكن مثل Sketch حتى لو التطبيق عربي
        .environment(\.layoutDirection, .leftToRight)
    }

    // MARK: - الخلفية

    @ViewBuilder
    private func background(_ size: CGSize) -> some View {
        LinearGradient(colors: [.cyan.opacity(0.4), .green.opacity(0.4)],
                       startPoint: .top, endPoint: .bottom)

        if meemImageExists("canal_soft") {
            Image("canal_soft")
                .resizable()
                .scaledToFill()
                .frame(width: size.width, height: size.height)
                .clipped()
        }

        if viewModel.isRaining {
            Color.black.opacity(0.35)
            RainView()
        }
    }

    // MARK: - الشخصيات

    @ViewBuilder
    private func scene(_ size: CGSize) -> some View {
        if viewModel.step == .done {
            picture("rainbow", x: 0.47, y: 0.41, width: 0.35, in: size)
                .opacity(0.7)
            picture("bunny", x: 0.35, y: 0.575, width: 0.045, in: size)
            picture("duck", x: 0.53, y: 0.60, width: 0.045, in: size)
        } else {
            picture("friends_play", x: 0.43, y: 0.55, width: 0.16, in: size)
        }

        // القفل يختفي بعد المفتاح
        if viewModel.collected < 2 {
            Image(systemName: "lock.fill")
                .resizable().scaledToFit()
                .foregroundStyle(MeemColor.gold)
                .padding(12)
                .background(Circle().fill(MeemColor.wood))
                .meemPlace(x: 0.44, y: 0.71, width: 0.06, in: size)
                .accessibilityLabel("القارب مقفل")
        }

        // القارب فاضي لين تركب فيه العنزة وقت المطر
        if (1...2).contains(viewModel.collected) && !viewModel.isRaining {
            picture("boat", x: 0.32, y: 0.67, width: 0.17, in: size)
        }

        goat(size)
        bubble(size)

        if !viewModel.isPracticing {
            picture(catImage, x: 0.12, y: 0.74, width: 0.19, in: size)
        }
    }

    private var catImage: String {
        switch viewModel.step {
        case .intro: return "cat_point"
        case .find, .listen, .recording: return "cat_listen"
        case .got, .done: return "cat_cheer"
        }
    }

    @ViewBuilder
    private func goat(_ size: CGSize) -> some View {
        if viewModel.step == .done {
            picture("goat_umbrella_boat", x: 0.66, y: 0.56, width: 0.23, in: size)
        } else if viewModel.isRaining {
            picture("goat_wet_boat", x: 0.66, y: 0.60, width: 0.20, in: size)
        } else {
            picture(viewModel.isHappy ? "goat_jump" : "goat_sad",
                    x: 0.72, y: 0.76, width: 0.16, in: size)
        }
    }

    // MARK: - غيمة التفكير

    @ViewBuilder
    private func bubble(_ size: CGSize) -> some View {
        switch viewModel.step {
        case .intro:
            // تحلم تلعب مع أصحابها
            picture("thought_cloud", x: 0.632, y: 0.336, width: 0.34, in: size)
            picture("friends_play", x: 0.584, y: 0.349, width: 0.178, in: size)
            picture("goat_jump", x: 0.720, y: 0.348, width: 0.11, in: size)

            picture("star", x: 0.603, y: 0.241, width: 0.02, in: size)
            picture("star", x: 0.635, y: 0.241, width: 0.02, in: size)
            picture("star", x: 0.667, y: 0.241, width: 0.02, in: size)

            thoughtDot(x: 0.682, y: 0.509, width: 0.021, in: size)
            thoughtDot(x: 0.696, y: 0.542, width: 0.012, in: size)

        case .find(let index):
            picture("thought_cloud", x: 0.705, y: 0.36, width: 0.22, in: size)
            picture(viewModel.items[index], x: 0.705, y: 0.38, width: 0.10, in: size)

            if !viewModel.isRaining {
                thoughtDot(x: 0.689, y: 0.521, width: 0.019, in: size)
                thoughtDot(x: 0.704, y: 0.584, width: 0.012, in: size)
            }

        case .listen, .recording, .got, .done:
            EmptyView()
        }
    }

    /// النقط البيضاء بين العنزة والغيمة
    private func thoughtDot(x: CGFloat, y: CGFloat,
                            width: CGFloat, in size: CGSize) -> some View {
        Circle()
            .fill(.white)
            .aspectRatio(1, contentMode: .fit)
            .meemPlace(x: x, y: y, width: width, in: size)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    // MARK: - بطاقات الأغراض

    private func rope(_ size: CGSize) -> some View {
        Path { path in
            path.move(to: CGPoint(x: size.width * 0.31, y: size.height * 0.045))
            path.addQuadCurve(
                to: CGPoint(x: size.width * 0.69, y: size.height * 0.045),
                control: CGPoint(x: size.width * 0.50, y: size.height * 0.09))
        }
        .stroke(MeemColor.wood, style: StrokeStyle(lineWidth: 6, lineCap: .round))
    }

    private func cards(_ size: CGSize) -> some View {
        let xs: [CGFloat] = [0.38, 0.50, 0.62]
        let ys: [CGFloat] = [0.125, 0.14, 0.125]

        return ForEach(viewModel.items.indices, id: \.self) { index in
            MeemItemCard(
                imageName: viewModel.items[index],
                isCollected: index < viewModel.collected,
                isCurrent: index == viewModel.currentItem
            )
            .meemPlace(x: xs[index], y: ys[index], width: 0.08, in: size)
        }
    }

    // MARK: - الأزرار

    @ViewBuilder
    private func controls(_ size: CGSize) -> some View {
        LetterBoard(width: size.width * 0.16)
            .meemPlace(x: 0.89, y: 0.17, width: 0.16, in: size)

        MeemButton(icon: "icon_map", color: MeemColor.cream,
                   label: "الخريطة", action: onExit)
            .meemPlace(x: 0.055, y: 0.075, width: 0.06, in: size)

        if viewModel.isHappy {
            MeemButton(icon: "icon_speaker", color: MeemColor.teal,
                       label: "اسمع الحرف") {
                viewModel.speak()
            }
            .meemPlace(x: 0.89, y: 0.34, width: 0.075, in: size)
        }

        if case .got = viewModel.step {
            HStack(spacing: size.width * 0.015) {
                ForEach(0..<3, id: \.self) { _ in
                    MeemPicture(name: "star")
                }
            }
            .meemPlace(x: 0.50, y: 0.24, width: 0.13, in: size)
        }

        mainButton
            .meemPlace(x: 0.90, y: 0.865, width: 0.12, in: size)
    }

    @ViewBuilder
    private var mainButton: some View {
        switch viewModel.step {
        case .intro, .find, .got:
            MeemButton(icon: "icon_arrow_next", color: MeemColor.leaf, label: "التالي") {
                viewModel.next()
            }
        case .done:
            MeemButton(icon: "icon_arrow_next", color: MeemColor.leaf,
                       label: "الرجوع للخريطة", action: onFinish)
        case .listen, .recording:
            EmptyView()
        }
    }

    // MARK: - السماع والنطق

    @ViewBuilder
    private func practiceLayer(_ size: CGSize) -> some View {
        Color.black.opacity(0.35)

        picture("cat_listen", x: 0.26, y: 0.69, width: 0.17, in: size)

        LetterBoard(width: size.width * 0.20, hasStrings: false)
            .meemPlace(x: 0.50, y: 0.27, width: 0.20, in: size)

        if viewModel.isListening {
            listenButtons(size)
        } else {
            recordButtons(size)
        }
    }

    /// M3: يسمع الحرف، وبعدها يضغط المايك
    @ViewBuilder
    private func listenButtons(_ size: CGSize) -> some View {
        Circle()
            .fill(MeemColor.teal.opacity(0.35))
            .meemPlace(x: 0.50, y: 0.60, width: 0.19, in: size)

        MeemButton(icon: "icon_speaker", color: MeemColor.teal, label: "اسمع الحرف") {
            viewModel.speak()
        }
        .meemPlace(x: 0.50, y: 0.60, width: 0.12, in: size)

        MeemButton(icon: "icon_mic", color: MeemColor.coral, label: "انطق الحرف") {
            Task { await viewModel.micTapped() }
        }
        .meemPlace(x: 0.90, y: 0.865, width: 0.12, in: size)
    }

    /// M4: ينطق الحرف
    @ViewBuilder
    private func recordButtons(_ size: CGSize) -> some View {
        Circle()
            .fill(MeemColor.coral.opacity(0.35))
            .meemPlace(x: 0.50, y: 0.60, width: 0.19, in: size)

        // يسجل الحين، والمودل يتحقق لحاله
        MeemButton(icon: "icon_mic", color: MeemColor.coral, label: "أسمعك الحين") {}
            .disabled(true)
            .meemPlace(x: 0.50, y: 0.60, width: 0.12, in: size)

        SoundBars()
            .frame(height: size.height * 0.08)
            .meemPlace(x: 0.50, y: 0.80, width: 0.09, in: size)
    }

    private func picture(_ name: String, x: CGFloat, y: CGFloat,
                         width: CGFloat, in size: CGSize) -> some View {
        MeemPicture(name: name)
            .meemPlace(x: x, y: y, width: width, in: size)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

// MARK: - المكونات

/// يعرض الصورة، وإذا ما كانت في Assets يكتب اسمها مكانها
struct MeemPicture: View {
    let name: String
    var isShadow = false

    var body: some View {
        if meemImageExists(name) {
            Image(name)
                .renderingMode(isShadow ? .template : .original)
                .resizable()
                .scaledToFit()
                .foregroundStyle(.black.opacity(0.8))
        } else {
            RoundedRectangle(cornerRadius: 12)
                .fill(.white.opacity(0.6))
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    Text(name)
                        .font(.caption)
                        .minimumScaleFactor(0.5)
                        .foregroundStyle(.red)
                        .padding(4)
                }
        }
    }
}

private struct MeemItemCard: View {
    let imageName: String
    let isCollected: Bool
    let isCurrent: Bool

    var body: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(MeemColor.cream)
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                MeemPicture(name: imageName, isShadow: !isCollected)
                    .padding(12)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isCurrent ? MeemColor.gold : MeemColor.wood, lineWidth: 5)
            }
            .overlay(alignment: .topTrailing) {
                if isCollected {
                    MeemPicture(name: "star")
                        .frame(width: 34, height: 34)
                        .offset(x: 10, y: -10)
                }
            }
            .accessibilityHidden(true)
    }
}

private struct MeemButton: View {
    let icon: String
    let color: Color
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Circle()
                .fill(color)
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    GeometryReader { geo in
                        MeemPicture(name: icon)
                            .frame(width: geo.size.width * 0.55,
                                   height: geo.size.height * 0.55)
                            .position(x: geo.size.width / 2,
                                      y: geo.size.height / 2)
                    }
                }
                .shadow(radius: 3, y: 4)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// لوحة الحرف مَ
private struct LetterBoard: View {
    let width: CGFloat
    var hasStrings = true

    var body: some View {
        RoundedRectangle(cornerRadius: width * 0.10)
            .fill(MeemColor.cream)
            .overlay {
                RoundedRectangle(cornerRadius: width * 0.10)
                    .strokeBorder(MeemColor.wood, lineWidth: width * 0.07)
            }
            .overlay {
                Text("م")
                    .font(.system(size: width * 0.5, weight: .bold))
                    .foregroundStyle(MeemColor.ink)
                    .offset(y: width * 0.03)
            }
            .overlay {
                // الفتحة
                Capsule()
                    .fill(MeemColor.coral)
                    .frame(width: width * 0.24, height: width * 0.07)
                    .rotationEffect(.degrees(-15))
                    .offset(y: -width * 0.24)
            }
            .frame(width: width, height: width * 0.88)
            .background(alignment: .top) {
                if hasStrings {
                    HStack(spacing: width * 0.4) {
                        string.rotationEffect(.degrees(20))
                        string.rotationEffect(.degrees(-20))
                    }
                    .offset(y: -width * 0.2)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("حرف الميم بالفتحة")
    }

    private var string: some View {
        Rectangle()
            .fill(MeemColor.wood)
            .frame(width: 4, height: width * 0.24)
    }
}

private struct RainView: View {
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
    }
}

/// شكل فقط. بعدين نربطه بصوت الطفل
private struct SoundBars: View {
    @State private var isUp = false
    private let heights: [CGFloat] = [0.4, 0.7, 1.0, 0.7, 0.4]

    var body: some View {
        HStack(spacing: 6) {
            ForEach(heights.indices, id: \.self) { index in
                Capsule()
                    .fill(MeemColor.gold)
                    .scaleEffect(y: isUp ? heights[index] : 0.25)
                    .animation(.easeInOut(duration: 0.45)
                        .repeatForever(autoreverses: true)
                        .delay(Double(index) * 0.1), value: isUp)
            }
        }
        .onAppear { isUp = true }
        .accessibilityHidden(true)
    }
}

// MARK: - مساعدات

enum MeemColor {
    static let cream = Color(red: 1.00, green: 0.97, blue: 0.91)
    static let wood = Color(red: 0.55, green: 0.38, blue: 0.24)
    static let ink = Color(red: 0.23, green: 0.17, blue: 0.12)
    static let coral = Color(red: 0.85, green: 0.46, blue: 0.35)
    static let leaf = Color(red: 0.37, green: 0.63, blue: 0.32)
    static let teal = Color(red: 0.31, green: 0.61, blue: 0.57)
    static let gold = Color(red: 0.92, green: 0.72, blue: 0.31)
}

func meemImageExists(_ name: String) -> Bool {
    #if canImport(UIKit)
    return UIImage(named: name) != nil
    #else
    return NSImage(named: name) != nil
    #endif
}

extension View {
    /// x وy وwidth نسب من الشاشة (0 إلى 1)
    func meemPlace(x: CGFloat, y: CGFloat, width: CGFloat, in size: CGSize) -> some View {
        self
            .frame(width: size.width * width)
            .position(x: size.width * x, y: size.height * y)
    }
}

#if os(iOS)
#Preview(traits: .landscapeLeft) {
    MeemWorldView()
}
#else
#Preview {
    MeemWorldView()
        .frame(width: 1024, height: 768)
}
#endif
