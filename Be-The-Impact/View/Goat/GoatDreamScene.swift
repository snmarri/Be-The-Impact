import SwiftUI

// حلم العنزة: تلعب مع أصحابها (النهاية السعيدة)
// القطة يسار، العنزة يمين (بعيد عن زر التالي)، والغيمة فوقها
struct GoatDreamScene: View {
    var body: some View {
        ZStack(alignment: .topLeading) {
            Twinkles(spots: GoatStoryScene.waterSparkles)

            // أصحابها يلعبون على الجزيرة بالجهة الثانية من القناة
            Image("friends_play")
                .resizable().scaledToFit()
                .place(x: 531, y: 484, width: 175, height: 143)
                .accessibilityHidden(true)

            // العمود مع القفل موجود من البداية
            GoatLock()
                .place(x: 557, y: 684, width: 97, height: 106)

            Image("goat_sad")
                .resizable().scaledToFit()
                .alive(sad: true)
                .place(x: 860, y: 540, width: 260, height: 350)
                .accessibilityLabel("العنزة حزينة")

            Image("cat_point")
                .resizable().scaledToFit()
                .alive()
                .catTilt()
                .place(x: 40, y: 600, width: 250, height: 359)
                .accessibilityLabel("القطة تأشر")

            cloud
        }
    }

    var cloud: some View {
        ZStack(alignment: .topLeading) {
            // نفس مكان وحجم غيمة الأغراض (القارب، المفتاح، المظلة)
            CloudShape()
                .fill(.white)
                .shadow(color: .black.opacity(0.15), radius: 10, y: 4)
                .place(x: 820, y: 270, width: 300, height: 204)

            Circle().fill(.white).place(x: 900, y: 486, width: 26, height: 26)
            Circle().fill(.white).place(x: 892, y: 518, width: 16, height: 16)

            Image("friends_play").resizable().scaledToFit()
                .frame(width: 130)
                .position(x: 925, y: 380)
            Image("goat_jump").resizable().scaledToFit()
                .frame(width: 72)
                .position(x: 1040, y: 378)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("العنزة تحلم تلعب مع أصحابها")
    }
}
