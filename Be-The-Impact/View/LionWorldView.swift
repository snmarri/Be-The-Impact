//
//  LionWorldView.swift
//  Be-The-Impact
//
//  Created by Tasneem Awad on 15/07/1448 AH.
//

import SwiftUI

struct LionWorldView: View {
    @State private var viewModel = LionViewModel()

    var body: some View {
        ZStack {
            LionCanvas(fill: true) {
                ZStack(alignment: .topLeading) {
                    Image("forest_night_soft")
                        .resizable()
                        .frame(width: 1376, height: 1032)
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

    @ViewBuilder
    var sceneLayer: some View {
        switch viewModel.step {
        case .dream:
            dreamScene
        case .find:
            findScene
        default:
            EmptyView()
        }
    }

    @ViewBuilder
    var controlsLayer: some View {
        topBar
        switch viewModel.step {
        case .dream, .find:
            nextButton
        default:
            testPanel
                .place(x: 388, y: 266, width: 600, height: 500)
        }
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
            viewModel.nextTapped()
        } label: {
            Image(systemName: "arrow.right")
                .font(.system(size: 60, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 160, height: 160)
                .background(Circle().fill(.green))
        }
        .place(x: 1166, y: 812, width: 160, height: 160)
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
            Image(viewModel.isEarned(0) ? "tree" : "tree_dark")
                .resizable().scaledToFit()
                .place(x: 330, y: 140, width: 420, height: 555)

            if viewModel.isEarned(1) {
                Ellipse()
                    .fill(lionCoral)
                    .place(x: 470, y: 790, width: 380, height: 90)
                Image("cake")
                    .resizable().scaledToFit()
                    .place(x: 585, y: 680, width: 150, height: 150)
            }

            if viewModel.isEarned(0) {
                Image("goat")
                    .resizable().scaledToFit()
                    .place(x: 990, y: 600, width: 150, height: 210)
                Image("bunny")
                    .resizable().scaledToFit()
                    .place(x: 380, y: 730, width: 70, height: 130)
                Image("duck")
                    .resizable().scaledToFit()
                    .place(x: 1150, y: 740, width: 80, height: 90)
            }

            Image(cubPose)
                .resizable().scaledToFit()
                .place(x: 780, y: 540, width: 220, height: 310)
        }
    }

    // MARK: - Find screen

    var findScene: some View {
        ZStack(alignment: .topLeading) {
            storyScene

            Image("cat_listen")
                .resizable().scaledToFit()
                .place(x: 40, y: 600, width: 250, height: 359)

            needBubble
        }
    }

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
    }
}

#Preview(traits: .landscapeLeft) {
    LionWorldView()
}
