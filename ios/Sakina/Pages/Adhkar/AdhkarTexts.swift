import Foundation

// Texts the iPhone's Adhkar tab needs that the Android app doesn't have. (The Russian, Azerbaijani and Turkish
// are drafts to check.)
extension TranslationLanguage {
    /// Under the card of a list with one dhikr: Android's "Tap anywhere or press a volume button" without the
    /// volume buttons, which can't count on iPhone.
    var adhkarTapAnywhere: String {
        pick("Tap anywhere to count",
             "Нажимайте в любом месте, чтобы считать",
             "Saymaq üçün istənilən yerə toxunun",
             "Saymak için herhangi bir yere dokunun")
    }
}
