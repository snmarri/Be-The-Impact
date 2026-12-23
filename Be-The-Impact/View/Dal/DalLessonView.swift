import SwiftUI

struct DalLessonView: View {
    @State private var vm = DalLessonViewModel()

    var body: some View {
        ZStack {
            switch vm.step {
            case .map:                    DalMapView(vm: vm)
            case .intro, .find, .reward:  DalRoomView(vm: vm)
            case .listen, .record:        DalActionView(vm: vm)
            case .ending:                 DalEndView(vm: vm)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: vm.step)
    }
}

#Preview(traits: .landscapeLeft) {
    DalLessonView()
}
