package app.zikrreminder

/** A list of adhkar counted one by one, with its progress kept for the day. */
enum class AdhkarSet(val code: String) {
    MORNING("m"), EVENING("e"), WIRD("w"), SLEEP("s"), MOMENT("x");

    fun list(): List<Dhikr> = when (this) {
        MORNING -> Adhkar.list(evening = false)
        EVENING -> Adhkar.list(evening = true)
        WIRD -> Wird.list
        SLEEP -> SleepAdhkar.list
        MOMENT -> listOf(Moments.leavingHome, Moments.comingHome, Moments.riding)
    }
}

/** One dhikr in an adhkar list. */
data class Dhikr(
    val id: String,
    val arabic: String,
    val transliteration: String,
    val english: String,
    val russian: String,
    val azerbaijani: String,
    val turkish: String,
    val repeat: Int,
    val morning: Boolean = true,
    val evening: Boolean = true,
    /** Its virtue and source (wird, sleep adhkar and moments), shown under it. */
    val virtue: Virtue? = null,
) {
    fun meaning(language: TranslationLanguage) = language.pick(english, russian, azerbaijani, turkish)
}

/**
 * Morning and evening adhkar, from Hisn al-Muslim (Fortress of the Muslim).
 * Qur'an translations: Sahih International (English), Kuliev (Russian), Məmmədəliyev–Bünyadov (Azerbaijani, without its
 * explanatory brackets, in today's spelling) and the Diyanet İşleri meal (Turkish).
 */
object Adhkar {
    private val all = listOf(
        Dhikr(
            "ayat-al-kursi",
            "اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ",
            "Allahu la ilaha illa huwal-hayyul-qayyum. La ta'khudhuhu sinatun wa la nawm. Lahu ma fis-samawati wa ma fil-ard. Man dhal-ladhi yashfa'u 'indahu illa bi-idhnih. Ya'lamu ma bayna aydihim wa ma khalfahum, wa la yuhituna bi-shay'im-min 'ilmihi illa bima sha'. Wasi'a kursiyyuhus-samawati wal-ard, wa la ya'uduhu hifdhuhuma, wa huwal-'aliyyul-'azim.",
            "Allah – there is no deity except Him, the Ever-Living, the Sustainer of existence. Neither drowsiness overtakes Him nor sleep. To Him belongs whatever is in the heavens and whatever is on the earth. Who is it that can intercede with Him except by His permission? He knows what is before them and what will be after them, and they encompass not a thing of His knowledge except for what He wills. His Kursi extends over the heavens and the earth, and their preservation tires Him not. And He is the Most High, the Most Great. (Al-Baqarah 2:255)",
            "Аллах — нет божества, кроме Него, Живого, Поддерживающего жизнь. Им не овладевают ни дремота, ни сон. Ему принадлежит то, что на небесах, и то, что на земле. Кто станет заступаться перед Ним без Его дозволения? Он знает их будущее и прошлое. Они постигают из Его знания только то, что Он пожелает. Его Престол объемлет небеса и землю, и не тяготит Его оберегание их. Он — Возвышенный, Великий. (Аль-Бакара 2:255)",
            "Allah – Ondan başqa heç bir tanrı yoxdur. Əbədi, əzəli varlıq Odur. O nə mürgü, nə də yuxu bilər. Göylərdə və yerdə nə varsa, hamısı Onundur. Allahın izni olmadan Onun yanında kim şəfaət edə bilər? O, bütün yaranmışların keçmişini və gələcəyini bilir. Onlar Allahın elmindən Onun Özünün istədiyindən başqa heç bir şey qavraya bilməzlər. Onun kürsüsü göyləri və yeri əhatə etmişdir. Bunları mühafizə etmək Onun üçün heç də çətin deyildir. Ən uca, ən böyük varlıq da Odur! (Bəqərə 2:255)",
            "Allah, O'ndan başka tanrı olmayan, kendisini uyuklama ve uyku tutmayan, diri, her an yaratıklarını gözetip durandır. Göklerde olan ve yerde olan ancak O'nundur. O'nun izni olmadan katında şefaat edecek kimdir? Onların işlediklerini ve işleyeceklerini bilir, dilediğinden başka ilminden hiçbir şeyi kavrayamazlar. Hükümranlığı gökleri ve yeri kaplamıştır, onların gözetilmesi O'na ağır gelmez. O yücedir, büyüktür. (Bakara 2:255)",
            repeat = 1,
        ),
        Dhikr(
            "al-ikhlas",
            "قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُنْ لَهُ كُفُوًا أَحَدٌ",
            "Qul huwallahu ahad. Allahus-samad. Lam yalid wa lam yulad. Wa lam yakun lahu kufuwan ahad.",
            "Say: He is Allah, the One. Allah, the Eternal Refuge. He neither begets nor is born, nor is there to Him any equivalent. (Al-Ikhlas 112)",
            "Скажи: «Он — Аллах Единый, Аллах Самодостаточный. Он не родил и не был рождён, и нет никого, равного Ему». (Аль-Ихлас 112)",
            "De: «O Allah birdir. Allah heç kəsə, heç nəyə möhtac deyildir! O, nə doğmuş, nə də doğulmuşdur! Onun heç bir tayı-bərabəri də yoxdur!» (İxlas 112)",
            "De ki: O Allah bir tektir. Allah her şeyden müstağni ve her şey O'na muhtaçtır. O doğurmamış ve doğmamıştır. Hiçbir şey O'na denk değildir. (İhlas 112)",
            repeat = 3,
        ),
        Dhikr(
            "al-falaq",
            "قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ۝ مِنْ شَرِّ مَا خَلَقَ ۝ وَمِنْ شَرِّ غَاسِقٍ إِذَا وَقَبَ ۝ وَمِنْ شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ ۝ وَمِنْ شَرِّ حَاسِدٍ إِذَا حَسَدَ",
            "Qul a'udhu bi-rabbil-falaq. Min sharri ma khalaq. Wa min sharri ghasiqin idha waqab. Wa min sharrin-naffathati fil-'uqad. Wa min sharri hasidin idha hasad.",
            "Say: I seek refuge in the Lord of daybreak, from the evil of that which He created, and from the evil of darkness when it settles, and from the evil of the blowers in knots, and from the evil of an envier when he envies. (Al-Falaq 113)",
            "Скажи: «Прибегаю к защите Господа рассвета от зла того, что Он сотворил, от зла мрака, когда он наступает, от зла колдуний, дующих на узлы, от зла завистника, когда он завидует». (Аль-Фаляк 113)",
            "De: «Pənah aparıram sübhün Rəbbinə – yaratdıqlarının şərindən, zülmətə bürünməkdə olan gecənin şərindən, düyünlərə üfürən qadınların şərindən və bir də paxıllığı tutanda paxılın şərindən!» (Fələq 113)",
            "De ki: “Yaratıkların şerrinden, bastırdığı zaman karanlığın şerrinden, düğümlere nefes eden büyücülerin şerrinden, hased ettiği zaman hasedcilerin şerrinden, tan yerini ağartan Rabbe sığınırım.” (Felak 113)",
            repeat = 3,
        ),
        Dhikr(
            "an-nas",
            "قُلْ أَعُوذُ بِرَبِّ النَّاسِ ۝ مَلِكِ النَّاسِ ۝ إِلَٰهِ النَّاسِ ۝ مِنْ شَرِّ الْوَسْوَاسِ الْخَنَّاسِ ۝ الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ ۝ مِنَ الْجِنَّةِ وَالنَّاسِ",
            "Qul a'udhu bi-rabbin-nas. Malikin-nas. Ilahin-nas. Min sharril-waswasil-khannas. Alladhi yuwaswisu fi sudurin-nas. Minal-jinnati wan-nas.",
            "Say: I seek refuge in the Lord of mankind, the Sovereign of mankind, the God of mankind, from the evil of the retreating whisperer, who whispers into the breasts of mankind, from among the jinn and mankind. (An-Nas 114)",
            "Скажи: «Прибегаю к защите Господа людей, Царя людей, Бога людей, от зла искусителя, исчезающего при поминании Аллаха, который наущает сердца людей, и от джиннов, и от людей». (Ан-Нас 114)",
            "De: «Pənah aparıram insanların Rəbbinə, insanların ixtiyar sahibinə, insanların tanrısına – vəsvəsə verən, qaçıb gizlənən şeytanın şərindən; o şeytan ki, insanların ürəklərinə vəsvəsə salır, cinlərdən də olur, insanlardan da!» (Nas 114)",
            "De ki: “İnsanlardan ve cinlerden ve insanların gönüllerine vesvese veren o sinsi vesvesecinin şerrinden, insanların Tanrısı, insanların Hükümranı ve insanların Rabbi olan Allah'a sığınırım.” (Nas 114)",
            repeat = 3,
        ),
        Dhikr(
            "sayyid-al-istighfar",
            "اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَىٰ عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي، فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ",
            "Allahumma anta rabbi la ilaha illa ant, khalaqtani wa ana 'abduk, wa ana 'ala 'ahdika wa wa'dika mastata't, a'udhu bika min sharri ma sana't, abu'u laka bi-ni'matika 'alayya, wa abu'u bi-dhanbi, faghfir li, fa-innahu la yaghfirudh-dhunuba illa ant.",
            "O Allah, You are my Lord; there is no god but You. You created me and I am Your servant, and I keep Your covenant and promise as best I can. I seek refuge in You from the evil of what I have done. I acknowledge Your favour upon me and I acknowledge my sin, so forgive me, for none forgives sins except You. (Sayyid al-Istighfar)",
            "О Аллах, Ты — мой Господь, и нет божества, кроме Тебя. Ты создал меня, а я — Твой раб, и я буду хранить верность Тебе, пока у меня хватит сил. Прибегаю к Тебе от зла того, что я сделал, признаю милость, оказанную Тобой мне, и признаю свой грех. Прости же меня, ибо никто не прощает грехов, кроме Тебя! (Сайид аль-истигфар)",
            "Allahım! Sən mənim Rəbbimsən, Səndən başqa ilah yoxdur. Məni Sən yaratdın, mən də Sənin bəndənəm. Gücüm çatdıqca Sənə verdiyim əhdə və vədə sadiqəm. Etdiklərimin şərindən Sənə sığınıram. Mənə olan nemətini etiraf edir, günahımı da boynuma alıram. Məni bağışla, çünki günahları Səndən başqa bağışlayan yoxdur. (Seyyidül-istiğfar)",
            "Allah'ım! Sen benim Rabbimsin. Senden başka ilah yoktur. Beni Sen yarattın, ben de Senin kulunum. Gücüm yettiğince Sana verdiğim söz ve ahdin üzerindeyim. Yaptıklarımın şerrinden Sana sığınırım. Bana verdiğin nimeti ikrar ederim, günahımı da itiraf ederim. Beni bağışla; çünkü günahları Senden başka bağışlayan yoktur. (Seyyidü'l-istiğfar)",
            repeat = 1,
        ),
        Dhikr(
            "bismillah-la-yadurru",
            "بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ",
            "Bismillahil-ladhi la yadurru ma'a ismihi shay'un fil-ardi wa la fis-sama'i, wa huwas-sami'ul-'alim.",
            "In the name of Allah, with whose name nothing on earth or in heaven can cause harm, and He is the All-Hearing, the All-Knowing.",
            "С именем Аллаха, с именем Которого ничто не причинит вреда ни на земле, ни на небе, и Он — Слышащий, Знающий.",
            "Adı ilə yerdə və göydə heç bir şeyin zərər verə bilmədiyi Allahın adı ilə. O, eşidəndir, biləndir.",
            "Adıyla birlikte yerde ve gökte hiçbir şeyin zarar veremeyeceği Allah'ın adıyla. O, işitendir, bilendir.",
            repeat = 3,
        ),
        Dhikr(
            "raditu-billahi",
            "رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا",
            "Raditu billahi rabba, wa bil-islami dina, wa bi-Muhammadin sallallahu 'alayhi wa sallama nabiyya.",
            "I am pleased with Allah as my Lord, with Islam as my religion, and with Muhammad (peace and blessings be upon him) as my Prophet.",
            "Я доволен Аллахом как Господом, исламом как религией и Мухаммадом (мир ему и благословение Аллаха) как пророком.",
            "Rəbb olaraq Allahdan, din olaraq İslamdan, peyğəmbər olaraq Məhəmməddən (sallallahu əleyhi və səlləm) razıyam.",
            "Rab olarak Allah'tan, din olarak İslam'dan, peygamber olarak Muhammed'den (sallallahu aleyhi ve sellem) razıyım.",
            repeat = 3,
        ),
        Dhikr(
            "hasbiyallah",
            "حَسْبِيَ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ",
            "Hasbiyallahu la ilaha illa huwa, 'alayhi tawakkaltu, wa huwa rabbul-'arshil-'azim.",
            "Allah is sufficient for me; there is no god but Him. In Him I put my trust, and He is the Lord of the Mighty Throne.",
            "Достаточно мне Аллаха, нет божества, кроме Него, на Него я уповаю, и Он — Господь великого Трона.",
            "Allah mənə bəsdir; Ondan başqa ilah yoxdur. Mən yalnız Ona təvəkkül etdim. O, böyük Ərşin Rəbbidir.",
            "Allah bana yeter; O'ndan başka ilah yoktur. Ben yalnız O'na tevekkül ettim. O, büyük Arş'ın Rabbidir.",
            repeat = 7,
        ),
        Dhikr(
            "audhu-bikalimat",
            "أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ",
            "A'udhu bi-kalimatillahit-tammati min sharri ma khalaq.",
            "I seek refuge in the perfect words of Allah from the evil of what He has created.",
            "Прибегаю к совершенным словам Аллаха от зла того, что Он сотворил.",
            "Yaratdıqlarının şərindən Allahın kamil kəlmələrinə sığınıram.",
            "Yarattığı şeylerin şerrinden Allah'ın eksiksiz kelimelerine sığınırım.",
            repeat = 3,
            morning = false,
        ),
        Dhikr(
            "la-ilaha-wahdahu",
            "لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ",
            "La ilaha illallahu wahdahu la sharika lah, lahul-mulku wa lahul-hamd, wa huwa 'ala kulli shay'in qadir.",
            "There is no god but Allah alone, with no partner. His is the dominion and His is the praise, and He has power over all things.",
            "Нет божества, кроме одного лишь Аллаха, у Которого нет сотоварища. Ему принадлежит владычество, Ему хвала, и Он всё может.",
            "Allahdan başqa ilah yoxdur; O təkdir, şəriki yoxdur. Mülk Onundur, həmd Ona məxsusdur və O, hər şeyə qadirdir.",
            "Allah'tan başka ilah yoktur; O tektir, ortağı yoktur. Mülk O'nundur, hamd O'na mahsustur ve O her şeye kadirdir.",
            repeat = 10,
        ),
        Dhikr(
            "subhanallahi-wa-bihamdihi",
            "سُبْحَانَ اللَّهِ وَبِحَمْدِهِ",
            "SubhanAllahi wa bihamdihi.",
            "Glory be to Allah and praise be to Him.",
            "Пречист Аллах и хвала Ему.",
            "Allah hər cür nöqsandan pakdır, həmd Ona məxsusdur.",
            "Allah her türlü eksiklikten münezzehtir, hamd O'na mahsustur.",
            repeat = 100,
        ),
        Dhikr(
            "astaghfirullah-wa-atubu",
            "أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ",
            "Astaghfirullaha wa atubu ilayh.",
            "I seek Allah's forgiveness and turn to Him in repentance.",
            "Прошу прощения у Аллаха и приношу Ему покаяние.",
            "Allahdan bağışlanma diləyir, Ona tövbə edirəm.",
            "Allah'tan bağışlanma diler, O'na tövbe ederim.",
            repeat = 100,
            evening = false,
        ),
    )

    fun list(evening: Boolean): List<Dhikr> = all.filter { if (evening) it.evening else it.morning }

    fun byId(id: String): Dhikr? = all.firstOrNull { it.id == id }
}
