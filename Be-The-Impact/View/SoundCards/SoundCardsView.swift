//
//  SoundCardsView.swift
//  Be-The-Impact
//
//  لعبة أصوات حولنا (بطاقات: الطفل يضغط الصورة ويسمع صوتها)
//  ⚠️ مكان مؤقت: صاحبة اللعبة تكمل الشاشة هنا
//
import SwiftUI

struct SoundCardsView: View {
    var onExit: () -> Void

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color(red: 0.99, green: 0.96, blue: 0.88).ignoresSafeArea()

            VStack(spacing: 24) {
                Image("lobby_sounds")
                    .resizable().scaledToFit()
                    .frame(height: 320)
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                Text("أصوات حولنا - قريباً")
                    .font(.largeTitle.bold())
                    .foregroundStyle(Color(red: 0.48, green: 0.31, blue: 0.18))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HomeButton(action: onExit)
                .padding(.top, 40)
                .padding(.leading, 56)
        }
    }
}

#Preview(traits: .landscapeLeft) {
    SoundCardsView(onExit: {})
}
