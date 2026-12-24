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
        default:
            EmptyView()
        }
    }

    @ViewBuilder
    var controlsLayer: some View {
        topBar
        switch viewModel.step {
        case .dream:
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
}

#Preview(traits: .landscapeLeft) {
    LionWorldView()
}
