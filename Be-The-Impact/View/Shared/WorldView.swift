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
                if !viewModel.worldFinished {
                    nextButton
                }
                if viewModel.step == .got {
                    Confetti()
                        .place(x: 65, y: 560, width: 200, height: 200)
                }
                if viewModel.worldFinished {
                    finishedBadge
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .animation(.easeInOut(duration: 0.5), value: isFocusStep)
    }

    var topBar: some View {
        ZStack(alignment: .topLeading) {
            RewardRope(items: viewModel.items, earnedCount: viewModel.earnedCount)
                .place(x: 428, y: 40, width: 520, height: 160)

            LetterSign(letter: viewModel.world.letter)
                .place(x: 1116, y: 78, width: 220, height: 190)
        }
    }

    // MARK: - Buttons

    var nextButton: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.6)) {
                viewModel.nextTapped()
            }
        } label: {
            Image(systemName: "arrow.right")
                .font(.system(size: 60, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 160, height: 160)
                .background(Circle().fill(.green))
        }
        .accessibilityLabel("التالي")
        .place(x: 1166, y: 812, width: 160, height: 160)
    }

    func bigButton(symbol: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 64, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 160, height: 160)
                .background(Circle().fill(color))
                .shadow(color: color.opacity(0.7), radius: 24)
        }
    }

    var hearAgainButton: some View {
        Button {
            viewModel.backToListening()
        } label: {
            Image(systemName: "speaker.wave.2.fill")
                .font(.system(size: 40, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 110, height: 110)
                .background(Circle().fill(worldTeal))
                .shadow(color: worldTeal.opacity(0.7), radius: 16)
        }
        .accessibilityLabel("اسمع الحرف مرة ثانية")
        .phaseAnimator([1.0, 1.15]) { content, scale in
            content.scaleEffect(scale)
        } animation: { _ in
            .easeInOut(duration: 0.6)
        }
    }

    // MARK: - Listen and record screens

    func focusControls(isListening: Bool) -> some View {
        let color = isListening ? worldTeal : worldCoral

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
                    viewModel.speakerTapped()
                }
                .accessibilityLabel("اسمع الحرف")
                .place(x: 608, y: 525, width: 160, height: 160)

                Image(systemName: "wave.3.right",
                      variableValue: Double(viewModel.listenCount) / Double(viewModel.listensNeeded))
                    .font(.system(size: 70, weight: .bold))
                    .foregroundStyle(.white)
                    .accessibilityHidden(true)
                    .place(x: 780, y: 560, width: 90, height: 90)
            } else {
                bigButton(symbol: viewModel.isRecording ? "waveform" : "mic.fill", color: color) {
                    Task { await viewModel.micTapped() }
                }
                .disabled(viewModel.isRecording)
                .scaleEffect(viewModel.isRecording ? 1.12 : 1)
                .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: viewModel.isRecording)
                .accessibilityLabel(viewModel.isRecording ? "أسمعك الحين" : "قل الحرف")
                .place(x: 608, y: 525, width: 160, height: 160)

                Image(systemName: "waveform")
                    .font(.system(size: 56, weight: .bold))
                    .foregroundStyle(.yellow)
                    .opacity(viewModel.isRecording ? 1 : 0.6)
                    .accessibilityHidden(true)
                    .place(x: 648, y: 705, width: 80, height: 70)

                if viewModel.shouldSuggestListening {
                    hearAgainButton
                        .place(x: 370, y: 560, width: 110, height: 110)
                }

                #if DEBUG
                Button("✗ Wrong (test)") {
                    viewModel.recordingFinished(success: false)
                }
                .buttonStyle(.borderedProminent)
                .place(x: 40, y: 40, width: 220, height: 60)
                #endif
            }
        }
        .animation(.easeInOut(duration: 0.5), value: viewModel.step)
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

            Image(viewModel.currentItem.imageName)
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

    var finishedBadge: some View {
        Button(action: onFinish) {
            Text("🎉")
                .font(.system(size: 140))
                .frame(width: 260, height: 260)
                .background(Circle().fill(worldCream))
                .overlay(Circle().stroke(worldBrown, lineWidth: 8))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("خلصت العالم، ارجع للخريطة")
        .place(x: 1100, y: 740, width: 260, height: 260)
    }

    var mapButton: some View {
        Button(action: onExit) {
            Image(systemName: "map")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(worldBrown)
                .frame(width: 90, height: 90)
                .background(Circle().fill(worldCream))
                .shadow(radius: 3)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("الخريطة")
        .place(x: 40, y: 40, width: 90, height: 90)
    }
}
