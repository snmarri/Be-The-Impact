import Foundation

// أداة يجمعها الطفل في أي عالم (مثل الشجرة أو الدلو)
struct WorldItem: Identifiable {
    let id = UUID()
    let imageName: String

    var shadowImageName: String {
        imageName + "_shadow"
    }
}
