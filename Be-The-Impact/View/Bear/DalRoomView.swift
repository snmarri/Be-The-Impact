import SwiftUI

struct DalRoomView: View {
    var vm: DalLessonViewModel
    @State private var catJumps = 0
    @State private var ridingAway = false   // الدب يروح بالسيكل لعند جدته
    @State private var onBike = false       // الدب ركب السيكل (آخر شاشة قبل جدته)

    private var catImage: String {
        switch vm.step {
        case .reward: return "cat_cheer"
        case .intro:  return "cat_point"
        default:      return "cat_listen"
        }
    }

    private var bearImage: String {
        if onBike { return "bear_bike" }
        return vm.step == .reward ? vm.currentItem.rewardBear : "bear_sad"
    }

    /// مكان القطعة رقم i على السيكل
    private func partPoint(_ i: Int, w: CGFloat, h: CGFloat) -> CGPoint {
        let bikeH = h * 0.304
        let bikeW = bikeH * 1152 / 862
        let left = w * 0.727 - bikeW / 2
        let top = h * 0.695 - bikeH / 2
        let p = vm.partPositions[i]
        return CGPoint(x: left + bikeW * p.x, y: top + bikeH * p.y)
    }

    /// عرض ظل القطعة على السيكل (العجلة أكبر من الكرسي والسلة)
    private func partWidth(_ i: Int, h: CGFloat) -> CGFloat {
        let bikeW = h * 0.304 * 1152 / 862
        return bikeW * [0.37, 0.21, 0.20][i]
    }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                Image("Bear background")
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
                    .position(x: w * 0.177, y: h * 0.584)
                    .allowsHitTesting(false)

                FloorItems(vm: vm, w: w, h: h)

                // السيكل: ينصلح قطعة قطعة (يختفي لما الدب يركبه)
                if !onBike {
                    Image(vm.bikeImage)
                        .resizable().scaledToFit()
                        .frame(height: h * 0.304)
                        .id(vm.bikeImage)
                        .transition(.opacity)
                        .position(x: w * 0.727, y: h * 0.695)
                }

                // ظلال القطع الناقصة على السيكل: تبين وش ناقص
                // (القطعة اللي ندور عليها الحين تنبض)
                if !onBike {
                    ForEach(vm.fixedParts..<vm.items.count, id: \.self) { i in
                        MissingPart(imageName: vm.items[i].shadowImage,
                                    width: partWidth(i, h: h),
                                    pulsing: i == vm.itemIndex && vm.step != .reward)
                            .position(partPoint(i, w: w, h: h))
                    }
                }

                // لمعة على القطعة اللي ركبت للتو
                if vm.step == .reward && !onBike {
                    PartSparkle(size: h * 0.12)
                        .id(vm.itemIndex)
                        .position(partPoint(vm.itemIndex, w: w, h: h))
                }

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
                    .position(x: onBike ? w * 0.727 : w * 0.465, y: h * 0.66)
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

                // الحلم: الدب يسوق السيكل لعند جدته (يعني يحتاج السيكل)
                Image("bear_bike")
                    .resizable().scaledToFit()
                    .frame(height: 108)
                    .position(x: 112, y: 104)
                Image("grandma")
                    .resizable().scaledToFit()
                    .frame(height: 112)
                    .position(x: 196, y: 100)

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
            .accessibilityLabel("الدب يحلم يروح لجدته بالسيكل")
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

    /// آخر إنجاز (السلة): الدب يركب السيكل ويروح لليمين، وبعدها تطلع صورته مع جدته
    private func rideToGrandma() {
        guard !onBike else { return }   // ما نعيدها لو ضغط مرتين
        withAnimation(.easeInOut(duration: 0.3)) {
            onBike = true
        }
        Task {
            try? await Task.sleep(for: .seconds(0.5))
            withAnimation(.easeIn(duration: 1.6)) {
                ridingAway = true
            }
            try? await Task.sleep(for: .seconds(1.7))
            vm.next()
        }
    }
}
