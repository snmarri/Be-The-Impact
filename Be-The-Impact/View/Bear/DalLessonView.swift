import SwiftUI

struct DalLessonView: View {
    @State private var vm = DalLessonViewModel()
    var onExit: () -> Void = {}
    var onFinish: () -> Void = {}

    var body: some View {
        ZStack {
            switch vm.step {
            case .intro, .find, .reward:  DalRoomView(vm: vm)
            case .listen, .record:        DalActionView(vm: vm)
            case .ending:                 DalEndView(vm: vm)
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
    DalLessonView()
}
