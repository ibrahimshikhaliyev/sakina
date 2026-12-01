import Foundation

/**
 * The interface in Azerbaijani (North Azerbaijani, Latin script). Same order as English and Russian (StringsEn.swift, StringsRu.swift).
 * Azerbaijani has no plural forms after numbers ("5 dəqiqə"). Time and names are kept out of suffixes
 * ("Fasilənin sonu 18:05", not "18:05-dək"), since the suffix would depend on how the number is read.
 */
struct AzerbaijaniStrings: Strings {
    private var locale: Locale { TranslationLanguage.azerbaijani.locale }

    let done = "Hazır"
    let skip = "Keç"
    let cancel = "Ləğv et"
    let save = "Yadda saxla"
    let add = "Əlavə et"
    let delete = "Sil"
    let allow = "İcazə ver"
    let back = "‹ Geri"
    let off = "Deaktiv"
    let settings = "Ayarlar"
    func today(_ count: Int) -> String { "Bu gün: \(count)" }
    func todayOfGoal(_ count: Int, goal: Int) -> String { "Bu gün: \(count) / \(goal)" }
    func ofGoal(_ count: Int, goal: Int) -> String { "\(count) / \(goal)" }
    let quote = "«Bilin ki, qəlblər yalnız Allahı zikr etməklə aram tapar!» — Rəd 13:28"
    // Two letters each, so the charts' take(2) stays unique (Bazar ertəsi … Bazar).
    let weekdaysShort = ["Be", "Ça", "Çə", "Ca", "Cü", "Şə", "Ba"]
    let everyDay = "Hər gün"
    let weekdays = "Be–Cü"
    func minutes(_ n: Int) -> String { "\(n) dəqiqə" }
    func days(_ n: Int) -> String { "\(n) gün" }
    func zikrCount(_ n: Int) -> String { "\(n) zikr" }

    let todayTitle = "Bu gün"
    func allTime(_ n: Int) -> String { "Ümumi: \(n)" }
    func thisMonth(_ active: Int, days: Int) -> String { "Bu ay: \(daysOf(active, days: days))" }
    func daysOf(_ active: Int, days: Int) -> String { "\(active)\u{00A0}/\u{00A0}\(days)\u{00A0}gün" }
    let welcomeBack = "Yenidən xoş gəldiniz. Bir zikrlə başlayın — bu kifayətdir."
    let goalReached = "Hədəfə çatdınız — Maşallah!"
    let paused = "Fasilə"
    func pausedUntil(_ time: String) -> String { "Fasilənin sonu: \(time)" }
    func quietUntil(_ time: String) -> String { "Sakit saatların sonu: \(time)" }
    func nextAt(_ time: String) -> String { "Növbəti xatırlatma: \(time)" }
    let tip = "Məsləhət: saymaq üçün xatırlatmanın özünə toxunun."
    let remindNow = "İndi xatırlat"
    let pause = "Fasilə ver"
    let resume = "Davam et"
    let pauseTitle = "Xatırlatmalara fasilə ver"
    let pause30 = "30 dəqiqəlik"
    let pause60 = "1 saatlıq"
    let pauseForever = "Mən davam etdirənə qədər"
    let tasbihCounter = "Təsbeh sayğacı"
    let tasbihCounterHint = "Namazdan sonra 33 · 33 · 34 və ya sərbəst say"
    let morningAdhkar = "Səhər zikrləri"
    let eveningAdhkar = "Axşam zikrləri"
    let adhkarHint = "Ayətəl-Kürsi, üç «Qul» surəsi və digərləri"
    let prayerTimes = "Namaz vaxtları"
    let prayerNames = ["Sübh", "Günəş", "Zöhr", "Əsr", "Məğrib", "İşa"]
    let setUpPrayer = "Namaz vaxtlarını qur"
    let setUpPrayerHint = "Namaz vaxtı xatırlatmalara fasilə və namazdan sonra təsbih xatırlatması"
    let history = "Tarixçə"
    let last7 = "7 gün"
    let last30 = "30 gün"
    func averagePerDay(_ n: Int) -> String { "Orta hesabla: gündə \(n)" }
    let notificationsOffTitle = "Bildirişlər deaktivdir"
    let notificationsOffBody = "Xatırlatmalar bildiriş kimi gəlir. Onları görmək üçün bildirişləri aktiv edin."
    let turnOn = "Aktiv et"
    let fullScreenTitle = "Xatırlatma ekranda qalsın"
    let fullScreenBody = "Tam ekran bildirişlərinə icazə verin ki, xatırlatma bildiriş panelində gizlənmək əvəzinə, siz toxunana qədər ekranın yuxarısında gözləsin."
    let batteryTitle = "Xatırlatmalar vaxtında gəlsin"
    let batteryBody = "Samsung batareyaya qənaət üçün tətbiqləri yuxu rejiminə keçirə bilər, bu da xatırlatmaları gecikdirir və ya dayandırır. Sakina tətbiqinin arxa fonda işləməsinə icazə verin."

    let sectionReminders = "Xatırlatmalar"
    let interval = "Nə qədər tez-tez"
    func intervalValue(_ minutes: Int) -> String {
        switch minutes {
        case 1: return "Hər dəqiqə"
        case 60: return "Hər saat"
        case 120: return "Hər 2 saatdan bir"
        default: return "Hər \(minutes) dəqiqədən bir"
        }
    }
    let randomInterval = "Təsadüfi, hər 5–15 dəqiqədən bir"
    let lockedInterval = "Telefon kilidli olanda"
    let lockedSame = "Həmişəki kimi"
    let alert = "Bildiriş"
    let alertSound = "Səs və vibrasiya"
    let alertVibrate = "Yalnız vibrasiya"
    let alertSilent = "Səssiz"
    let stayOnScreen = "Cavab verilənə qədər ekranda qalsın"
    let stayOnScreenHint = "Telefondan istifadə edərkən xatırlatma paneldə gizlənmək əvəzinə yuxarıda gözləyir"
    let mindfulDone = "Diqqətli «Hazır»"
    let mindfulDoneHint = "Xatırlatmaya toxunanda kart açılır və «Hazır» 2 saniyədən sonra aktiv olur — zikri həqiqətən demək üçün vaxt"
    let fridaySalawat = "Cümə günləri daha çox salavat"
    let fridaySalawatHint = "Cümə günü xatırlatmaların təxminən yarısında salavat olur"
    let sectionQuiet = "Sakit saatlar"
    let quietHint = "Bu saatlarda telefon xatırlatmır. İşdə sizə Mac xatırladır."
    let quietWork = "İş"
    let quietSleep = "Yuxu"
    let changeHours = "Saatları dəyiş"
    let start = "Başlanğıc"
    let end = "Son"
    let daysTitle = "Günlər"
    let sectionGoal = "Gündəlik hədəf"
    let dailyGoal = "Gündəlik hədəf"
    let sectionZikr = "Zikr"
    let zikrList = "Zikr siyahısı"
    func zikrInReminders(_ enabled: Int, total: Int) -> String { "Xatırlatmalarda: \(enabled) / \(total)" }
    let language = "Dil"
    let sectionPrayer = "Namaz vaxtları"
    let location = "Məkan"
    let locationNotSet = "Təyin edilməyib"
    let useMyLocation = "Məkanımı təyin et"
    let enterCoordinates = "Koordinatları daxil et"
    let latitude = "En dairəsi (məs. 40.41)"
    let longitude = "Uzunluq dairəsi (məs. 49.87)"
    let locationFailed = "Məkanı müəyyən etmək alınmadı. Məkan xidmətini aktiv edin və ya koordinatları daxil edin."
    let method = "Hesablama üsulu"
    let asr = "Əsr vaxtı"
    let asrStandard = "Standart (şafii, maliki, hənbəli)"
    let asrHanafi = "Hənəfi"
    let pauseForNamaz = "Namaz vaxtı xatırlatmalara fasilə"
    let tasbihAfterNamaz = "Namazdan sonra təsbih xatırlatması"
    let tasbihAfterNamazHint = "Namaz fasiləsi bitəndə təsbih etməyi xatırladır"

    let adhan = "Azan"
    let adhanAllPrayers = "Beş vaxtın hamısı"
    let adhanPrayersTitle = "Bu namazlarda azan"
    let adhanSound = "Azan səsi"
    let adhanBuiltIn = "Daxili azan"
    let adhanFromPhone = "Telefondan seç…"
    let adhanFajrSound = "Sübh üçün səs"
    let adhanSameAsOthers = "Digərləri kimi"
    let adhanFajrHint = "Daxili azan adi azandır, «əs-salatu xeyrun minən-nəvm» sözləri olmadan. Sübh üçün telefonunuzda saxlanmış sübh azanını seçə bilərsiniz."
    let adhanThroughSilent = "Səssiz rejimdə də"
    let adhanThroughSilentHint = "Zəngli saat kimi səslənir — səssiz rejimdə və «Narahat etməyin» rejimində də"
    let adhanListen = "Azanı dinlə"
    let adhanNeedsLocation = "Azanın namaz vaxtlarını bilməsi üçün yuxarıda məkanınızı təyin edin."
    func adhanTitle(_ prayer: String) -> String { "Azan · \(prayer)" }
    func adhanText(_ prayer: String) -> String { "\(prayer) namazının vaxtı çatdı" }
    let stop = "Dayandır"
    let channelAdhan = "Azan"
    let channelAdhanHint = "Namaz vaxtlarında azan"

    let qibla = "Qiblə"
    let qiblaNeedsLocation = "Ayarlar → Namaz vaxtları bölməsində məkanınızı təyin edin, burada qiblənin istiqaməti görünəcək."
    let qiblaSetLocation = "Məkanı təyin et"
    let qiblaFromNorth = "şimaldan"
    let qiblaToMakkah = "Məkkəyə"
    let qiblaFacing = "Üzünüz qibləyə tərəfdir"
    func qiblaTurn(_ right: Bool, degrees: Int) -> String { right ? "Sağa \(degrees)° dönün" : "Sola \(degrees)° dönün" }
    let qiblaHoldFlat = "Telefonu üfüqi tutun, metal və maqnitlərdən uzaq"
    let qiblaCalibrate = "Kompası kalibrləmək lazımdır: telefonu havada səkkiz rəqəmi kimi hərəkət etdirin"
    let qiblaNoCompassTitle = "Bu telefonda kompas yoxdur"
    func qiblaNoCompass(_ degrees: Int) -> String { "Qiblə: şimaldan saat əqrəbi istiqamətində \(degrees)°. Siferblatda şimal yuxarıdadır." }
    // Şimal and Şərq start with the same letter, so two letters for them.
    let compassPoints = ["Şm", "Şr", "C", "Q"]
    func km(_ n: Int) -> String { "\(groupedNumber(n, locale: locale)) km" }
    func qiblaSummary(_ degrees: Int, km: Int) -> String { "Şimaldan \(degrees)° · Məkkəyə \(self.km(km))" }
    let sectionAdhkar = "Səhər-axşam zikrləri"
    let adhkarReminders = "Səhər və axşam zikrlərini xatırlat"
    let morning = "Səhər"
    let evening = "Axşam"

    let zikrListHint = "Xatırlatmalarda olmasını istədiyiniz zikrləri işarələyin və ya öz zikrinizi əlavə edin."
    let addZikr = "+  Zikr əlavə et"
    let myZikr = "Mənim zikrlərim"
    let builtIn = "Standart"
    let noZikrYet = "Hələ öz zikrinizi əlavə etməmisiniz. Əlavə etmək üçün «Zikr əlavə et» düyməsinə toxunun."
    let editZikr = "Zikri redaktə et"
    let arabic = "Ərəbcə"
    let transliteration = "Transliterasiya"
    func meaningIn(_ language: TranslationLanguage) -> String {
        switch language {
        case .english: return "İngiliscə mənası"
        case .russian: return "Rusca mənası"
        case .azerbaijani: return "Azərbaycanca mənası"
        case .turkish: return "Türkcə mənası"
        }
    }
    let formHint = "Ərəbcə mətni, transliterasiyanı və ya hər ikisini doldurun. Mənalar məcburi deyil: sizin dildə məna yoxdursa, xatırlatma başqa dildəkini göstərir."
    let formError = "Ərəbcə mətni və ya transliterasiyanı doldurun"
    let deleteTitle = "Bu zikr silinsin?"
    func deleteMessage(_ name: String) -> String { "«\(name)» siyahıdan silinəcək." }
    let export = "İxrac"
    let `import` = "İdxal"
    let nothingToExport = "Hələ ixrac etmək üçün öz zikrinizi əlavə etməmisiniz."
    func imported(_ n: Int) -> String { n == 0 ? "Bu faylda yeni zikr yoxdur." : "Əlavə olundu: \(zikrCount(n))." }
    let importFailed = "Bu faylı oxumaq alınmadı."
    let exported = "Zikr siyahınız saxlanıldı."

    let tasbih = "Təsbeh"
    let afterNamaz = "Namazdan sonra"
    let freeCount = "Sərbəst say"
    let order = "Sıra"
    let subhanFirst = "Əvvəlcə Sübhanallah (33 · 33 · 34)"
    let akbarFirst = "Əvvəlcə Allahu Əkbər (34 · 33 · 33)"
    let target = "Hədəf"
    let noTarget = "Hədəfsiz"
    let tapAnywhere = "İstənilən yerə toxunun və ya səs düyməsini basın"
    let reset = "Sıfırla"
    let tasbihComplete = "Tamamlandı — Allah qəbul etsin"

    let tapCard = "Hər dəfə deyəndə karta toxunun"
    let oneByOne = "Bir-bir"
    let asList = "Siyahı ilə"
    let previous = "‹ Əvvəlki"
    let next = "Növbəti ›"
    let tapOrVolume = "İstənilən yerə toxunun və ya səs düyməsini basın"
    func times(_ n: Int) -> String { "×\(n)" }
    let adhkarComplete = "Hamısı oxundu — Allah qəbul etsin"

    let channelReminders = "Zikr xatırlatmaları"
    let channelVibrate = "Zikr xatırlatmaları (vibrasiya)"
    let channelSilent = "Zikr xatırlatmaları (səssiz)"
    let channelOther = "Zikrlər və təsbih"
    let tasbihNotifTitle = "Namazdan sonra təsbih"
    let tasbihNotifText = "33 Sübhanallah · 33 Əlhəmdulillah · 34 Allahu Əkbər"
    let openCounter = "Sayğacı aç"
    let adhkarNotifText = "Oxumaq üçün toxunun"

    let widgetDescription = "Cari zikr, bu günün sayı və «Hazır» düyməsi"
    let sectionAppearance = "Görünüş"
    func themeHint(_ theme: AppTheme) -> String {
        switch theme {
        case .sage: return "Sakit, tutqun yaşıl və isti ağ."
        case .sea: return "Firuzəyi: göy-yaşıl, insanları ən çox sakitləşdirən çalarlar."
        case .sand: return "Zeytuni ilə isti qum rəngi: yumşaq və rahat."
        case .sky: return "Yumşaq mavi və mirvari ağı: yüngül və havadar."
        case .night: return "Parlayan qızılı ilə tünd göy, həmişə tünd. Standart tema."
        case .emerald: return "Qızılı ilə tünd zümrüd yaşılı, həmişə tünd."
        case .dusk: return "Yumşaq lavanda ilə bənövşəyi alaqaranlıq, həmişə tünd."
        case .moon: return "Gümüşü ilə göy-qara gecə, həmişə tünd."
        }
    }
    let nextAtLabel = "Növbəti"
    let pausedUntilLabel = "Fasilənin sonu"
    let quietUntilLabel = "Sakitliyin sonu"
    let nextPrayer = "Növbəti namaz"
    func inTime(_ time: String) -> String { "\(time) sonra" }
    let sectionWidgets = "Vidcetlər və qısayollar"
    let widgets = [
        ("Cari zikr", "4 × 2 · zikr, bu günün sayı və «Hazır»"),
        ("Təsbeh", "2 × 2 · 33 · 33 · 34 saymaq üçün toxunun"),
        ("Növbəti namaz", "4 × 1 · geri sayım; hündür etsəniz, bütün vaxtlar"),
        ("Namaz vaxtları", "4 × 1 · ikonlarla bütün vaxtlar, cari və növbəti seçilib"),
        ("«Hazır» düyməsi", "1 × 1 · bir toxunuş — bir zikr"),
        ("Zikrlər", "4 × 1 · səhər və ya axşam, neçəsini oxumusunuz"),
        ("Bu gün", "2 × 2 · hədəfə doğru irəliləyiş və bu ayın günləri"),
        ("Son 7 gün", "4 × 2 · hər gün üçün bir sütun"),
        ("Xatırlatmalar", "2 × 1 · növbəti xatırlatma və fasilə düyməsi"),
    ]
    let widgetsHint = "Əsas ekrana əlavə etmək üçün vidcetə toxunun. Təsbeh, zikrlər və «İndi xatırlat» üçün tətbiqin ikonasını basıb saxlayın."
    let widgetsManual = "Əsas ekranda boş yeri basıb saxlayın, «Vidcetlər» seçin və Sakina tətbiqini tapın."
    let tileLabel = "Zikr"
    let tileAdd = "Sürətli paneldə fasilə düyməsi"
    let tileAddHint = "Xatırlatmalara sürətli paneldən fasilə verin və ya davam etdirin"

    let fatigueNote = "Daha az xatırladıram — deyəsən, məşğulsunuz"
    let remindAsUsual = "Həmişəki kimi xatırlat"
    let wird = "Gündə 100 dəfə"
    let wirdComplete = "Bu gün hamısı 100 dəfə deyildi"
    func wirdProgress(_ done: Int, total: Int) -> String { "Bu gün: \(done) / \(total) tamamlandı" }
    let sleepAdhkar = "Yatmazdan əvvəl"
    let sleepAdhkarHint = "Ayətəl-Kürsi, Bəqərənin sonu, üç «Qul» surəsi və təsbih"
    let islamicCalendar = "İslam təqvimi"
    func inDays(_ n: Int) -> String {
        switch n {
        case 0: return "bu gün"
        case 1: return "sabah"
        default: return "\(n) gün sonra"
        }
    }
    let thisMonthTitle = "Bu ay"
    let gardenHint = "zikr olan hər gün üçün bir yarpaq, hədəfə çatanda qızılı"
    let bedtimeTitle = "Yatmazdan əvvəl"
    let bedtimeText = "Ayətəl-Kürsi, Bəqərə surəsinin son iki ayəsi, üç «Qul» surəsi və təsbih"
    let open = "Aç"
    func tomorrowIs(_ name: String) -> String { "Sabah: \(name)" }
    let momentLeavingTitle = "Evdən çıxarkən"
    let momentComingTitle = "Evə girərkən"
    let momentRidingTitle = "Maşında"
    func pauseBefore(_ app: String) -> String { "\(app) açılmazdan əvvəl" }
    let zikrTime = "Zikr vaxtı"
    func pauseHint(_ n: Int) -> String { n == 1 ? "Bir dəfə deyin, sonra dairəyə toxunun." : "\(n) dəfə deyin, hər dəfə dairəyə toxunun." }
    let notNow = "İndi yox"
    func continueTo(_ app: String) -> String { "Davam et: \(app)" }
    func closedToday(_ n: Int) -> String { "Bu gün \(n) dəfə «İndi yox» seçdiniz 🌿" }
    let showVirtues = "Fəzilətləri göstər"
    let showVirtuesHint = "Zikr haqqında hədis və ya ayə, mənbəyi ilə"
    let lessWhenBusy = "Məşğul olanda daha az xatırlat"
    let lessWhenBusyHint = "Bir-birinin ardınca 3 xatırlatma cavabsız qalanda, həmin gün üçün aradakı vaxt iki (sonra üç) dəfə artır. Bir «Hazır» hər şeyi qaytarır."
    let adhkarTiming = "Nə vaxt xatırlatmalı"
    let adhkarAfterPrayer = "Sübh və Əsrdən sonra"
    let adhkarFixed = "Seçilmiş vaxtda"
    let adhkarNeedsLocation = "Məkanınız lazımdır (Namaz vaxtları). Təyin olunana qədər seçilmiş vaxtlar istifadə olunur."
    func afterFajr(_ minutes: Int) -> String { minutes == 0 ? "Sübh vaxtı" : "Sübhdən \(minutes) dəq sonra" }
    func afterAsr(_ minutes: Int) -> String { minutes == 0 ? "Əsr vaxtı" : "Əsrdən \(minutes) dəq sonra" }
    let wirdReminder = "«Gündə 100 dəfə» xatırlatması"
    func wirdReminderHint(_ time: String) -> String { "Saat \(time), əgər bitməyibsə" }
    let reminderTime = "Xatırlatma vaxtı"
    let sectionMoments = "Sünnə anları"
    let momentsHint = "Sünnə olan anda qısa dua. Bunlar sakit saatlarda da gəlir, çünki indicə etdiyiniz bir işin ardınca gəlir."
    let momentHome = "Evdən çıxış və evə qayıdış"
    func homeWifiIs(_ name: String) -> String { "Ev Wi-Fi şəbəkəsinə görə: \(name)" }
    let momentHomeHint = "Evi ev Wi-Fi şəbəkəsinə görə tanıyır"
    let homeWifiChange = "Ev Wi-Fi şəbəkəsi"
    let momentCar = "Maşına minəndə"
    func carIs(_ name: String) -> String { "Telefon \(name) cihazına qoşulanda" }
    let momentCarHint = "Maşını Bluetooth vasitəsilə tanıyır"
    let momentBedtime = "Yatmazdan əvvəl"
    func momentBedtimeHint(_ time: String) -> String { "Saat \(time) və ya daha gec telefonu şarja qoyanda" }
    let bedtimeFrom = "Bu saatdan"
    let sectionCalendar = "İslam təqvimi"
    let hijriAdjust = "Hicri tarix"
    func daysOffset(_ n: Int) -> String {
        if n == 0 { return "Düzəliş yoxdur" }
        return "\(n > 0 ? "+" : "−")\(abs(n)) gün"
    }
    let hijriAdjustHint = "Hesablanır (Ümmül-Qura). İcmanız ayı Aya baxaraq bir gün tez və ya gec başlayıbsa, düzəldin."
    let fastingReminders = "Oruc xatırlatmaları"
    func fastingRemindersHint(_ time: String) -> String { "Ərəfə, Aşura, ağ günlər və Şəvvalın altı günündən bir gün əvvəl axşam, saat \(time)" }
    let mondayThursday = "Bazar ertəsi və cümə axşamı"
    let mondayThursdayHint = "Bir gün əvvəl axşam da xatırlat"
    let specialZikr = "Xüsusi günlərdə xüsusi zikr"
    let specialZikrHint = "Zilhiccədə təkbir, Ərəfə günü duası, Qədr gecəsi duası"
    let sectionAppPause = "Tətbiqlərdən əvvəl fasilə"
    let appPause = "Diqqəti yayındıran tətbiqlərdən əvvəl fasilə"
    let appPauseHint = "Tətbiq açılmazdan əvvəl zikr vaxtı"
    let appPauseApps = "Tətbiqlər"
    let appPauseTimes = "Zikri neçə dəfə demək"
    func timesCount(_ n: Int) -> String { n == 1 ? "Bir dəfə" : "\(n) dəfə" }
    let appPauseNone = "Seçilməyib"
    let appPauseSetupTitle = "İki icazə lazımdır"
    let appPauseSetupShort = "İstifadə məlumatlarına giriş və digər tətbiqlərin üzərində göstərmə. Qurmaq üçün toxunun."
    let appPauseUsageBody = "Addım 1/2: istifadə məlumatlarına giriş.\n\nBu, tətbiqə hansı tətbiqi açdığınızı görməyə imkan verir — başqa heç nəyi: nə ekrandakıları, nə də mesajlarınızı.\n\nNövbəti ekranda Sakina tətbiqini tapın, aktiv edin və geri qayıdın."
    let appPauseOverlayBody = "Addım 2/2: digər tətbiqlərin üzərində göstərmə.\n\nBu, fasilənin açdığınız tətbiqin üzərində görünməsinə imkan verir.\n\nNövbəti ekranda bunu Sakina üçün aktiv edin və geri qayıdın.\n\nƏgər Android «Məhdud ayar» yazırsa: «Tətbiq haqqında», sonra ⋮ (yuxarı sağda) → «Məhdud ayarlara icazə ver» seçin və yenidən cəhd edin."
    func appPauseWatching(_ apps: String) -> String { "Aktivdir: \(apps)" }
    let openSettings = "Ayarları aç"
    let appInfo = "Tətbiq haqqında"
    let usageAccessName = "İstifadə məlumatlarına giriş"
    let overlayName = "Digər tətbiqlərin üzərində göstərmə"
    let appPauseBlockedTitle = "Hələ də deaktivdir"
    func appPauseBlocked(_ what: String) -> String { "Sakina üçün «\(what)» hələ də deaktivdir.\n\nƏgər açar boz idisə və Android «Məhdud ayar» və ya «Tətbiqə giriş qadağan edildi» yazırdısa, Android onu blokladı, çünki tətbiq Play Marketdən deyil, fayldan quraşdırılıb. İcazə vermək üçün:\n\n1. «Tətbiq haqqında» düyməsinə toxunun.\n2. ⋮ (yuxarı sağda) → «Məhdud ayarlara icazə ver» seçin və PIN kod və ya barmaq izi ilə təsdiqləyin.\n3. Bura qayıdın və aktiv edin.\n\nƏgər ⋮ menyusu yoxdursa, əvvəlcə açarı bir dəfə aktiv etməyə çalışın, sonra yenidən baxın." }
    let tryAgain = "Yenidən cəhd et"
    let permissionMissing = "İcazə verilmədi, ona görə bu funksiya deaktiv qalır."
    let homePermissionBody = "Evinizi tanımaq üçün tətbiqə qoşulduğunuz Wi-Fi şəbəkəsinin adı lazımdır. Android Wi-Fi adlarını yalnız məkana girişi olan tətbiqlərə verir.\n\nTətbiq məkanınızdan heç vaxt istifadə etmir və onu heç yerə göndərmir — yalnız Wi-Fi adını müqayisə edir."
    let proceed = "Davam et"
    let homeBackgroundBody = "Tətbiq bağlı olanda da Wi-Fi şəbəkəsini görmək üçün növbəti ekranda «Həmişə icazə verin» seçin."
    let homeNoWifi = "Ev Wi-Fi şəbəkənizə qoşulun və yenidən cəhd edin. (Sürətli paneldə məkan aktiv olmalıdır.)"
    func homeConfirm(_ wifi: String) -> String { "«\(wifi)» ev Wi-Fi şəbəkəsi kimi istifadə edilsin?\n\nEvə qayıdış: telefon ona qoşulanda. Evdən çıxış: telefon mobil internetə keçəndən təxminən bir dəqiqə sonra." }
    let noBluetoothDevices = "Qoşalaşdırılmış Bluetooth cihazı yoxdur. Əvvəlcə telefonu maşınınızla qoşalaşdırın."
    let chooseCar = "Maşınınızın Bluetooth-u"

    let tabAdhkar = "Zikrlər"
    let tabProgress = "İrəliləyiş"
    func ofGoalToday(_ goal: Int) -> String { "BU GÜN · HƏDƏF \(goal)" }
    let statToday = "bu gün"
    let statThisMonth = "gün (bu ay)"
    let statGoalDays = "hədəf günü"
    let statAllTime = "ümumi"
    let todaysAdhkar = "Bu günün zikrləri"
    let badgeNow = "İndi"
    func durationShort(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes) dəq" }
        if minutes % 60 == 0 { return "\(minutes / 60) saat" }
        return "\(minutes / 60) saat \(minutes % 60) dəq"
    }
    let wirdShort = "×100"
    let sleepShort = "Yuxu"
    let swipeHint = "Növbəti üçün sürüşdürün · saymaq üçün karta toxunun"
    func round(_ n: Int) -> String { "Dövrə \(n) · hər dövrədə 33 dənə" }
    let counted = "sayıldı"
    let mashaAllah = "Maşallah"
    let legendGoal = "Hədəfə çatıldı"
    let legendSome = "Zikr olub"
    let legendMissed = "Buraxılıb"
    func goalLine(_ goal: Int) -> String { "hədəf \(goal)" }
    let countOne = "Bir say"
    let undoOne = "Birini geri al"
    func hijriYear(_ year: Int) -> String { "\(year) h." }
    let freeVerseMeaning = "Allahı çox zikr edin. (Əhzab 33:41)"

    let tourLabel = "Xoş gəlmisiniz"
    let tipLabel = "Bilirdinizmi?"
    let tourClose = "Bağla"
    let tourNext = "Növbəti"
    let tourStart = "Başla"
    let tipTry = "Sına"
    func tipCount(_ n: Int, total: Int) -> String { "\(n) / \(total)" }
    let tourReminderTitle = "Gözləyən xatırlatma"
    let tourReminderBody = "Seçdiyiniz intervalla ekranın yuxarısında zikr görünür: ərəbcə mətni, transliterasiyası və mənası. Onu deyin və saymaq üçün xatırlatmaya toxunun. Telefondan istifadə edərkən o, paneldə gizlənmək əvəzinə yuxarıda gözləyir."
    let tourDayTitle = "Gününüzə qayğı ilə"
    let tourDayBody = "İş və yuxu üçün sakit saatlar, namaz vaxtı fasilə. Telefon kilidli olanda və ya məşğul olanda xatırlatmalar azalır. Həm də heç bir «seriya» yoxdur: buraxılmış gün heç nəyi əlinizdən almır."
    let tourAppTitle = "Hər şey əlinizin altında"
    func tourAppBody(_ tabs: [String]) -> String { "Aşağıda: \(tabs.dropLast(1).joined(separator: ", ")) və \(tabs.last ?? ""). Öz zikrinizi Ayarlarda, ilk kartda əlavə edin. Gündə bir dəfə isə «Bu gün» ekranında tətbiqin daha nələr bacardığı barədə bir məsləhət görünür." }
    let tipAppPauseTitle = "Tətbiqlərdən əvvəl fasilə"
    let tipAppPauseBody = "Instagram, YouTube və ya seçdiyiniz istənilən tətbiqdən əvvəl — zikr vaxtı: zikri bir neçə dəfə deyin. Sonra davam edin və ya əsas ekrana qayıdın."
    let tipMomentsTitle = "Doğru anda sünnə"
    let tipMomentsBody = "Evdən çıxarkən və evə qayıdarkən, maşında və yatmazdan əvvəl dualar. Telefon anı ev Wi-Fi şəbəkənizə, maşının Bluetooth-una və yuxu vaxtınıza görə özü tutur."
    let tipAdhkarTitle = "Hekayələr kimi zikrlər"
    let tipAdhkarBody = "Səhər və axşam zikrləri bir-bir, kartlarla: deyərkən toxunun və ya səs düymələri ilə sayın. «×100» bölməsində zikrlərdə dediyiniz artıq sayılır."
    let tipPrayerTitle = "Namaz vaxtları və azan"
    let tipPrayerBody = "Məkanınızı təyin edin: namaz vaxtlarını görün, azanı eşidin, namaz vaxtı xatırlatmalara fasilə verin və namazdan sonra təsbih xatırlatması alın. Üstəlik qiblə kompası."
    let tipCalendarTitle = "İslam təqvimi"
    let tipCalendarBody = "Ağ günlər, Ərəfə, Tasua və Aşura, istəsəniz bazar ertəsi və cümə axşamı da: bir gün əvvəl axşam tətbiq oruc tutmağı xatırladır."
    let tipWidgetsTitle = "Vidcetlər və sürətli düymə"
    let tipWidgetsBody = "Zikr, təsbeh və namaz vaxtları birbaşa əsas ekranda, sürətli ayarlar panelində isə «Fasilə» düyməsi."
    let featuresSection = "İmkanlar"
    let featuresRow = "İmkanlarla tanışlıq"
    let motto = "Allahı zikr et, sükunət tap"
    func versionLine(_ version: String) -> String { "Versiya \(version)" }
    func featuresRowHint(_ count: Int) -> String { "Tətbiqin imkanları haqqında \(count) kart" }

    let share = "Paylaş"
    let shareTitle = "Şəkil kimi paylaş"
    let shareFailed = "Şəkli yaratmaq alınmadı"
    let sharePost = "Post"
    let shareStory = "Hekayə"
    let shareArabicOnly = "Yalnız ərəbcə"
    let shareSaved = "Qalereyaya saxlandı"
    let shareSaveFailed = "Şəkli saxlamaq alınmadı"

    let myDuas = "Dualarım"
    let addDua = "+ Dua əlavə et"
    let editDua = "Dua"
    let duasIntro = "Etmək istədiyiniz dualar və duaların qəbul olunduğu vaxtlar. Hər şey yalnız bu telefonda saxlanılır."
    let timesForDua = "Dua vaxtları"
    func duaTimeName(_ time: DuaTime) -> String {
        switch time {
        case .lastThird: return "Gecənin son üçdə biri"
        case .friday: return "Cümənin son saatı"
        case .adhan: return "Azanla iqamə arası"
        }
    }
    func duaTimeShort(_ time: DuaTime) -> String {
        switch time {
        case .lastThird: return "gecə"
        case .friday: return "cümə"
        case .adhan: return "azandan sonra"
        }
    }
    func duaTimeWhen(_ time: DuaTime) -> String {
        switch time {
        case .lastThird: return "Gecə Məğribdən Sübhə qədər sayılır; onun son üçdə biri Sübhlə bitir."
        case .friday: return "Cümə günü Məğribdən əvvəlki saat."
        case .adhan: return "Hər namazda azandan iqaməyə qədər (tətbiq 20 dəqiqə sayır)."
        }
    }
    func duaNotifText(_ time: DuaTime) -> String {
        switch time {
        case .lastThird: return "«Kim Mənə dua edir ki, ona cavab verim?»"
        case .friday: return "Cümə günü duaların qəbul olunduğu saat: onu Məğribdən əvvəl axtarın."
        case .adhan: return "Azanla iqamə arasında edilən dua rədd olunmur."
        }
    }
    func duaNotifYours(_ n: Int) -> String { "Siyahınızda \(n) dua var." }
    func duaUntil(_ time: String) -> String { "Son: \(time)" }
    func duaNow(_ name: String, until: String) -> String { "İndi: \(lowercasedFirst(name, locale: locale)), son: \(until)" }
    func duaNext(_ name: String, at: String) -> String { "Növbəti: \(lowercasedFirst(name, locale: locale)), \(at)" }
    func duaAdhanNext(_ prayer: String, at: String) -> String { "Növbəti: \(prayer), \(at)" }
    func duaCount(_ n: Int) -> String { n == 0 ? "Hələ dua yoxdur" : "\(n) dua" }
    let duaReminders = "Xatırlatmalar"
    let duaNeedsLocationTitle = "Məkanınızı təyin edin"
    let duaNeedsLocation = "Dua vaxtları namaz vaxtlarına görə hesablanır, onlar üçün isə məkanınız lazımdır."
    let duaNeedsLocationShort = "Dua vaxtlarını görmək üçün məkanınızı təyin edin"
    let duaEmpty = "Allahdan nə istədiyinizi yazın: özünüz, ailəniz, istənilən kəs üçün. Sonra bu duaları yuxarıdakı vaxtlarda edin."
    let duasAnswered = "Qəbul olundu — əlhəmdulillah"
    func answeredOn(_ date: String) -> String { "Qəbul olundu: \(date)" }
    let suggestedDuas = "Quran və sünnədən"
    let suggestedDuasHint = "Dualarınıza əlavə etmək üçün + düyməsinə toxunun."
    let duaAdded = "Dualarınıza əlavə olundu"
    let duaText = "Duanız, öz sözlərinizlə"
    let duaTextHint = "məs. Anama sağlamlıq"
    let duaArabic = "Ərəbcə (məcburi deyil)"
    let duaAnsweredSwitch = "Qəbul olundu"
    let duaAnsweredHint = "Bu günün tarixi ilə qəbul olunmuş dualara keçir"
    let duaFormError = "Duanı və ya onun ərəbcəsini yazın"
    let duaDeleteMessage = "Bu dua silinsin?"
    let duaFridayHint = "Cümə günləri, Məğribdən bir saat əvvəl. Sakit saatlarda səssiz."
    let duaLastThirdHint = "Həmişə səssiz: nə səs, nə açılan pəncərə. Gecə oyananlar üçün."
    let duaAdhanHint = "Hər azandan bir neçə dəqiqə sonra, sakit saatlardan kənarda."
    let channelDua = "Dua vaxtları"
    let channelDuaQuiet = "Dua vaxtları (səssiz)"
    let tipDuaTitle = "Dualarınız, doğru vaxtda"
    let tipDuaBody = "Dualarınızın siyahısını saxlayın və duaların qəbul olunduğu vaxtlarda — cümənin son saatında və ya gecənin son üçdə birində — yumşaq xatırlatma alın."
}
