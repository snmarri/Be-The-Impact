import SwiftUI

struct DalRoomView: View {
    var vm: DalLessonViewModel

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

                FloorItems(vm: vm, w: w, h: h)

                Image(catImage)
                    .resizable().scaledToFit()
                    .frame(height: h * 0.38)
                    .position(x: w * 0.13, y: h * 0.71)

                Image(bearImage)
                    .resizable().scaledToFit()
                    .frame(height: h * 0.38)
                    .position(x: w * 0.50, y: h * 0.66)

                bubble.position(x: w * 0.64, y: h * 0.30)

                ItemStrip(vm: vm).position(x: w * 0.50, y: h * 0.12)
                if vm.step == .reward {
                    BigStars(size: h * 0.05).position(x: w * 0.50, y: h * 0.235)
                }
                DalLetterSign(size: h * 0.20).position(x: w * 0.90, y: h * 0.17)
                MapButton { vm.goMap() }.position(x: w * 0.06, y: h * 0.09)
                ArrowButton { advance() }.position(x: w * 0.92, y: h * 0.86)
            }
            .frame(width: w, height: h)
        }
        .ignoresSafeArea()
    }

    @ViewBuilder private var bubble: some View {
        if vm.step == .intro {
            ThoughtBubble {
                HStack(spacing: 10) {
                    Image("bike").resizable().scaledToFit().frame(height: 80)
                    Image("notebook").resizable().scaledToFit().frame(height: 60)
                    Image("bucket_honey").resizable().scaledToFit().frame(height: 60)
                    Image("grandma").resizable().scaledToFit().frame(height: 90)
                }
            }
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
        case .reward: vm.next()
        default:      break
        }
    }
}
