import SwiftUI

// عالم العنزة كامل (نفس خطوات عالم الشبل)
struct GoatWorld: View {
    var onExit: () -> Void = {}
    var onFinish: () -> Void = {}

    var body: some View {
        WorldView(world: .goat, onExit: onExit, onFinish: onFinish) {
            GoatDreamScene()
        } story: { viewModel in
            GoatStoryScene(viewModel: viewModel)
        }
    }
}

#Preview(traits: .landscapeLeft) {
    GoatWorld()
}
