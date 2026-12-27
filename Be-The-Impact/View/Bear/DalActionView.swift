import SwiftUI

struct DalActionView: View {
    var vm: DalLessonViewModel

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                Image("bear_home_soft")
                    .resizable().scaledToFill()
                    .frame(width: w, height: h).clipped()
                    .scaleEffect(1.06)
                    .blur(radius: 6)
                Color.white.opacity(0.35)

                FloorItems(vm: vm, w: w, h: h)

                Image("cat_listen")
                    .resizable().scaledToFit()
                    .frame(height: h * 0.35)
                    .position(x: w * 0.26, y: h * 0.69)

                Image("bear_worried")
                    .resizable().scaledToFit()
                    .frame(height: h * 0.37)
                    .opacity(0.55)
                    .position(x: w * 0.50, y: h * 0.64)

                ItemStrip(vm: vm)
                    .opacity(0.7)
                    .position(x: w * 0.50, y: h * 0.11)

                DalLetterSign(size: h * 0.24)
                    .position(x: w * 0.50, y: h * 0.265)

                if vm.step == .listen {
                    bigButton(color: .dalTeal, icon: "speaker.wave.2.fill", size: h * 0.15) {
                        Task { await vm.listenTapped() }
                    }
                    .accessibilityLabel("اسمع الحرف")
                    .position(x: w * 0.50, y: h * 0.59)

                    // أول إنجازين: يد تأشر على السماعة
                    if vm.showsTutorial {
                        TutorialHand(pointing: .up, size: h * 0.08)
                            .position(x: w * 0.50, y: h * 0.75)
                    }

                    Image(systemName: "wave.3.right")
                        .font(.system(size: h * 0.09, weight: .light))
                        .foregroundStyle(.white)
                        .position(x: w * 0.62, y: h * 0.59)
                } else {
                    bigButton(color: .dalCoral, icon: "mic.fill", size: h * 0.15) {
                        Task { await vm.recordAndCheck() }
                    }
                    .disabled(vm.isRecording)
                    .accessibilityLabel(vm.isRecording ? "أسمعك الحين" : "قل الحرف")
                    .position(x: w * 0.50, y: h * 0.59)

                    // أول إنجازين: يد تأشر على المايك (تختفي وقت الطفل يتكلم)
                    if vm.showsTutorial && !vm.isRecording {
                        TutorialHand(pointing: .up, size: h * 0.08)
                            .position(x: w * 0.50, y: h * 0.75)
                    }

                    // الأعمدة تطلع بس وقت الطفل يتكلم (بعد ما يضغط المايك)
                    if vm.isRecording {
                        DalSoundBars(level: vm.soundLevel)
                            .accessibilityHidden(true)
                            .position(x: w * 0.50, y: h * 0.81)
                    }
                }
            }
            .frame(width: w, height: h)
        }
        .ignoresSafeArea()
    }

    private func bigButton(color: Color, icon: String, size: CGFloat,
                           action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack {
                PulseHalo(color: color).frame(width: size * 1.6, height: size * 1.6)
                Circle().fill(color).frame(width: size, height: size).shadow(radius: 6)
                Image(systemName: icon)
                    .font(.system(size: size * 0.4))
                    .foregroundStyle(.white)
            }
        }
        .buttonStyle(.plain)
    }
}
