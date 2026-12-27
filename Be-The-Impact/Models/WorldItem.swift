import Foundation

// أداة يجمعها الطفل في أي عالم (مثل الشجرة أو الدلو)
struct WorldItem: Identifiable {
    let id = UUID()
    let imageName: String          // صورة الإنجاز (بالحبل)
    var bubbleImage: String? = nil // صورة غيمة "وش يحتاج" لو تختلف عن الإنجاز

    var shadowImageName: String {
        imageName + "_shadow"
    }

    /// لو ما فيه صورة خاصة للغيمة، نستخدم صورة الإنجاز نفسها
    var bubbleImageName: String {
        bubbleImage ?? imageName
    }
}
