import SwiftUI

struct MapView: View {
    // كم مرحلة خلصت. تنحفظ، ولما يخلص آخر عالم ترجع من الصفر
    @State private var done = 0
    @State private var loadedProgress = false
    @Environment(ProgressStore.self) private var store: ProgressStore?
    @State private var playing: Int? = nil
    @State private var catX = 0.737
    @State private var walking = false
    @State private var showSplash = true
    @State private var showLobby = true     // الشاشة الرئيسية: القصص أو أصوات حولنا
    @State private var showSounds = false   // لعبة أصوات حولنا
    @State private var showCelebration = false  // احتفال الحيوانات بعد آخر عالم
    
    let sounds = ["مممم", "آآآ", "شششش"]
    let images = ["bear", "MapGoat", "Lion"]
    let shadows = ["bear", "GoatShadow", "LionShadow"]
    // صورة هدف كل قصة داخل الدائرة: سيكل الدب، قارب العنزة، فانوس الشبل
    let goals = ["map_bike", "map_boat", "map_lantern"]
    let places = [0.857, 0.51, 0.174]
    let catPlaces = [0.737, 0.66, 0.35, 0.31]

    var body: some View {
        screens
            .onAppear(perform: loadProgress)
    }

    /// أول ما ينفتح التطبيق: الخريطة تكمل من وين وقف الطفل
    func loadProgress() {
        guard !loadedProgress, let store else { return }
        loadedProgress = true
        done = store.completedCount
        catX = catPlaces[min(done, 3)]
    }

    @ViewBuilder
    var screens: some View {
        if showSplash {
            Image("Splash")
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()
                .statusBarHidden()
                .task {
                    try? await Task.sleep(for: .seconds(2))
                    showSplash = false
                }
        } else if showCelebration {
            CelebrationView(onDone: {
                // خلص كل العوالم: الخريطة تبدأ من جديد
                done = 0
                catX = catPlaces[0]
                showCelebration = false
                showLobby = true
            })
        } else if showSounds {
            SoundCardsView(onExit: { showSounds = false })
        } else if showLobby {
            LobbyView(onStories: { showLobby = false },
                      onSounds: { showSounds = true },
                      soundsLocked: false)   // أصوات حولنا مفتوحة عشان نجربها
        } else if let level = playing {
            world(level)
        } else {
            map
        }
    }

    /// العوالم بالترتيب: د (الدب)، م (الماعز)، ش (الشبل)
    @ViewBuilder
    func world(_ level: Int) -> some View {
        switch level {
        case 0:
            MmmLessonView(onExit: exitWorld, onFinish: { finishWorld(0) })
        case 1:
            GoatWorld(onExit: exitWorld, onFinish: { finishWorld(1) })
        default:
            LionWorld(onExit: exitWorld, onFinish: { finishWorld(2) })
        }
    }

    func exitWorld() {
        playing = nil
    }

    func finishWorld(_ level: Int) {
        if level == done {
            done += 1
            walking = true
            // توه خلص آخر عالم: كل الحيوانات يحتفلون
            if done == 3 {
                showCelebration = true
            }
        }
        store?.completeWorld(LingSound.allCases[level])
        // آخر عالم: نمسح الحفظ عشان المرة الجاية تبدأ من الأول
        if done == 3 {
            store?.resetAll()
        }
        playing = nil
    }

    var map: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                Image("BackGround")
                    .resizable()
                    .scaledToFill()
                    .frame(width: w, height: h)
                    .ignoresSafeArea()

                Path { p in
                    p.move(to: CGPoint(x: w * 0.174, y: h * 0.86))
                    p.addCurve(to: CGPoint(x: w * 0.857, y: h * 0.86),
                               control1: CGPoint(x: w * 0.38, y: h * 0.91),
                               control2: CGPoint(x: w * 0.62, y: h * 0.81))
                }
                .stroke(Color.white.opacity(0.85), lineWidth: w * 0.008)

                ForEach(0..<3, id: \.self) { i in
                    character(i, w: w, h: h)
                    letterButton(i, w: w, h: h)
                }

                Image(done == 0 || done == 3 ? "Cat" : "CatWalk")
                    .resizable().scaledToFit()
                    .frame(height: h * 0.26)
                    .position(x: w * catX, y: h * 0.65)

                // يرجع للشاشة الرئيسية
                HomeButton { showLobby = true }
                    .position(x: w * 0.06, y: h * 0.09)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6)) {
                catX = catPlaces[min(done, 3)]
            } completion: {
                walking = false
            }
        }
    }

    func character(_ i: Int, w: CGFloat, h: CGFloat) -> some View {
        let hidden = i > done || (i == done && walking)

        return Image(hidden ? shadows[i] : images[i])
            .resizable().scaledToFit()
            .frame(height: h * 0.165)
            .position(x: w * places[i], y: h * 0.70)
    }

    func letterButton(_ i: Int, w: CGFloat, h: CGFloat) -> some View {
        let locked = i > done
        let gold = Color(red: 0.93, green: 0.73, blue: 0.34)
        let cream = Color(red: 1.0, green: 0.98, blue: 0.93)
        let color = locked ? Color.black.opacity(0.4)
            : i < done ? gold
            : cream

        return Button {
            playing = i
        } label: {
            ZStack {
                Circle()
                    .fill(color)
                    .shadow(color: i == done ? .yellow : .clear, radius: w * 0.015)

                if i < done {
                    Circle().stroke(cream, lineWidth: w * 0.005)
                }

                if locked {
                    Image(systemName: "lock")
                        .font(.system(size: w * 0.032, weight: .bold))
                        .foregroundStyle(.white)
                } else {
                    Image(goals[i])
                        .resizable()
                        .scaledToFit()
                        .padding(w * 0.016)
                        .accessibilityHidden(true)
                }

                if i < done {
                    Image(systemName: "star.fill")
                        .font(.system(size: w * 0.03))
                        .foregroundStyle(gold)
                        .offset(x: w * 0.04, y: -w * 0.04)
                }
            }
            .frame(width: w * 0.1, height: w * 0.1)
        }
        .buttonStyle(.plain)
        .disabled(locked || walking)
        .position(x: w * places[i], y: h * 0.86)
    }
}

#Preview(traits: .landscapeLeft) {
    MapView()
}
