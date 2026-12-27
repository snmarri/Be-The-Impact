import SwiftUI
import SwiftData

@main struct MyApp: App {
    let container: ModelContainer = {
        do {
            return try ModelContainer(for: WorldProgress.self)
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(container)
    }
}

struct RootView: View {
    @Environment(\.modelContext) private var context
    @State private var store: ProgressStore?

    var body: some View {
        Group {
            if let store {
                HomeView()
                    .environment(store)
            } else {
                ProgressView()
            }
        }
        .onAppear {
            if store == nil {
                store = ProgressStore(context: context)
            }
        }
    }
}
