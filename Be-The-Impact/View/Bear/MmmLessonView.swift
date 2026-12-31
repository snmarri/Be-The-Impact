import SwiftUI

struct MmmLessonView: View {
    @State private var vm = MmmLessonViewModel()
    var onExit: () -> Void = {}
    var onFinish: () -> Void = {}

    var body: some View {
        ZStack {
            switch vm.step {
            case .intro, .find, .reward:  MmmRoomView(vm: vm)
            case .listen, .record:        MmmActionView(vm: vm)
            case .ending:                 MmmEndView(vm: vm)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: vm.step)
        .onAppear {
            vm.onExit = onExit
            vm.onFinish = onFinish
        }
    }
}

#Preview(traits: .landscapeLeft) {
    MmmLessonView()
}
