import SwiftUI

// الشاشة مصممة على مقاس الآيباد برو ١٣ (1376×1032) وتتكبر وتتصغر لأي آيباد
struct WorldCanvas<Content: View>: View {
    let fill: Bool
    let content: Content

    init(fill: Bool = false, @ViewBuilder content: () -> Content) {
        self.fill = fill
        self.content = content()
    }

    var body: some View {
        GeometryReader { geo in
            let scaleX = geo.size.width / 1376
            let scaleY = geo.size.height / 1032
            let scale = fill ? max(scaleX, scaleY) : min(scaleX, scaleY)

            content
                .frame(width: 1376, height: 1032, alignment: .topLeading)
                .scaleEffect(scale)
                .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
        .ignoresSafeArea()
    }
}

extension View {
    func place(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) -> some View {
        self
            .frame(width: width, height: height, alignment: .bottom)
            .position(x: x + width / 2, y: y + height / 2)
    }
}
