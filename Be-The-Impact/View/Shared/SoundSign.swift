//
//  SoundSign.swift
//  Be-The-Impact
//
//  خط الصوت الممدود: خط متموج بلون كل عالم (بدون حروف ولا رموز)
//
import SwiftUI

// كل عالم له صوت ممدود ولون
extension ArabicLetter {
    /// لون العالم
    var soundColor: Color {
        switch self {
        case .dal:   return Color(red: 0.90, green: 0.68, blue: 0.20)   // ذهبي - الدب (مممم)
        case .meem:  return Color(red: 0.29, green: 0.62, blue: 0.85)   // أزرق - الماعز (آآآ)
        case .sheen: return Color(red: 0.36, green: 0.68, blue: 0.37)   // أخضر - الشبل (شششش)
        }
    }

    /// الصوت الممدود (تقرأه الشخصية لو ما فيه ملف صوت مسجل)
    var stretchedText: String {
        switch self {
        case .dal:   return "ممممممم"
        case .meem:  return "آآآآآ"
        case .sheen: return "ششششششش"
        }
    }

    /// اسم ملف الصوت المسجل، لو أضفتوه للمشروع (m4a أو mp3 أو wav)
    var soundFile: String {
        switch self {
        case .dal:   return "sound_bear"
        case .meem:  return "sound_goat"
        case .sheen: return "sound_lion"
        }
    }
}

/// خط الصوت: خط متموج طويل، يعني الصوت ممدود
struct SoundTrail: Shape {
    var humps = 6

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let seg = rect.width / CGFloat(humps)
        let mid = rect.midY
        p.move(to: CGPoint(x: rect.minX, y: mid))
        for i in 0..<humps {
            let x0 = rect.minX + CGFloat(i) * seg
            let up = i % 2 == 0
            p.addQuadCurve(to: CGPoint(x: x0 + seg / 2, y: mid),
                           control: CGPoint(x: x0 + seg / 4, y: up ? rect.minY : rect.maxY))
            p.addQuadCurve(to: CGPoint(x: x0 + seg, y: mid),
                           control: CGPoint(x: x0 + seg * 3 / 4, y: up ? rect.maxY : rect.minY))
        }
        return p
    }
}

/// خط الصوت ملوّن، ويقدر يمتلي شوي شوي (progress من 0 لين 1)
struct SoundTrailView: View {
    var color: Color
    var progress: Double = 1
    var showsEmpty = false          // يبين الخط الفاضي (أبيض) تحت
    var lineWidth: CGFloat = 10

    var body: some View {
        ZStack {
            if showsEmpty {
                SoundTrail()
                    .stroke(Color.white.opacity(0.7),
                            style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
            }
            SoundTrail()
                .trim(from: 0, to: progress)
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
        }
        .animation(.linear(duration: 0.1), value: progress)
        .accessibilityHidden(true)
    }
}

#Preview {
    VStack(spacing: 40) {
        SoundTrailView(color: ArabicLetter.dal.soundColor, lineWidth: 18).frame(width: 440, height: 70)
        SoundTrailView(color: ArabicLetter.meem.soundColor, progress: 0.5, showsEmpty: true, lineWidth: 18).frame(width: 440, height: 70)
        SoundTrailView(color: ArabicLetter.sheen.soundColor, lineWidth: 18).frame(width: 440, height: 70)
    }
    .padding()
    .background(Color.gray)
}
