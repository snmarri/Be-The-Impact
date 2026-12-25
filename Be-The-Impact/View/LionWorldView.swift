//
//  LionWorldView.swift
//  Be-The-Impact
//
//  Created by Tasneem Awad on 15/07/1448 AH.
//

import SwiftUI

struct LionWorldView: View {
    @State private var viewModel = LionViewModel()
    @State private var catJumps = 0
    var isFocusStep: Bool { viewModel.step == .listen || viewModel.step == .record }
    var friendsArrived: Bool {
        viewModel.isEarned(0) && !(viewModel.step == .got && viewModel.itemIndex == 0)
    }
    var showBlanket: Bool { viewModel.isEarned(0) && !isFocusStep }
    let lanternSpots: [CGPoint] = [
        CGPoint(x: 421, y: 252), CGPoint(x: 577, y: 295), CGPoint(x: 657, y: 329),
        CGPoint(x: 463, y: 340), CGPoint(x: 382, y: 382), CGPoint(x: 572, y: 385)
    ]
    let swingTimes: [Double] = [1.6, 1.9, 1.7, 2.0, 1.8, 1.5]

    var body: some View {
        ZStack {
            LionCanvas(fill: true) {
                ZStack(alignment: .topLeading) {
                    Image("forest_night_soft")
                        .resizable()
                        .frame(width: 1376, height: 1032)
                        .blur(radius: isFocusStep ? 8 : 0, opaque: true)
                        .overlay(Color.white.opacity(isFocusStep ? 0.15 : 0))
                        .animation(.easeInOut(duration: 0.6), value: isFocusStep)
                    sceneLayer
                }
            }
            LionCanvas {
                ZStack(alignment: .topLeading) {
                    controlsLayer
                }
            }
        }
    }

    // MARK: - Layers

    var sceneLayer: some View {
        ZStack(alignment: .topLeading) {
            if viewModel.step == .dream {
                dreamScene
                    .transition(.identity)
            } else {
                storyScene
                    .transition(.identity)
            }

            if viewModel.step == .find || isFocusStep {
                Image("cat_listen")
                    .resizable().scaledToFit()
                    .place(x: 40, y: 600, width: 250, height: 359)
                    .transition(.identity)
            }

            if viewModel.step == .find {
                needBubble
            }

            if viewModel.step == .got {
                gotExtras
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
                nextButton
                if viewModel.step == .got {
                    LionConfetti()
                        .place(x: 65, y: 560, width: 200, height: 200)
                }
            }
        }
        .animation(.easeInOut(duration: 0.5), value: isFocusStep)
    }

    var topBar: some View {
        ZStack(alignment: .topLeading) {
            LionRope(items: viewModel.items, earnedCount: viewModel.earnedCount)
                .place(x: 428, y: 40, width: 520, height: 160)

            LionLetterSign(letter: .sheen)
                .place(x: 1116, y: 78, width: 220, height: 190)
        }
    }

    // MARK: - Dream screen

    var dreamScene: some View {
        ZStack(alignment: .topLeading) {
            Image("tree_dark")
                .resizable()
                .scaledToFit()
                .place(x: 330, y: 140, width: 420, height: 555)

            Image("cub_sad")
                .resizable()
                .scaledToFit()
                .place(x: 820, y: 560, width: 230, height: 322)

            Image("cat_point")
                .resizable()
                .scaledToFit()
                .place(x: 40, y: 600, width: 250, height: 359)
            
            dreamCloud
        }
    }
    var dreamCloud: some View {
        ZStack(alignment: .topLeading) {
            LionCloudShape()
                .fill(.white)
                .shadow(color: .black.opacity(0.15), radius: 10, y: 4)
                .place(x: 690, y: 214, width: 460, height: 316)

            Circle().fill(.white)
                .place(x: 876, y: 516, width: 28, height: 28)
            Circle().fill(.white)
                .place(x: 862, y: 552, width: 16, height: 16)

            Image("tree")
                .resizable().scaledToFit()
                .place(x: 810, y: 272, width: 110, height: 160)

            Ellipse()
                .fill(lionCoral)
                .place(x: 790, y: 432, width: 300, height: 30)

            Image("goat")
                .resizable().scaledToFit()
                .place(x: 790, y: 342, width: 74, height: 106)
            Image("bunny")
                .resizable().scaledToFit()
                .place(x: 866, y: 378, width: 40, height: 74)
            Image("cake")
                .resizable().scaledToFit()
                .place(x: 912, y: 354, width: 76, height: 96)
            Image("cub_dance")
                .resizable().scaledToFit()
                .place(x: 996, y: 326, width: 84, height: 126)
            Image("duck")
                .resizable().scaledToFit()
                .place(x: 812, y: 414, width: 36, height: 44)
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
        .place(x: 1166, y: 812, width: 160, height: 160)
    }
    
    // MARK: - Listen and record screens

    func focusControls(isListening: Bool) -> some View {
        let color = isListening ? lionTeal : lionCoral

        return ZStack(alignment: .topLeading) {
            LionRope(items: viewModel.items, earnedCount: viewModel.earnedCount)
                .blur(radius: 6)
                .opacity(0.7)
                .place(x: 428, y: 40, width: 520, height: 160)

            LionLetterSign(letter: .sheen)
                .scaleEffect(1.25)
                .place(x: 578, y: 230, width: 220, height: 190)

            

            if isListening {
                bigButton(symbol: "speaker.wave.2.fill", color: color) {
                    viewModel.speakerTapped()
                }
                .place(x: 608, y: 525, width: 160, height: 160)

                Image(systemName: "wave.3.right",
                      variableValue: Double(viewModel.listenCount) / Double(viewModel.listensNeeded))
                    .font(.system(size: 70, weight: .bold))
                    .foregroundStyle(.white)
                    .place(x: 780, y: 560, width: 90, height: 90)
            } else {
                bigButton(symbol: "mic.fill", color: color) {
                    viewModel.recordingFinished(success: true)
                    }
                
                .place(x: 608, y: 525, width: 160, height: 160)

                Image(systemName: "waveform")
                    .font(.system(size: 56, weight: .bold))
                    .foregroundStyle(.yellow)
                    .place(x: 648, y: 705, width: 80, height: 70)

                if viewModel.shouldSuggestListening {
                    hearAgainButton
                        .place(x: 370, y: 560, width: 110, height: 110)
                }

                Button("✗ Wrong (test)") {
                    viewModel.recordingFinished(success: false)
                }
                .buttonStyle(.borderedProminent)
                .place(x: 40, y: 40, width: 220, height: 60)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: viewModel.step)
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
                .background(Circle().fill(lionTeal))
                .shadow(color: lionTeal.opacity(0.7), radius: 16)
        }
        .phaseAnimator([1.0, 1.15]) { content, scale in
            content.scaleEffect(scale)
        } animation: { _ in
            .easeInOut(duration: 0.6)
        }
    }
    // MARK: - Got screen

    var gotExtras: some View {
        ZStack(alignment: .topLeading) {
            if viewModel.itemIndex == 0 {
                Image("bunny")
                    .resizable().scaledToFit()
                    .transition(.opacity)
                    .place(x: 1098, y: 628, width: 34, height: 62)
                Image("goat")
                    .resizable().scaledToFit()
                    .transition(.opacity)
                    .place(x: 1147, y: 595, width: 76, height: 103)
                Image("duck")
                    .resizable().scaledToFit()
                    .transition(.opacity)
                    .place(x: 1224, y: 638, width: 36, height: 46)
            }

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
                .place(x: 30, y: 571, width: 270, height: 388)
                .transition(.identity)
        }
    }

    
    // MARK: - Test panel (temporary)

    var testPanel: some View {
        VStack(spacing: 24) {
            Text("Step: \(String(describing: viewModel.step))")
            Text("Item: \(viewModel.currentItem.imageName)")
            Text("Listens: \(viewModel.listenCount)   Wrong tries: \(viewModel.failedTries)")

            switch viewModel.step {
            case .dream, .find, .got:
                Button("Next →") { viewModel.nextTapped() }
            case .listen:
                Button("🔊 Listen") { viewModel.speakerTapped() }
            case .record:
                HStack {
                    Button("🎤 Correct") { viewModel.recordingFinished(success: true) }
                    Button("🎤 Wrong") { viewModel.recordingFinished(success: false) }
                    Button("🔊 Hear again") { viewModel.backToListening() }
                }
            }

            if viewModel.shouldSuggestListening {
                Text("Hint: try listening again!")
            }
            if viewModel.worldFinished {
                Text("World finished 🎉")
            }
        }
        .font(.title)
        .padding(40)
        .background(.white.opacity(0.85), in: RoundedRectangle(cornerRadius: 24))
        .buttonStyle(.borderedProminent)
    }
    // MARK: - Story scene (changes as items are earned)

    var cubPose: String {
        let index = viewModel.itemIndex
        if viewModel.step == .got {
            return ["cub_wonder", "cub_clap", "cub_dance"][index]
        } else {
            return index == 0 ? "cub_sad" : "cub_wave"
        }
    }

    var storyScene: some View {
        ZStack(alignment: .topLeading) {
            storyBackdrop
                .blur(radius: isFocusStep ? 8 : 0)

            Image(cubPose)
                .resizable().scaledToFit()
                .place(x: 811, y: 555, width: 248, height: 327)
        }
    }

    var storyBackdrop: some View {
        ZStack(alignment: .topLeading) {
            Image(viewModel.isEarned(0) ? "tree_lit" : "tree_dark")
                .resizable().scaledToFit()
                .id(viewModel.isEarned(0))
                .transition(.opacity)
                .place(x: 330, y: 140, width: 420, height: 555)
            if viewModel.isEarned(0) {
                ForEach(0..<lanternSpots.count, id: \.self) { index in
                    LionLantern(swingTime: swingTimes[index])
                        .place(x: lanternSpots[index].x, y: lanternSpots[index].y,
                               width: 50, height: 66)
                }
                .transition(.opacity)
            }

            if showBlanket {
                Ellipse()
                    .fill(lionCoral)
                    .overlay(Ellipse().stroke(lionBrown.opacity(0.5), lineWidth: 5))
                    .overlay(Ellipse().stroke(lionCream.opacity(0.8), lineWidth: 4).padding(16))
                    .place(x: 470, y: 790, width: 380, height: 90)
            }

            if viewModel.isEarned(1) {
                Image("cake")
                    .resizable().scaledToFit()
                    .transition(.scale(scale: 0.2, anchor: .bottom).combined(with: .opacity))
                    .place(x: 585, y: 705, width: 150, height: 150)
            }

            if friendsArrived {
                Image("goat")
                    .resizable().scaledToFit()
                    .transition(.opacity)
                    .place(x: 990, y: 600, width: 150, height: 210)
                Image("bunny")
                    .resizable().scaledToFit()
                    .place(x: 380, y: 730, width: 70, height: 130)
                Image("duck")
                    .resizable().scaledToFit()
                    .place(x: 1150, y: 740, width: 80, height: 90)
            }
        }
    }
    // MARK: - Find screen

    

    var needBubble: some View {
        ZStack(alignment: .topLeading) {
            LionCloudShape()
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
        .phaseAnimator([false, true]) { content, isUp in
            content.offset(y: isUp ? -10 : 0)
        } animation: { _ in
            .easeInOut(duration: 1.8)
        }
    }
}

#Preview(traits: .landscapeLeft) {
    LionWorldView()
}
