//
//  LobbyView.swift
//  Be-The-Impact
//
//  أول شاشة بعد البداية: الطفل يختار القصص أو لعبة أصوات حولنا
//
import SwiftUI

struct LobbyView: View {
    var onStories: () -> Void
    var onSounds: () -> Void
    var soundsLocked = true   // لعبة أصوات حولنا مقفلة لين تخلص

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // خلفية سادة كريمية (جدار صفية بدون الأرضية)، عشان البطاقات تبان
                Image("lobby_background")
                    .resizable().scaledToFill()
                    .frame(width: w, height: h).clipped()

                HStack(spacing: w * 0.03) {
                    // يسار: بطاقات الأصوات (لعبة أصوات حولنا) - مقفلة الحين
                    LobbyCard(image: "lobby_sounds", label: "أصوات حولنا",
                              locked: soundsLocked, action: onSounds)
                    // يمين: القصص (القطة تمشي بالطريق)
                    LobbyCard(image: "lobby_stories", label: "القصص", action: onStories)
                }
                .frame(height: h * 0.72)
                .position(x: w * 0.5, y: h * 0.53)
            }
            .frame(width: w, height: h)
        }
        .environment(\.layoutDirection, .leftToRight)
        .ignoresSafeArea()
    }
}

/// بطاقة كبيرة بإطار كريمي، تتحرك شوي، وتصغر لما الطفل يضغطها
struct LobbyCard: View {
    let image: String
    let label: String
    var locked = false
    let action: () -> Void

    private let cream = Color(red: 1.0, green: 0.97, blue: 0.88)
    private let gold = Color(red: 0.98, green: 0.88, blue: 0.62)

    var body: some View {
        Button(action: action) {
            Color.clear
                .aspectRatio(0.62, contentMode: .fit)
                .overlay {
                    Image(image).resizable().scaledToFill()
                }
                .overlay {
                    // مقفلة: الصورة باهتة وعليها قفل
                    if locked {
                        ZStack {
                            Color.black.opacity(0.35)
                            Image(systemName: "lock.fill")
                                .font(.system(size: 46, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 110, height: 110)
                                .background(Circle().fill(Color.black.opacity(0.45)))
                        }
                    }
                }
                .saturation(locked ? 0.3 : 1)
                .clipShape(RoundedRectangle(cornerRadius: 22))
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 32).fill(cream))
                .overlay(RoundedRectangle(cornerRadius: 32).stroke(gold, lineWidth: 5))
                .shadow(color: .black.opacity(0.18), radius: 12, y: 6)
        }
        .buttonStyle(PressScaleStyle())
        .disabled(locked)
        // البطاقة المفتوحة بس تتحرك، عشان الطفل يعرف يضغطها
        .phaseAnimator([false, true]) { card, up in
            card.offset(y: up && !locked ? -6 : 0)
        } animation: { _ in
            .easeInOut(duration: 2.0)
        }
        .accessibilityLabel(locked ? label + " (مقفلة)" : label)
    }
}

/// الزر يصغر شوي وقت الضغط
struct PressScaleStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

/// زر البيت: يرجع للشاشة الرئيسية (اللوبي)
struct HomeButton: View {
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "house.fill")
                .font(.title3)
                .foregroundStyle(Color(red: 0.62, green: 0.41, blue: 0.22))
                .frame(width: 54, height: 54)
                .background(Circle().fill(Color(red: 0.97, green: 0.93, blue: 0.84)))
                .shadow(radius: 3)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("الرئيسية")
    }
}

#Preview(traits: .landscapeLeft) {
    LobbyView(onStories: {}, onSounds: {})
}
