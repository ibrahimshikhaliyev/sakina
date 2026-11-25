import Foundation

// Texts the iPhone's Settings needs and the Android app doesn't have: the state of the notification permission,
// the way to iPhone Settings, the Persistent banner tip, the before-sleep reminder at a set time and the adhkar
// layout. The Russian, Azerbaijani and Turkish ones are drafts to check.
extension TranslationLanguage {
    /// The heading of the notification permission row.
    var notificationsTitle: String {
        pick("Notifications", "Уведомления", "Bildirişlər", "Bildirimler")
    }

    var notificationsAllowed: String {
        pick("Allowed", "Разрешены", "İcazə verilib", "İzin verildi")
    }

    /// Allowed only to arrive quietly in Notification Center (iOS's provisional permission).
    var notificationsQuietly: String {
        pick("Allowed quietly: no sound and no banner", "Разрешены тихо: без звука и баннера",
             "Səssiz icazə verilib: səs və banner olmadan", "Sessizce izin verildi: ses ve afiş yok")
    }

    var notificationsDenied: String {
        pick("Not allowed: reminders can't appear", "Не разрешены: напоминания не появятся",
             "İcazə verilməyib: xatırlatmalar görünməyəcək", "İzin verilmedi: hatırlatmalar görünmez")
    }

    /// Not asked yet (the button under it asks).
    var notificationsNotAsked: String {
        pick("Not allowed yet", "Ещё не разрешены", "Hələ icazə verilməyib", "Henüz izin verilmedi")
    }

    var openIphoneSettings: String {
        pick("Open iPhone Settings", "Открыть настройки iPhone", "iPhone ayarlarını aç", "iPhone Ayarları'nı aç")
    }

    /// How to keep a reminder on screen until it's answered (iPhone's own setting).
    var persistentBannerTip: String {
        pick("To keep each reminder on screen until you answer it: iPhone Settings → Notifications → Sakina → Banner Style → Persistent.",
             "Чтобы напоминание оставалось на экране, пока вы не ответите: Настройки iPhone → Уведомления → Sakina → Стиль баннеров → Постоянно.",
             "Xatırlatma cavab verənə qədər ekranda qalsın deyə: iPhone ayarları → Bildirişlər → Sakina → Banner üslubu → Daimi.",
             "Her hatırlatma siz yanıtlayana dek ekranda kalsın diye: iPhone Ayarları → Bildirimler → Sakina → Afiş Stili → Kalıcı.")
    }

    /// Under "Before sleep": on iPhone it comes at its time (Android waits for the phone to go on charge).
    func bedtimeAtHint(_ time: String) -> String {
        pick("Every evening at \(time)", "Каждый вечер в \(time)", "Hər axşam saat \(time)", "Her akşam saat \(time)")
    }

    /// The row that chooses between the adhkar one by one and as a list (on Android, a link on the Adhkar page).
    var adhkarShowAs: String {
        pick("Show the adhkar", "Показывать азкары", "Zikrləri göstər", "Zikirleri göster")
    }
}
