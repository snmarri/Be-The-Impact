import SwiftUI

struct DalMapView: View {
    var vm: DalLessonViewModel

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                Image("dal_meadow")
                    .resizable().scaledToFill()
                    .frame(width: w, height: h).clipped()

                // الطريق بين العوالم
                Path { p in
                    p.move(to: CGPoint(x: w * 0.19, y: h * 0.86))
                    p.addCurve(to: CGPoint(x: w * 0.51, y: h * 0.86),
                               control1: CGPoint(x: w * 0.30, y: h * 0.89),
                               control2: CGPoint(x: w * 0.40, y: h * 0.83))
                    p.addCurve(to: CGPoint(x: w * 0.85, y: h * 0.86),
                               control1: CGPoint(x: w * 0.62, y: h * 0.89),
                               control2: CGPoint(x: w * 0.75, y: h * 0.83))
                }
                .stroke(Color.white.opacity(0.85),
                        style: StrokeStyle(lineWidth: 6, lineCap: .round))

                Image("shadow_lion").resizable().scaledToFit()
                    .frame(height: h * 0.22).position(x: w * 0.19, y: h * 0.72)
                Image("shadow_goat").resizable().scaledToFit()
                    .frame(height: h * 0.22).position(x: w * 0.51, y: h * 0.73)

                Image("cat_point").resizable().scaledToFit()
                    .frame(height: h * 0.30).position(x: w * 0.76, y: h * 0.67)
                Image("bear_hello").resizable().scaledToFit()
                    .frame(height: h * 0.20).position(x: w * 0.90, y: h * 0.73)

                // عالم الدال مفتوح
                Button { vm.startWorld() } label: {
                    Text("د")
                        .font(.system(size: h * 0.07, weight: .bold))
                        .foregroundStyle(Color.dalDark)
                        .frame(width: h * 0.15, height: h * 0.15)
                        .background(Circle().fill(Color.dalCream))
                        .shadow(radius: 6)
                }
                .buttonStyle(.plain)
                .position(x: w * 0.85, y: h * 0.86)

                // عوالم مقفلة
                lockedNode.position(x: w * 0.19, y: h * 0.86)
                lockedNode.position(x: w * 0.51, y: h * 0.86)

                Image(systemName: "house.fill")
                    .font(.title3)
                    .foregroundStyle(Color.dalBrown)
                    .frame(width: 54, height: 54)
                    .background(Circle().fill(Color.dalCream))
                    .position(x: w * 0.06, y: h * 0.09)
            }
            .frame(width: w, height: h)
        }
        .ignoresSafeArea()
    }

    private var lockedNode: some View {
        Image(systemName: "lock.fill")
            .font(.title2)
            .foregroundStyle(.white)
            .frame(width: 84, height: 84)
            .background(Circle().fill(Color.black.opacity(0.45)))
    }
}
