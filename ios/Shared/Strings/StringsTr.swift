import Foundation

/**
 * Turkish interface text (Türkçe). Same members and order as English and Russian (StringsEn.swift, StringsRu.swift).
 * Turkish needs no plural after numbers ("5 dakika"), and placeholders stand alone, without suffixes
 * that would need vowel harmony ("$time saatine kadar", not "$time'e kadar").
 */
struct TurkishStrings: Strings {
    let done = "Tamam"
    let skip = "Atla"
    let cancel = "İptal"
    let save = "Kaydet"
    let add = "Ekle"
    let delete = "Sil"
    let allow = "İzin ver"
    let back = "‹ Geri"
    let off = "Kapalı"
    let settings = "Ayarlar"
    func today(_ count: Int) -> String { "Bugün: \(count)" }
    func todayOfGoal(_ count: Int, goal: Int) -> String { "Bugün: \(count) / \(goal)" }
    func ofGoal(_ count: Int, goal: Int) -> String { "\(count) / \(goal)" }
    let quote = "“Dikkat edin, kalbler ancak Allah'ı anmakla huzura kavuşur.” — Ra'd 13:28"
    let weekdaysShort = ["Pzt", "Sal", "Çar", "Per", "Cum", "Cmt", "Paz"]
    let everyDay = "Her gün"
    let weekdays = "Pzt–Cum"
    func minutes(_ n: Int) -> String { "\(n) dakika" }
    func days(_ n: Int) -> String { "\(n) gün" }
    func zikrCount(_ n: Int) -> String { "\(n) zikir" }

    let todayTitle = "Bugün"
    func allTime(_ n: Int) -> String { "Toplam: \(n)" }
    func thisMonth(_ active: Int, days: Int) -> String { "Bu ay: \(daysOf(active, days: days))" }
    func daysOf(_ active: Int, days: Int) -> String { "\(active) / \(days) gün" }
    let welcomeBack = "Tekrar hoş geldiniz. Bir zikirle başlayın — bu kadarı yeter."
    let goalReached = "Hedefe ulaşıldı — Maşallah!"
    let paused = "Duraklatıldı"
    func pausedUntil(_ time: String) -> String { "\(time) saatine kadar duraklatıldı" }
    func quietUntil(_ time: String) -> String { "Sessiz saatler: \(time) saatine kadar" }
    func nextAt(_ time: String) -> String { "Sonraki hatırlatma: \(time)" }
    let tip = "İpucu: saymak için hatırlatmanın kendisine dokunun."
    let remindNow = "Şimdi hatırlat"
    let pause = "Duraklat"
    let resume = "Devam et"
    let pauseTitle = "Hatırlatmaları duraklat"
    let pause30 = "30 dakika"
    let pause60 = "1 saat"
    let pauseForever = "Ben devam ettirene kadar"
    let tasbihCounter = "Tesbih sayacı"
    let tasbihCounterHint = "Namazdan sonra 33 · 33 · 34 ya da serbest sayım"
    let morningAdhkar = "Sabah zikirleri"
    let eveningAdhkar = "Akşam zikirleri"
    let adhkarHint = "Ayetel Kürsi, İhlas, Felak, Nas ve dahası"
    let prayerTimes = "Namaz vakitleri"
    let prayerNames = ["Sabah", "Güneş", "Öğle", "İkindi", "Akşam", "Yatsı"]
    let setUpPrayer = "Namaz vakitlerini ayarla"
    let setUpPrayerHint = "Namaz sırasında hatırlatmalar durur, namazdan sonra tesbih hatırlatması gelir"
    let history = "Geçmiş"
    let last7 = "7 gün"
    let last30 = "30 gün"
    func averagePerDay(_ n: Int) -> String { "Ortalama: günde \(n)" }
    let notificationsOffTitle = "Bildirimler kapalı"
    let notificationsOffBody = "Hatırlatmalar bildirim olarak gelir. Onları görebilmek için bildirimleri açın."
    let turnOn = "Aç"
    let fullScreenTitle = "Hatırlatma ekranda kalsın"
    let fullScreenBody = "Tam ekran bildirimlere izin verin; böylece hatırlatma bildirim panelinde kaybolmak yerine siz dokunana kadar ekranın üstünde bekler."
    let batteryTitle = "Hatırlatmalar zamanında gelsin"
    let batteryBody = "Samsung, pil tasarrufu için uygulamaları uyutabilir; bu da hatırlatmaları geciktirir ya da durdurur. Sakina'nın arka planda çalışmasına izin verin."

    let sectionReminders = "Hatırlatmalar"
    let interval = "Ne sıklıkla"
    func intervalValue(_ minutes: Int) -> String {
        switch minutes {
        case 1: return "Her dakika"
        case 60: return "Her saat"
        case 120: return "2 saatte bir"
        default: return "\(minutes) dakikada bir"
        }
    }
    let randomInterval = "Rastgele, 5–15 dakikada bir"
    let lockedInterval = "Telefon kilitliyken"
    let lockedSame = "Her zamanki gibi"
    let alert = "Uyarı"
    let alertSound = "Ses ve titreşim"
    let alertVibrate = "Yalnızca titreşim"
    let alertSilent = "Sessiz"
    let stayOnScreen = "Yanıtlanana kadar ekranda kalsın"
    let stayOnScreenHint = "Telefonu kullanırken hatırlatma panelde kaybolmak yerine üstte bekler"
    let mindfulDone = "Bilinçli “Tamam”"
    let mindfulDoneHint = "Hatırlatmaya dokununca bir kart açılır; “Tamam” 2 saniye sonra etkinleşir — zikri gerçekten söylemeniz için zaman"
    let fridaySalawat = "Cuma günleri daha çok salavat"
    let fridaySalawatHint = "Cuma günü hatırlatmaların yaklaşık yarısında salavat gelir"
    let sectionQuiet = "Sessiz saatler"
    let quietHint = "Bu saatlerde telefon hatırlatmaz. İşteyken Mac'iniz hatırlatır."
    let quietWork = "İş"
    let quietSleep = "Uyku"
    let changeHours = "Saatleri değiştir"
    let start = "Başlangıç"
    let end = "Bitiş"
    let daysTitle = "Günler"
    let sectionGoal = "Günlük hedef"
    let dailyGoal = "Günlük hedef"
    let sectionZikr = "Zikir"
    let zikrList = "Zikir listesi"
    func zikrInReminders(_ enabled: Int, total: Int) -> String { "Hatırlatmalarda: \(enabled) / \(total)" }
    let language = "Dil"
    let sectionPrayer = "Namaz vakitleri"
    let location = "Konum"
    let locationNotSet = "Belirlenmedi"
    let useMyLocation = "Konumumu kullan"
    let enterCoordinates = "Koordinat gir"
    let latitude = "Enlem (ör. 41.01)"
    let longitude = "Boylam (ör. 28.98)"
    let locationFailed = "Konumunuz alınamadı. Konumu açın ya da koordinat girin."
    let method = "Hesaplama yöntemi"
    let asr = "İkindi vakti"
    let asrStandard = "Standart (Şafii, Maliki, Hanbeli)"
    let asrHanafi = "Hanefi"
    let pauseForNamaz = "Namaz sırasında hatırlatmaları duraklat"
    let tasbihAfterNamaz = "Namazdan sonra tesbih hatırlatması"
    let tasbihAfterNamazHint = "Namaz molası bitince tesbih için bir hatırlatma"

    let adhan = "Ezan"
    let adhanAllPrayers = "Beş vaktin hepsi"
    let adhanPrayersTitle = "Bu vakitlerde ezan"
    let adhanSound = "Ezan sesi"
    let adhanBuiltIn = "Yerleşik ezan"
    let adhanFromPhone = "Telefondan seç…"
    let adhanFajrSound = "Sabah ezanı sesi"
    let adhanSameAsOthers = "Diğerleriyle aynı"
    let adhanFajrHint = "Yerleşik kayıt, “es-salâtu hayrun mine'n-nevm” olmadan okunan normal ezandır. Sabah için telefonunuza kaydettiğiniz bir sabah ezanını seçebilirsiniz."
    let adhanThroughSilent = "Sessiz modda bile"
    let adhanThroughSilentHint = "Alarm gibi çalar; telefon sessizdeyken ya da Rahatsız Etmeyin modundayken de"
    let adhanListen = "Ezanı dinle"
    let adhanNeedsLocation = "Ezanın namaz vakitlerini bilmesi için yukarıda konumunuzu belirleyin."
    func adhanTitle(_ prayer: String) -> String { "Ezan · \(prayer)" }
    func adhanText(_ prayer: String) -> String { "\(prayer) namazının vakti girdi" }
    let stop = "Durdur"
    let channelAdhan = "Ezan"
    let channelAdhanHint = "Namaz vakitlerinde ezan"

    let qibla = "Kıble"
    let qiblaNeedsLocation = "Ayarlar → Namaz vakitleri bölümünde konumunuzu belirleyin; kıble yönü burada görünecek."
    let qiblaSetLocation = "Konum belirle"
    let qiblaFromNorth = "kuzeyden"
    let qiblaToMakkah = "Mekke'ye"
    let qiblaFacing = "Kıbleye dönüksünüz"
    func qiblaTurn(_ right: Bool, degrees: Int) -> String { right ? "\(degrees)° sağa dönün" : "\(degrees)° sola dönün" }
    let qiblaHoldFlat = "Telefonu düz tutun, metal ve mıknatıslardan uzakta"
    let qiblaCalibrate = "Pusulanın kalibre edilmesi gerekiyor: telefonu havada 8 çizer gibi hareket ettirin"
    let qiblaNoCompassTitle = "Bu telefonda pusula yok"
    func qiblaNoCompass(_ degrees: Int) -> String { "Kıble, kuzeyden saat yönünde \(degrees)°. Kadranda kuzey üsttedir." }
    let compassPoints = ["K", "D", "G", "B"]
    func km(_ n: Int) -> String { "\(groupedNumber(n, locale: TranslationLanguage.turkish.locale)) km" }
    func qiblaSummary(_ degrees: Int, km: Int) -> String { "Kuzeyden \(degrees)° · Mekke'ye \(self.km(km))" }
    let sectionAdhkar = "Sabah-akşam zikirleri"
    let adhkarReminders = "Sabah ve akşam zikirlerini hatırlat"
    let morning = "Sabah"
    let evening = "Akşam"

    let zikrListHint = "Hatırlatmalarda görmek istediğiniz zikirleri işaretleyin ya da kendi zikrinizi ekleyin."
    let addZikr = "+  Zikir ekle"
    let myZikr = "Zikirlerim"
    let builtIn = "Yerleşik"
    let noZikrYet = "Henüz zikir eklemediniz. Kendi zikrinizi eklemek için “Zikir ekle”ye dokunun."
    let editZikr = "Zikri düzenle"
    let arabic = "Arapça"
    let transliteration = "Okunuşu"
    func meaningIn(_ language: TranslationLanguage) -> String {
        switch language {
        case .english: return "İngilizce anlamı"
        case .russian: return "Rusça anlamı"
        case .azerbaijani: return "Azerbaycanca anlamı"
        case .turkish: return "Türkçe anlamı"
        }
    }
    let formHint = "Arapçasını, okunuşunu ya da ikisini birden doldurun. Anlamlar isteğe bağlıdır: sizin dilinizdeki boşsa hatırlatma başka bir dildekini gösterir."
    let formError = "Arapçasını ya da okunuşunu doldurun"
    let deleteTitle = "Bu zikir silinsin mi?"
    func deleteMessage(_ name: String) -> String { "“\(name)” listenizden kaldırılacak." }
    let export = "Dışa aktar"
    let `import` = "İçe aktar"
    let nothingToExport = "Dışa aktarılacak bir zikir henüz eklemediniz."
    func imported(_ n: Int) -> String { n == 0 ? "Bu dosyada yeni zikir yok." : "\(zikrCount(n)) eklendi." }
    let importFailed = "Bu dosya okunamadı."
    let exported = "Zikir listeniz kaydedildi."

    let tasbih = "Tesbih"
    let afterNamaz = "Namazdan sonra"
    let freeCount = "Serbest sayım"
    let order = "Sıra"
    let subhanFirst = "Önce Sübhanallah (33 · 33 · 34)"
    let akbarFirst = "Önce Allahu Ekber (34 · 33 · 33)"
    let target = "Hedef"
    let noTarget = "Hedef yok"
    let tapAnywhere = "Herhangi bir yere dokunun ya da ses tuşuna basın"
    let reset = "Sıfırla"
    let tasbihComplete = "Tamamlandı — Allah kabul etsin"

    let tapCard = "Her söyleyişinizde karta dokunun"
    let oneByOne = "Tek tek"
    let asList = "Liste halinde"
    let previous = "‹ Önceki"
    let next = "Sonraki ›"
    let tapOrVolume = "Herhangi bir yere dokunun ya da ses tuşuna basın"
    func times(_ n: Int) -> String { "×\(n)" }
    let adhkarComplete = "Hepsi okundu — Allah kabul etsin"

    let channelReminders = "Zikir hatırlatmaları"
    let channelVibrate = "Zikir hatırlatmaları (titreşim)"
    let channelSilent = "Zikir hatırlatmaları (sessiz)"
    let channelOther = "Zikirler ve tesbih"
    let tasbihNotifTitle = "Namazdan sonra tesbih"
    let tasbihNotifText = "33 Sübhanallah · 33 Elhamdülillah · 34 Allahu Ekber"
    let openCounter = "Sayacı aç"
    let adhkarNotifText = "Okumak için dokunun"

    let widgetDescription = "Güncel zikir, bugünkü sayı ve Tamam düğmesi"
    let sectionAppearance = "Görünüm"
    func themeHint(_ theme: AppTheme) -> String {
        switch theme {
        case .sage: return "Sakin, yumuşak bir yeşil ve sıcak beyaz."
        case .sea: return "Turkuaz: mavi-yeşil, insanı en çok dinlendiren tonlar."
        case .sand: return "Zeytin yeşiliyle sıcak kum rengi: yumuşak ve sıcacık."
        case .sky: return "Yumuşak mavi ve inci beyazı: aydınlık ve ferah."
        case .night: return "Parlayan altınla koyu lacivert, hep koyu. Varsayılan."
        case .emerald: return "Altınla derin zümrüt yeşili, hep koyu."
        case .dusk: return "Yumuşak lavantayla mor alacakaranlık, hep koyu."
        case .moon: return "Gümüşle mavi-siyah bir gece, hep koyu."
        }
    }
    let nextAtLabel = "Sonraki"
    let pausedUntilLabel = "Duraklatma bitişi"
    let quietUntilLabel = "Sessizlik bitişi"
    let nextPrayer = "Sonraki namaz"
    func inTime(_ time: String) -> String { "\(time) sonra" }
    let sectionWidgets = "Widget'lar ve kısayollar"
    let widgets = [
        ("Güncel zikir", "4 × 2 · zikir, bugünkü sayı ve Tamam"),
        ("Tesbih", "2 × 2 · 33 · 33 · 34 saymak için dokunun"),
        ("Sonraki namaz", "4 × 1 · geri sayım; uzatırsanız tüm vakitler"),
        ("Namaz vakitleri", "4 × 1 · simgeli tüm vakitler, şimdiki ve sonraki vurgulu"),
        ("Tamam düğmesi", "1 × 1 · bir dokunuş bir zikir sayar"),
        ("Zikirler", "4 × 1 · sabah ya da akşam, kaçını okuduğunuz"),
        ("Bugün", "2 × 2 · hedefe ilerleme ve bu ayki günler"),
        ("Son 7 gün", "4 × 2 · her gün için bir çubuk"),
        ("Hatırlatmalar", "2 × 1 · sonraki hatırlatma ve Duraklat düğmesi"),
    ]
    let widgetsHint = "Ana ekranınıza eklemek için bir widget'a dokunun. Tesbih, zikirler ve “Şimdi hatırlat” için uygulama simgesine basılı tutun."
    let widgetsManual = "Ana ekranınızda boş bir yere basılı tutun, “Widget'lar”a dokunun ve Sakina'yı bulun."
    let tileLabel = "Zikir"
    let tileAdd = "Hızlı paneldeki Duraklat düğmesi"
    let tileAddHint = "Hatırlatmaları hızlı panelden duraklatın ya da devam ettirin"

    let fatigueNote = "Daha seyrek hatırlatıyorum — meşgul görünüyorsunuz"
    let remindAsUsual = "Her zamanki gibi hatırlat"
    let wird = "Günde 100"
    let wirdComplete = "Bugün hepsi 100'er kez söylendi"
    func wirdProgress(_ done: Int, total: Int) -> String { "Bugün \(done) / \(total) tamamlandı" }
    let sleepAdhkar = "Uyumadan önce"
    let sleepAdhkarHint = "Ayetel Kürsi, Bakara suresinin sonu, İhlas, Felak, Nas ve tesbih"
    let islamicCalendar = "Hicri takvim"
    func inDays(_ n: Int) -> String {
        switch n {
        case 0: return "bugün"
        case 1: return "yarın"
        default: return "\(n) gün sonra"
        }
    }
    let thisMonthTitle = "Bu ay"
    let gardenHint = "zikirli her gün bir yaprak, hedefe ulaşılan gün altın"
    let bedtimeTitle = "Uyumadan önce"
    let bedtimeText = "Ayetel Kürsi, Bakara suresinin son iki ayeti, İhlas, Felak, Nas ve tesbih"
    let open = "Aç"
    func tomorrowIs(_ name: String) -> String { "Yarın: \(name)" }
    let momentLeavingTitle = "Evden çıkarken"
    let momentComingTitle = "Eve girerken"
    let momentRidingTitle = "Arabada"
    func pauseBefore(_ app: String) -> String { "\(app) açılmadan önce" }
    let zikrTime = "Zikir vakti"
    func pauseHint(_ n: Int) -> String { n == 1 ? "Bir kez söyleyin, sonra daireye dokunun." : "\(n) kez söyleyin, her seferinde daireye dokunun." }
    let notNow = "Şimdi değil"
    func continueTo(_ app: String) -> String { "\(app) uygulamasını aç" }
    func closedToday(_ n: Int) -> String { "Bugün \(n) kez “Şimdi değil” dediniz 🌿" }
    let showVirtues = "Faziletleri göster"
    let showVirtuesHint = "Zikirle ilgili bir hadis ya da ayet, kaynağıyla"
    let lessWhenBusy = "Meşgulken daha az hatırlat"
    let lessWhenBusyHint = "Art arda 3 hatırlatma yanıtsız kalınca o gün için aralık iki katına (sonra üç katına) çıkar. Tek bir “Tamam” her şeyi eski haline getirir."
    let adhkarTiming = "Ne zaman hatırlatılsın"
    let adhkarAfterPrayer = "Sabah ve ikindi vaktinden sonra"
    let adhkarFixed = "Belirli saatlerde"
    let adhkarNeedsLocation = "Konumunuz gerekir (Namaz vakitleri). Belirlenene kadar belirli saatler kullanılır."
    func afterFajr(_ minutes: Int) -> String { minutes == 0 ? "Sabah vakti girince" : "Sabah vaktinden \(minutes) dk sonra" }
    func afterAsr(_ minutes: Int) -> String { minutes == 0 ? "İkindi vakti girince" : "İkindi vaktinden \(minutes) dk sonra" }
    let wirdReminder = "“Günde 100” hatırlatması"
    func wirdReminderHint(_ time: String) -> String { "Bitmemişse saat \(time)" }
    let reminderTime = "Hatırlatma saati"
    let sectionMoments = "Sünnet anlar"
    let momentsHint = "Sünnet olan anda kısa bir dua. Sessiz saatlerde de gelir, çünkü az önce yaptığınız bir şeyin ardından gelir."
    let momentHome = "Evden çıkarken ve eve girerken"
    func homeWifiIs(_ name: String) -> String { "Ev Wi-Fi ağınıza göre: \(name)" }
    let momentHomeHint = "Ev Wi-Fi ağınızdan tanınır"
    let homeWifiChange = "Ev Wi-Fi ağı"
    let momentCar = "Arabaya binerken"
    func carIs(_ name: String) -> String { "Telefon şuna bağlandığında: \(name)" }
    let momentCarHint = "Arabanın Bluetooth'undan tanınır"
    let momentBedtime = "Uyumadan önce"
    func momentBedtimeHint(_ time: String) -> String { "Saat \(time) sonrasında telefonu şarja taktığınızda" }
    let bedtimeFrom = "Başlangıç"
    let sectionCalendar = "Hicri takvim"
    let hijriAdjust = "Hicri tarih"
    func daysOffset(_ n: Int) -> String {
        if n == 0 { return "Düzeltme yok" }
        return "\(n > 0 ? "+" : "−")\(abs(n)) gün"
    }
    let hijriAdjustHint = "Hesaplanır (Ümmü'l-Kurâ). Topluluğunuz ayı hilale göre bir gün önce ya da sonra başlattıysa düzeltin."
    let fastingReminders = "Oruç hatırlatmaları"
    func fastingRemindersHint(_ time: String) -> String { "Arefe, Aşure, beyaz günler ve Şevval'in altı günü öncesindeki akşam, saat \(time)" }
    let mondayThursday = "Pazartesi ve perşembe"
    let mondayThursdayHint = "Bir önceki akşam da hatırlat"
    let specialZikr = "Özel günlerde özel zikir"
    let specialZikrHint = "Zilhicce'de tekbir, Arefe duası, Kadir Gecesi duası"
    let sectionAppPause = "Uygulamalardan önce mola"
    let appPause = "Dikkat dağıtan uygulamalardan önce mola"
    let appPauseHint = "Uygulama açılmadan önce zikir vakti"
    let appPauseApps = "Uygulamalar"
    let appPauseTimes = "Zikri söyleyin"
    func timesCount(_ n: Int) -> String { n == 1 ? "Bir kez" : "\(n) kez" }
    let appPauseNone = "Seçilmedi"
    let appPauseSetupTitle = "İki izin gerekiyor"
    let appPauseSetupShort = "Kullanım erişimi ve diğer uygulamaların üzerinde gösterme. Ayarlamak için dokunun."
    let appPauseUsageBody = "Adım 1/2: Kullanım erişimi.\n\nBu izin, uygulamanın hangi uygulamayı açtığınızı görmesini sağlar — başka hiçbir şeyi değil: ne ekrandakileri ne de mesajlarınızı.\n\nSonraki ekranda Sakina'yı bulun, açın ve geri dönün."
    let appPauseOverlayBody = "Adım 2/2: Diğer uygulamaların üzerinde gösterme.\n\nBu izin, molanın açtığınız uygulamanın üzerinde görünmesini sağlar.\n\nSonraki ekranda bunu Sakina için açın ve geri dönün.\n\nAndroid “Kısıtlanmış ayar” derse: “Uygulama bilgileri”ne, ardından ⋮ (sağ üst) → “Kısıtlanmış ayarlara izin ver”e dokunun ve tekrar deneyin."
    func appPauseWatching(_ apps: String) -> String { "Açık: \(apps)" }
    let openSettings = "Ayarları aç"
    let appInfo = "Uygulama bilgileri"
    let usageAccessName = "Kullanım erişimi"
    let overlayName = "Diğer uygulamaların üzerinde göster"
    let appPauseBlockedTitle = "Hâlâ kapalı"
    func appPauseBlocked(_ what: String) -> String { "Sakina için “\(what)” hâlâ kapalı.\n\nAnahtar griyse ve Android “Kısıtlanmış ayar” ya da “Uygulamanın erişimi reddedildi” dediyse, uygulama Play Store'dan değil bir dosyadan yüklendiği için Android bunu engellemiştir. İzin vermek için:\n\n1. “Uygulama bilgileri”ne dokunun.\n2. ⋮ (sağ üst) → “Kısıtlanmış ayarlara izin ver”e dokunun ve PIN'iniz ya da parmak izinizle onaylayın.\n3. Buraya dönüp açın.\n\n⋮ menüsü yoksa önce anahtarı bir kez açmayı deneyin, sonra tekrar bakın." }
    let tryAgain = "Tekrar dene"
    let permissionMissing = "İzin verilmedi, bu yüzden kapalı kalıyor."
    let homePermissionBody = "Evinizi tanımak için uygulamanın bağlı olduğunuz Wi-Fi ağının adını bilmesi gerekir. Android, Wi-Fi adlarını yalnızca konum erişimi olan uygulamalara verir.\n\nUygulama konumunuzu asla kullanmaz ve hiçbir yere göndermez — yalnızca Wi-Fi adını karşılaştırır."
    let proceed = "Devam"
    let homeBackgroundBody = "Uygulama kapalıyken de Wi-Fi ağını fark edebilmesi için sonraki ekranda “Her zaman izin ver”i seçin."
    let homeNoWifi = "Ev Wi-Fi ağınıza bağlanıp tekrar deneyin. (Hızlı panelde Konum açık olmalı.)"
    func homeConfirm(_ wifi: String) -> String { "“\(wifi)” ev Wi-Fi ağınız olarak kullanılsın mı?\n\nEve girerken: telefon bu ağa bağlandığında. Evden çıkarken: telefon mobil veriye geçtikten yaklaşık bir dakika sonra." }
    let noBluetoothDevices = "Eşlenmiş Bluetooth cihazı yok. Önce telefonu arabanızla eşleyin."
    let chooseCar = "Arabanızın Bluetooth'u"

    let tabAdhkar = "Zikirler"
    let tabProgress = "İlerleme"
    func ofGoalToday(_ goal: Int) -> String { "BUGÜN · HEDEF \(goal)" }
    let statToday = "bugün"
    let statThisMonth = "bu ay zikirli gün"
    let statGoalDays = "hedefe ulaşılan gün"
    let statAllTime = "toplam"
    let todaysAdhkar = "Bugünün zikirleri"
    let badgeNow = "Şimdi"
    func durationShort(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes) dk" }
        if minutes % 60 == 0 { return "\(minutes / 60) sa" }
        return "\(minutes / 60) sa \(minutes % 60) dk"
    }
    let wirdShort = "×100"
    let sleepShort = "Uyku"
    let swipeHint = "Sonraki için kaydırın · saymak için karta dokunun"
    func round(_ n: Int) -> String { "Tur \(n) · her turda 33 tane" }
    let counted = "sayıldı"
    let mashaAllah = "Maşallah"
    let legendGoal = "Hedefe ulaşıldı"
    let legendSome = "Biraz zikir"
    let legendMissed = "Kaçırıldı"
    func goalLine(_ goal: Int) -> String { "hedef \(goal)" }
    let countOne = "Bir say"
    let undoOne = "Birini geri al"
    func hijriYear(_ year: Int) -> String { "\(year) H." }
    let freeVerseMeaning = "Allah'ı çok anın. (Ahzab 33:41)"

    let tourLabel = "Hoş geldiniz"
    let tipLabel = "Biliyor muydunuz?"
    let tourClose = "Kapat"
    let tourNext = "İleri"
    let tourStart = "Başlayalım"
    let tipTry = "Dene"
    func tipCount(_ n: Int, total: Int) -> String { "\(n) / \(total)" }
    let tourReminderTitle = "Bekleyen bir hatırlatma"
    let tourReminderBody = "Seçtiğiniz aralıkta ekranın üstünde bir zikir belirir: Arapçası, okunuşu ve anlamı. Söyleyin ve saymak için hatırlatmaya dokunun. Telefonu kullanırken panelde kaybolmak yerine üstte bekler."
    let tourDayTitle = "Gününüze nazik"
    let tourDayBody = "İş ve uyku için sessiz saatler, namaz sırasında mola. Telefon kilitliyken ya da meşgulken daha az hatırlatma. Kesintisiz gün sayacı da yok: kaçırılan bir gün hiçbir şeyi silmez."
    let tourAppTitle = "Her şey elinizin altında"
    func tourAppBody(_ tabs: [String]) -> String { "Altta: \(tabs.dropLast(1).joined(separator: ", ")) ve \(tabs.last ?? ""). Kendi zikirlerinizi Ayarlar'daki ilk karttan ekleyin. Bugün sekmesi de günde bir kez uygulamanın başka neler yapabildiğine dair bir ipucu gösterir." }
    let tipAppPauseTitle = "Uygulamalardan önce mola"
    let tipAppPauseBody = "Instagram, YouTube ya da seçtiğiniz herhangi bir uygulamadan önce zikir vakti: bir zikri birkaç kez söyleyin. Sonra devam edin ya da ana ekrana dönün."
    let tipMomentsTitle = "Doğru anda sünnet"
    let tipMomentsBody = "Evden çıkarken ve eve girerken, arabada ve uyumadan önce dualar. Telefon o anı ev Wi-Fi ağınızdan, arabanın Bluetooth'undan ve uyku saatinizden anlar."
    let tipAdhkarTitle = "Hikâye gibi zikirler"
    let tipAdhkarBody = "Sabah ve akşam zikirleri, her biri ayrı bir kartta: söyledikçe dokunun ya da ses tuşlarıyla sayın. ×100 bölümünde, zikirlerde söyledikleriniz zaten sayılır."
    let tipPrayerTitle = "Namaz vakitleri ve ezan"
    let tipPrayerBody = "Konumunuzu belirleyin: namaz vakitlerini görün, ezanı duyun, namaz sırasında hatırlatmaları duraklatın ve namazdan sonra tesbih hatırlatması alın. Bir de kıble pusulası var."
    let tipCalendarTitle = "Hicri takvim"
    let tipCalendarBody = "Beyaz günler, Arefe, Tasua ve Aşure, isterseniz pazartesi ve perşembeler: bir önceki akşam uygulama size orucu hatırlatır."
    let tipWidgetsTitle = "Widget'lar ve hızlı düğme"
    let tipWidgetsBody = "Zikir, tesbih ve namaz vakitleri doğrudan ana ekranınızda; hızlı ayarlar panelinde de bir Duraklat düğmesi."
    let featuresSection = "Özellikler"
    let featuresRow = "Özellik turu"
    let motto = "Allah'ı an, huzur bul"
    func versionLine(_ version: String) -> String { "Sürüm \(version)" }
    func featuresRowHint(_ count: Int) -> String { "Uygulamanın neler yapabildiğine dair \(count) kart" }

    let share = "Paylaş"
    let shareTitle = "Resim olarak paylaş"
    let shareFailed = "Resim oluşturulamadı"
    let sharePost = "Gönderi"
    let shareStory = "Hikâye"
    let shareArabicOnly = "Yalnızca Arapça"
    let shareSaved = "Galeriye kaydedildi"
    let shareSaveFailed = "Resim kaydedilemedi"

    let myDuas = "Dualarım"
    let addDua = "+ Dua ekle"
    let editDua = "Dua"
    let duasIntro = "Etmek istediğiniz dualar ve duaların kabul olduğu vakitler. Her şey yalnızca bu telefonda kalır."
    let timesForDua = "Dua vakitleri"
    func duaTimeName(_ time: DuaTime) -> String {
        switch time {
        case .lastThird: return "Gecenin son üçte biri"
        case .friday: return "Cumanın son saati"
        case .adhan: return "Ezan ile kamet arası"
        }
    }
    func duaTimeShort(_ time: DuaTime) -> String {
        switch time {
        case .lastThird: return "gece"
        case .friday: return "cuma"
        case .adhan: return "ezandan sonra"
        }
    }
    func duaTimeWhen(_ time: DuaTime) -> String {
        switch time {
        case .lastThird: return "Gece, akşam vaktinden sabah vaktine kadar sayılır; son üçte biri sabah vakti girince biter."
        case .friday: return "Cuma günü akşam vaktinden önceki saat."
        case .adhan: return "Her namazda ezandan kamete kadar (uygulama 20 dakika sayar)."
        }
    }
    func duaNotifText(_ time: DuaTime) -> String {
        switch time {
        case .lastThird: return "“Bana kim dua eder ki ona icabet edeyim?”"
        case .friday: return "Cuma günü duaların kabul olduğu saat: onu akşam vaktinden önce arayın."
        case .adhan: return "Ezan ile kamet arasında yapılan dua geri çevrilmez."
        }
    }
    func duaNotifYours(_ n: Int) -> String { "Listenizde \(n) dua var." }
    func duaUntil(_ time: String) -> String { "\(time) saatine kadar" }
    func duaNow(_ name: String, until: String) -> String { "Şimdi: \(lowercasedFirst(name, locale: TranslationLanguage.turkish.locale)), \(until) saatine kadar" }
    func duaNext(_ name: String, at: String) -> String { "Sonraki: \(lowercasedFirst(name, locale: TranslationLanguage.turkish.locale)), \(at)" }
    func duaAdhanNext(_ prayer: String, at: String) -> String { "Sonraki: \(prayer), \(at)" }
    func duaCount(_ n: Int) -> String { n == 0 ? "Henüz dua yok" : "\(n) dua" }
    let duaReminders = "Hatırlatmalar"
    let duaNeedsLocationTitle = "Konumunuzu belirleyin"
    let duaNeedsLocation = "Dua vakitleri namaz vakitlerine göre hesaplanır; bunun için de konumunuz gerekir."
    let duaNeedsLocationShort = "Dua vakitlerini görmek için konumunuzu belirleyin"
    let duaEmpty = "Allah'tan ne istediğinizi yazın: kendiniz, aileniz ya da herhangi biri için. Sonra bu duaları yukarıdaki vakitlerde edin."
    let duasAnswered = "Kabul olanlar — elhamdülillah"
    func answeredOn(_ date: String) -> String { "Kabul oldu: \(date)" }
    let suggestedDuas = "Kur'an ve sünnetten"
    let suggestedDuasHint = "Dualarınıza eklemek için + simgesine dokunun."
    let duaAdded = "Dualarınıza eklendi"
    let duaText = "Duanız, kendi sözlerinizle"
    let duaTextHint = "ör. Annemin sağlığı için"
    let duaArabic = "Arapça (isteğe bağlı)"
    let duaAnsweredSwitch = "Kabul oldu"
    let duaAnsweredHint = "Bugünün tarihiyle kabul olan dualara taşınır"
    let duaFormError = "Duayı ya da Arapçasını yazın"
    let duaDeleteMessage = "Bu dua silinsin mi?"
    let duaFridayHint = "Cuma günleri, akşam vaktinden bir saat önce. Sessiz saatlerde sessizce."
    let duaLastThirdHint = "Her zaman sessiz: ses yok, açılır bildirim yok. Gece kalkanlar için."
    let duaAdhanHint = "Her ezandan birkaç dakika sonra, sessiz saatler dışında."
    let channelDua = "Dua vakitleri"
    let channelDuaQuiet = "Dua vakitleri (sessiz)"
    let tipDuaTitle = "Dualarınız, doğru vakitte"
    let tipDuaBody = "Dualarınızın listesini tutun; duaların kabul olduğu cumanın son saatinde ya da gecenin son üçte birinde nazik bir hatırlatma alın."
}
