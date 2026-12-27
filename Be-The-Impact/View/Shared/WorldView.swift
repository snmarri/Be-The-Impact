import SwiftUI

// شاشة عامة لأي عالم.
// الشي اللي يختلف من عالم لعالم: مشهد الحلم (dream) ومشهد القصة (story)
// وكل الباقي (الحبل، الحرف، الاستماع، التسجيل، الاحتفال) واحد للكل
struct WorldView<Dream: View, Story: View>: View {
    @State private var viewModel: WorldViewModel
    @State private var catJumps = 0
    @Environment(ProgressStore.self) private var store: ProgressStore?

    private let dream: Dream
    private let story: (WorldViewModel) -> Story
    private let onExit: () -> Void
    private let onFinish: () -> Void

    /// onExit: رجع للخريطة من زر الخريطة
    /// onFinish: خلص العالم كامل
    init(world: World,
         onExit: @escaping () -> Void = {},
         onFinish: @escaping () -> Void = {},
         @ViewBuilder dream: () -> Dream,
         @ViewBuilder story: @escaping (WorldViewModel) -> Story) {
        _viewModel = State(initialValue: WorldViewModel(world: world))
        self.dream = dream()
        self.story = story
        self.onExit = onExit
        self.onFinish = onFinish
    }

    private var isFocusStep: Bool { viewModel.isFocusStep }

    var body: some View {
        ZStack {
            WorldCanvas(fill: true) {
                ZStack(alignment: .topLeading) {
                    Image(viewModel.world.background)
                        .resizable()
                        .frame(width: 1376, height: 1032)
                        .blur(radius: isFocusStep ? 8 : 0, opaque: true)
                        .overlay(Color.white.opacity(isFocusStep ? 0.15 : 0))
                        .animation(.easeInOut(duration: 0.6), value: isFocusStep)
                        .accessibilityHidden(true)
                    sceneLayer
                }
            }
            WorldCanvas {
                ZStack(alignment: .topLeading) {
                    controlsLayer
                }
            }
        }
        .onAppear(perform: connectStore)
    }

    // يربط العالم بالحفظ
    private func connectStore() {
        let letter = viewModel.world.letter
        viewModel.onItemEarned = { count in
            store?.completeStep(count, in: letter)
        }
        viewModel.onWorldFinished = {
            store?.completeWorld(letter)
        }
    }

    // MARK: - Layers

    var sceneLayer: some View {
        ZStack(alignment: .topLeading) {
            if viewModel.step == .dream {
                dream
                    .transition(.identity)
            } else {
                story(viewModel)
                    .blur(radius: isFocusStep ? 8 : 0)
                    .transition(.identity)
            }

            if viewModel.step == .find || isFocusStep {
                Image("cat_listen")
                    .resizable().scaledToFit()
                    .alive(active: viewModel.step == .find)
                    .catTilt(active: viewModel.step == .find)
                    .place(x: 40, y: 600, width: 250, height: 359)
                    .accessibilityHidden(true)
                    .transition(.identity)
            }

            if viewModel.step == .find {
                needBubble
            }

            if viewModel.step == .got {
                cheeringCat
            }
        }
        .animation(.easeInOut(duration: 0.6), value: viewModel.step)
    }

    var controlsLayer: some View {
        ZStack(alignment: .topLeading) {
            if isFocusStep {
                focusControls(isListening: viewModel.step == .listen)
                    .transition(.opacity)
            } else {
                topBar
                mapButton
                nextButton
                if viewModel.step == .got {
                    Confetti()
                        .place(x: 65, y: 560, width: 200, height: 200)

                    // الإنجاز يطير لإطاره بالحبل
                    FlyingReward(imageName: viewModel.currentItem.imageName,
                                 from: CGPoint(x: 688, y: 480),
                                 to: CGPoint(x: 520 + 168 * CGFloat(viewModel.itemIndex),
                                             y: viewModel.itemIndex == 1 ? 144 : 128))
                }
            }
        }
        .animation(.easeInOut(duration: 0.5), value: isFocusStep)
    }

    var topBar: some View {
        ZStack(alignment: .topLeading) {
            RewardRope(items: viewModel.items, earnedCount: viewModel.earnedCount,
                       newItemIndex: viewModel.step == .got ? viewModel.earnedCount - 1 : nil)
                .place(x: 428, y: 40, width: 520, height: 160)

            // نفس مكان لوحة الحرف في عالم الدب
            LetterSign(letter: viewModel.world.letter)
                .place(x: 1156, y: 81, width: 220, height: 190)
        }
    }

    // MARK: - Buttons

    var nextButton: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.6)) {
                viewModel.nextTapped()
            }
            // بعد آخر إنجاز: نفس زر التالي يرجع الطفل للخريطة
            if viewModel.worldFinished {
                onFinish()
            }
        } label: {
            Image(systemName: "arrow.right")
                .font(.system(size: 42, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 114, height: 114)
                .background(Circle().fill(Color(red: 0.35, green: 0.64, blue: 0.33)))
                .shadow(color: .black.opacity(0.25), radius: 5, y: 5)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("التالي")
        .place(x: 1251, y: 830, width: 114, height: 114)
    }

    // نفس زر السماعة والمايك في عالم الدب
    func bigButton(symbol: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack {
                PulseHalo(color: color)
                    .frame(width: 248, height: 248)
                Circle()
                    .fill(color)
                    .frame(width: 155, height: 155)
                    .shadow(radius: 6)
                Image(systemName: symbol)
                    .font(.system(size: 62))
                    .foregroundStyle(.white)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Listen and record screens

    func focusControls(isListening: Bool) -> some View {
        let color = isListening ? worldButtonTeal : worldButtonCoral

        return ZStack(alignment: .topLeading) {
            RewardRope(items: viewModel.items, earnedCount: viewModel.earnedCount)
                .blur(radius: 6)
                .opacity(0.7)
                .place(x: 428, y: 40, width: 520, height: 160)

            LetterSign(letter: viewModel.world.letter)
                .scaleEffect(1.25)
                .place(x: 578, y: 230, width: 220, height: 190)

            if isListening {
                bigButton(symbol: "speaker.wave.2.fill", color: color) {
                    Task { await viewModel.speakerTapped() }
                }
                .accessibilityLabel("اسمع الحرف")
                .place(x: 564, y: 485, width: 248, height: 248)

                Image(systemName: "wave.3.right")
                    .font(.system(size: 93, weight: .light))
                    .foregroundStyle(.white)
                    .accessibilityHidden(true)
                    .place(x: 819, y: 563, width: 92, height: 92)
            } else {
                bigButton(symbol: "mic.fill", color: color) {
                    Task { await viewModel.micTapped() }
                }
                .disabled(viewModel.isRecording)
                .accessibilityLabel(viewModel.isRecording ? "أسمعك الحين" : "قل الحرف")
                .place(x: 564, y: 485, width: 248, height: 248)

                // الأعمدة تطلع بس وقت الطفل يتكلم (بعد ما يضغط المايك)
                if viewModel.isRecording {
                    DalSoundBars(level: viewModel.soundLevel)
                        .scaleEffect(1.24)
                        .accessibilityHidden(true)
                        .place(x: 638, y: 806, width: 100, height: 60)
                        .transition(.opacity)
                }
            }
        }
        .animation(.easeInOut(duration: 0.5), value: viewModel.step)
        .animation(.easeInOut(duration: 0.3), value: viewModel.isRecording)
    }

    // MARK: - Find screen

    var needBubble: some View {
        ZStack(alignment: .topLeading) {
            CloudShape()
                .fill(.white)
                .shadow(color: .black.opacity(0.15), radius: 10, y: 4)
                .place(x: 820, y: 270, width: 300, height: 204)

            Circle().fill(.white)
                .place(x: 900, y: 486, width: 26, height: 26)
            Circle().fill(.white)
                .place(x: 892, y: 518, width: 16, height: 16)

            Image(viewModel.currentItem.bubbleImageName)
                .resizable().scaledToFit()
                .place(x: 906, y: 304, width: 128, height: 128)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("يحتاج \(viewModel.currentItem.imageName)")
        .phaseAnimator([false, true]) { content, isUp in
            content.offset(y: isUp ? -10 : 0)
        } animation: { _ in
            .easeInOut(duration: 1.8)
        }
    }

    // MARK: - Got screen

    var cheeringCat: some View {
        Image("cat_cheer")
            .resizable().scaledToFit()
            .alive()
            .keyframeAnimator(initialValue: 0.0, trigger: catJumps) { cat, height in
                cat.offset(y: height)
            } keyframes: { _ in
                KeyframeTrack {
                    CubicKeyframe(-70, duration: 0.25)
                    CubicKeyframe(0, duration: 0.25)
                    CubicKeyframe(-45, duration: 0.2)
                    CubicKeyframe(0, duration: 0.2)
                    CubicKeyframe(-20, duration: 0.15)
                    CubicKeyframe(0, duration: 0.15)
                }
            }
            .onAppear { catJumps += 1 }
            .accessibilityLabel("القطة فرحانة")
            .place(x: 30, y: 571, width: 270, height: 388)
            .transition(.identity)
    }

    var mapButton: some View {
        Button(action: onExit) {
            Image(systemName: "map")
                .font(.system(size: 25))
                .foregroundStyle(worldBrown)
                .frame(width: 67, height: 67)
                .background(Circle().fill(worldCream))
                .shadow(radius: 3)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("الخريطة")
        // نفس مكان وحجم زر الخريطة في عالم الدب
        .place(x: 5, y: 60, width: 67, height: 67)
    }
}
