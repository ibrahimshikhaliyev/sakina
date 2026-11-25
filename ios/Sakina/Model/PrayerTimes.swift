import Foundation

/// Calculation methods. Angles are the sun's depression below the horizon for Fajr / Isha
/// (and Maghrib where a method uses an angle instead of sunset).
/// The raw value is the method's name as the Android app saves it ("MWL", "RUSSIA", …); the app's default is `.mwl`.
enum PrayerMethod: String, CaseIterable, Codable, Identifiable {
    case mwl = "MWL"
    case russia = "RUSSIA"
    case turkey = "TURKEY"
    case isna = "ISNA"
    case egypt = "EGYPT"
    case makkah = "MAKKAH"
    case karachi = "KARACHI"
    case tehran = "TEHRAN"
    case jafari = "JAFARI"

    var id: String { rawValue }

    private var parameters: (fajrAngle: Double, ishaAngle: Double?, ishaMinutesAfterMaghrib: Int?, maghribAngle: Double?,
                             english: String, russian: String, azerbaijani: String, turkish: String) {
        switch self {
        case .mwl: return (18.0, 17.0, nil, nil, "Muslim World League", "Всемирная исламская лига", "Dünya Müsəlman Liqası", "Dünya Müslüman Birliği")
        case .russia: return (16.0, 15.0, nil, nil, "Russia (Spiritual Administration of Muslims)", "Россия (Духовное управление мусульман)",
                              "Rusiya (Müsəlmanların Dini İdarəsi)", "Rusya (Müslümanlar Dini İdaresi)")
        case .turkey: return (18.0, 17.0, nil, nil, "Turkey (Diyanet)", "Турция (Диянет)", "Türkiyə (Diyanət)", "Türkiye (Diyanet)")
        case .isna: return (15.0, 15.0, nil, nil, "North America (ISNA)", "Северная Америка (ISNA)", "Şimali Amerika (ISNA)", "Kuzey Amerika (ISNA)")
        case .egypt: return (19.5, 17.5, nil, nil, "Egypt", "Египет", "Misir", "Mısır")
        case .makkah: return (18.5, nil, 90, nil, "Umm al-Qura, Makkah", "Умм аль-Кура, Мекка", "Ümmül-Qura, Məkkə", "Ümmü'l-Kurâ, Mekke")
        case .karachi: return (18.0, 18.0, nil, nil, "Karachi", "Карачи", "Karaçi", "Karaçi")
        case .tehran: return (17.7, 14.0, nil, 4.5, "Tehran", "Тегеран", "Tehran", "Tahran")
        case .jafari: return (16.0, 14.0, nil, 4.0, "Shia Ithna-Ashari (Jafari)", "Шиитский (Джафари)", "Şiə İsna-əşəri (Cəfəri)", "Şii İsnaaşeri (Caferi)")
        }
    }

    var fajrAngle: Double { parameters.fajrAngle }
    var ishaAngle: Double? { parameters.ishaAngle }
    var ishaMinutesAfterMaghrib: Int? { parameters.ishaMinutesAfterMaghrib }
    var maghribAngle: Double? { parameters.maghribAngle }
    var english: String { parameters.english }
    var russian: String { parameters.russian }
    var azerbaijani: String { parameters.azerbaijani }
    var turkish: String { parameters.turkish }

    func displayName(_ language: TranslationLanguage) -> String {
        language.pick(english, russian, azerbaijani, turkish)
    }
}

/// Prayer times from latitude/longitude, using the well-known PrayTimes.org formulas
/// (sun declination and equation of time), with the "angle-based" rule for high latitudes.
/// Everything is calculated on the phone; no internet is needed.
enum PrayerTimes {
    static let fajr = 0
    static let sunrise = 1
    static let dhuhr = 2
    static let asr = 3
    static let maghrib = 4
    static let isha = 5

    /// The five prayers (not sunrise).
    static let prayers = [fajr, dhuhr, asr, maghrib, isha]

    // Degrees ↔ radians with the same constants as Java's Math.toRadians / Math.toDegrees.
    private static let radiansPerDegree = Double.pi / 180
    private static let degreesPerRadian = 180 / Double.pi

    private static func dsin(_ d: Double) -> Double { sin(d * radiansPerDegree) }
    private static func dcos(_ d: Double) -> Double { cos(d * radiansPerDegree) }
    private static func dtan(_ d: Double) -> Double { tan(d * radiansPerDegree) }
    private static func darcsin(_ x: Double) -> Double { asin(x) * degreesPerRadian }
    private static func darccos(_ x: Double) -> Double { acos(x) * degreesPerRadian }
    private static func darctan2(_ y: Double, _ x: Double) -> Double { atan2(y, x) * degreesPerRadian }
    private static func darccot(_ x: Double) -> Double { atan(1 / x) * degreesPerRadian }
    private static func fix(_ a: Double, _ b: Double) -> Double {
        let r = a - b * (a / b).rounded(.down)
        return r < 0 ? r + b : r
    }
    private static func fixAngle(_ a: Double) -> Double { fix(a, 360.0) }
    private static func fixHour(_ a: Double) -> Double { fix(a, 24.0) }

    /// To the nearest whole number with halves rounded up, like Kotlin's `roundToLong` (Java's `Math.round`).
    private static func roundHalfUp(_ x: Double) -> Double {
        let down = x.rounded(.down)
        return x - down >= 0.5 ? down + 1 : down
    }

    private static func julian(_ year: Int, _ month: Int, _ day: Int) -> Double {
        var y = year
        var m = month
        if m <= 2 { y -= 1; m += 12 }
        let a = (Double(y) / 100.0).rounded(.down)
        let b = 2 - a + (a / 4).rounded(.down)
        return (365.25 * Double(y + 4716)).rounded(.down) + (30.6001 * Double(m + 1)).rounded(.down) + Double(day) + b - 1524.5
    }

    /// Sun declination and equation of time for a Julian date.
    private static func sun(_ jd: Double) -> (declination: Double, equation: Double) {
        let d = jd - 2451545.0
        let g = fixAngle(357.529 + 0.98560028 * d)
        let q = fixAngle(280.459 + 0.98564736 * d)
        let l = fixAngle(q + 1.915 * dsin(g) + 0.020 * dsin(2 * g))
        let e = 23.439 - 0.00000036 * d
        let ra = darctan2(dcos(e) * dsin(l), dcos(l)) / 15
        let equation = q / 15 - fixHour(ra)
        let declination = darcsin(dsin(e) * dsin(l))
        return (declination, equation)
    }

    /// Times for the local day (in `calendar`'s time zone) that contains `day`, indexed by
    /// `fajr`, `sunrise`, `dhuhr`, `asr`, `maghrib`, `isha`.
    ///
    /// Nil when one of them can't be worked out because the sun doesn't rise, set or climb high enough for Asr that day
    /// (polar day or night). The Android app stops with an error there.
    static func forDay(latitude lat: Double, longitude lng: Double, day: Date, method: PrayerMethod, hanafi: Bool,
                       calendar: Calendar = .current) -> [Date]? {
        // The Julian date always comes from the Gregorian date, whatever calendar the phone shows.
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone
        let date = gregorian.dateComponents([.year, .month, .day], from: day)
        guard let year = date.year, let month = date.month, let dayOfMonth = date.day else { return nil }
        let midnight = Days.at(day, daysAhead: 0, minute: 0, calendar: calendar)
        let jDate = julian(year, month, dayOfMonth) - lng / (15 * 24.0)
        let timezone = Double(calendar.timeZone.secondsFromGMT(for: midnight.addingTimeInterval(12 * 3600))) / 3600.0

        func midDay(_ t: Double) -> Double { fixHour(12 - sun(jDate + t).equation) }
        func sunAngleTime(_ angle: Double, _ t: Double, beforeNoon: Bool) -> Double {
            let decl = sun(jDate + t).declination
            let x = (-dsin(angle) - dsin(decl) * dsin(lat)) / (dcos(decl) * dcos(lat))
            if x < -1 || x > 1 { return .nan } // the sun never reaches this angle today
            let diff = darccos(x) / 15
            return midDay(t) + (beforeNoon ? -diff : diff)
        }
        func asrTime(_ factor: Double, _ t: Double) -> Double {
            let decl = sun(jDate + t).declination
            return sunAngleTime(-darccot(factor + dtan(abs(lat - decl))), t, beforeNoon: false)
        }

        let riseSet = 0.833
        // First guesses in hours, converted to a fraction of the day.
        var fajr = sunAngleTime(method.fajrAngle, 5 / 24.0, beforeNoon: true)
        var sunrise = sunAngleTime(riseSet, 6 / 24.0, beforeNoon: true)
        var dhuhr = midDay(12 / 24.0)
        var asr = asrTime(hanafi ? 2.0 : 1.0, 13 / 24.0)
        var sunset = sunAngleTime(riseSet, 18 / 24.0, beforeNoon: false)
        var maghrib = method.maghribAngle.map { sunAngleTime($0, 18 / 24.0, beforeNoon: false) } ?? sunset
        var isha = method.ishaAngle.map { sunAngleTime($0, 18 / 24.0, beforeNoon: false) } ?? .nan

        // From solar time to local clock time.
        let adjust = timezone - lng / 15
        fajr += adjust; sunrise += adjust; dhuhr += adjust; asr += adjust
        sunset += adjust; maghrib += adjust; isha += adjust

        // High latitudes: if twilight never ends (or lasts too long), use a portion of the night.
        let night = fixHour(sunrise - sunset)
        func highLat(_ time: Double, base: Double, angle: Double, beforeBase: Bool) -> Double {
            let portion = angle / 60.0 * night
            let diff = beforeBase ? fixHour(base - time) : fixHour(time - base)
            return time.isNaN || diff > portion ? base + (beforeBase ? -portion : portion) : time
        }
        fajr = highLat(fajr, base: sunrise, angle: method.fajrAngle, beforeBase: true)
        if let angle = method.ishaAngle { isha = highLat(isha, base: sunset, angle: angle, beforeBase: false) }
        if let angle = method.maghribAngle { maghrib = highLat(maghrib, base: sunset, angle: angle, beforeBase: false) }
        if let minutes = method.ishaMinutesAfterMaghrib { isha = maghrib + Double(minutes) / 60.0 }

        var times: [Date] = []
        for hours in [fajr, sunrise, dhuhr, asr, maghrib, isha] {
            guard hours.isFinite else { return nil }
            times.append(midnight.addingTimeInterval(roundHalfUp(hours * 60) * 60))
        }
        return times
    }

    /// Today's times for the saved location, or nil if no location is set (`latitude` or `longitude` nil or NaN).
    static func today(latitude: Double?, longitude: Double?, method: PrayerMethod, hanafi: Bool,
                      now: Date = Date(), calendar: Calendar = .current) -> [Date]? {
        guard let latitude, let longitude, !latitude.isNaN, !longitude.isNaN else { return nil }
        return forDay(latitude: latitude, longitude: longitude, day: now, method: method, hanafi: hanafi, calendar: calendar)
    }
}
