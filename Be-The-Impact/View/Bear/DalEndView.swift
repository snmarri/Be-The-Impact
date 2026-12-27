import SwiftUI

struct DalEndView: View {
    var vm: DalLessonViewModel

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                Image("map_forest")
                    .resizable().scaledToFill()
                    .frame(width: w, height: h).clipped()

                Image("cat_cheer").resizable().scaledToFit()
                    .frame(height: h * 0.40)
                    .position(x: w * 0.12, y: h * 0.74)

                Image("grandma_hug").resizable().scaledToFit()
                    .frame(height: h * 0.55)
                    .position(x: w * 0.50, y: h * 0.66)

                ItemStrip(vm: vm).position(x: w * 0.50, y: h * 0.12)
                BigStars(size: h * 0.05).position(x: w * 0.50, y: h * 0.235)
                DalLetterSign(size: h * 0.20).position(x: w * 0.90, y: h * 0.17)
                ArrowButton { vm.finish() }.position(x: w * 0.92, y: h * 0.86)
            }
            .frame(width: w, height: h)
        }
        .ignoresSafeArea()
    }
}
