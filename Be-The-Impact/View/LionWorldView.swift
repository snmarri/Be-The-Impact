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
        switch viewModel.step {
        case .dream:
            nextButton
        default:
            testPanel
                .place(x: 388, y: 266, width: 600, height: 500)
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
