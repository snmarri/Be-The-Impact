import SwiftUI

// عالم الشبل كامل
struct LionWorld: View {
    var onExit: () -> Void = {}
    var onFinish: () -> Void = {}

    var body: some View {
        WorldView(world: .lion, onExit: onExit, onFinish: onFinish) {
            LionDreamScene()
        } story: { viewModel in
            LionStoryScene(viewModel: viewModel)
        }
    }
}

#Preview(traits: .landscapeLeft) {
    LionWorld()
}
