import SwiftUI

struct DalRoomView: View {
    var vm: DalLessonViewModel
    @State private var catJumps = 0
    @State private var ridingAway = false   // الدب يروح بالسيكل لعند جدته

    private var catImage: String {
        switch vm.step {
        case .reward: return "cat_cheer"
        case .intro:  return "cat_point"
        default:      return "cat_listen"
        }
    }

    private var bearImage: String {
        vm.step == .reward ? vm.currentItem.rewardBear : "bear_worried"
    }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                Image("bear_home_soft")
                    .resizable().scaledToFill()
                    .frame(width: w, height: h).clipped()

                // ضوء النار في الدفاية يتحرك
                Circle()
                    .fill(Color(red: 1, green: 0.6, blue: 0.2))
                    .frame(width: h * 0.22, height: h * 0.22)
                    .blur(radius: 30)
                    .phaseAnimator([0.25, 0.5, 0.35, 0.55]) { glow, amount in
                        glow.opacity(amount)
                    } animation: { _ in
                        .easeInOut(duration: 0.5)
                    }
                    .position(x: w * 0.20, y: h * 0.57)
                    .allowsHitTesting(false)

                FloorItems(vm: vm, w: w, h: h)

                Image(catImage)
                    .resizable().scaledToFit()
                    .alive()
                    .catTilt(active: vm.step != .reward)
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
                    .frame(height: h * 0.38)
                    .position(x: w * 0.13, y: h * 0.71)

                Image(bearImage)
                    .resizable().scaledToFit()
                    .alive(sad: vm.step == .find)
                    .id(bearImage)
                    .transition(.opacity)
                    // بعد id، عشان القفزة تشتغل حتى لو تغيرت صورة الدب
                    .happyHop(trigger: catJumps)
                    .frame(height: h * 0.38)
                    // يهتز شوي كأنه يسوق السيكل
                    .rotationEffect(.degrees(ridingAway ? -4 : 0))
                    .position(x: w * 0.50, y: h * 0.66)
                    // يطلع من يمين الشاشة
                    .offset(x: ridingAway ? w * 0.75 : 0)

                bubble
                    .phaseAnimator([false, true]) { content, isUp in
                        content.offset(y: isUp ? -10 : 0)
                    } animation: { _ in
                        .easeInOut(duration: 1.8)
                    }
                    .position(x: w * 0.64, y: h * 0.30)

                ItemStrip(vm: vm).position(x: w * 0.50, y: h * 0.12)
                DalLetterSign(size: h * 0.20).position(x: w * 0.90, y: h * 0.17)
                MapButton { vm.goMap() }.position(x: w * 0.06, y: h * 0.09)
                ArrowButton { advance() }.position(x: w * 0.92, y: h * 0.86)

                // أول إنجازين: يد تأشر على زر التالي
                if vm.showsTutorial {
                    TutorialHand(pointing: .down, size: h * 0.08)
                        .position(x: w * 0.92, y: h * 0.74)
                        .transition(.opacity)
                }

                if vm.step == .reward {
                    Confetti()
                        .position(x: w * 0.13, y: h * 0.62)

                    // الإنجاز يطير لإطاره بالحبل
                    FlyingReward(imageName: vm.currentItem.doneImage,
                                 from: CGPoint(x: w * 0.50, y: h * 0.50),
                                 to: CGPoint(x: w * 0.50 + CGFloat(vm.itemIndex - 1) * 94,
                                             y: h * 0.12),
                                 startSize: h * 0.22,
                                 endSize: 56)
                }
            }
            .frame(width: w, height: h)
            .onChange(of: vm.step) { _, newStep in
                if newStep == .reward { catJumps += 1 }
            }
        }
        .ignoresSafeArea()
    }

    @ViewBuilder private var bubble: some View {
        if vm.step == .intro {
            ZStack {
                CloudShape()
                    .fill(.white)
                    .shadow(color: .black.opacity(0.15), radius: 10, y: 4)
                    .frame(width: 290, height: 198)
                    .position(x: 145, y: 99)

                Image("grandma_hug")
                    .resizable().scaledToFit()
                    .frame(height: 120)
                    .position(x: 148, y: 102)

                Circle().fill(.white)
                    .frame(width: 26, height: 26)
                    .position(x: 92, y: 216)
                Circle().fill(.white)
                    .frame(width: 16, height: 16)
                    .position(x: 80, y: 242)
            }
            .frame(width: 290, height: 250)
            .offset(y: 20)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("الدب يحلم يحضن جدته")
        } else if vm.step == .find {
            ThoughtBubble {
                Image(vm.currentItem.image)
                    .resizable().scaledToFit().frame(height: 90)
            }
        }
    }

    private func advance() {
        switch vm.step {
        case .intro:  vm.goFind()
        case .find:   vm.goListen()
        case .reward:
            if vm.itemIndex == vm.items.count - 1 {
                rideToGrandma()
            } else {
                vm.next()
            }
        default:      break
        }
    }

    /// آخر إنجاز (السيكل): الدب يسوق لليمين، وبعدها تطلع صورته مع جدته
    private func rideToGrandma() {
        guard !ridingAway else { return }   // ما نعيدها لو ضغط مرتين
        withAnimation(.easeIn(duration: 1.6)) {
            ridingAway = true
        }
        Task {
            try? await Task.sleep(for: .seconds(1.7))
            vm.next()
        }
    }
}
