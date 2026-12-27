import SwiftUI

struct LionLantern: View {
    let swingTime: Double

    var body: some View {
        Image("lantern")
            .resizable().scaledToFit()
            .background(
                Circle()
                    .fill(Color(red: 1, green: 0.85, blue: 0.45))
                    .frame(width: 95, height: 95)
                    .blur(radius: 20)
                    .phaseAnimator([0.35, 0.75]) { glow, amount in
                        glow.opacity(amount)
                    } animation: { _ in
                        .easeInOut(duration: 1.4)
                    }
            )
            .phaseAnimator([false, true]) { lantern, swingRight in
                lantern.rotationEffect(.degrees(swingRight ? 5 : -5), anchor: .top)
            } animation: { _ in
                .easeInOut(duration: swingTime)
            }
            .accessibilityHidden(true)
    }
}
