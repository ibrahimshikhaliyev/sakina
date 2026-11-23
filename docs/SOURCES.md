# Religious texts and their sources

Everything below is generated from `android/app/src/main/java/app/zikrreminder/Sunnah.kt` by `android/scripts/sources_doc.py`. It is exactly what the phone (and, for virtues and the calendar, the Mac) shows.

**How texts were chosen.** Only the Qur'an, Sahih al-Bukhari and Sahih Muslim, or hadith graded sahih or hasan by Shaykh al-Albani — as collected in *Hisn al-Muslim* (Sa'id al-Qahtani), which follows his gradings. Hadith numbers: al-Bukhari and Muslim as in Fath al-Bari and Muhammad Fu'ad 'Abd al-Baqi; the Sunan as on sunnah.com. Nothing is included for days without an established sunnah (15 Sha'ban, Rajab, the Mawlid, the night of Isra and Mi'raj). Attributes of Allah are translated literally (e.g. «удивляется» for يعجب), without interpretation.

**Please have someone you trust check every text, translation and number before relying on it.** To change something, edit `Sunnah.kt` (and the same text in `Sources/Sunnah.swift` for the Mac), then run the script.

Each entry: Russian as shown in the app, *English as shown in the app*, **source in Russian** · source in English.

## 1. Virtues on reminders

Rotated under each reminder (Settings → Reminders → Show virtues): the zikr's own virtue about two times in three, otherwise a general one.

### `builtin.subhanallah`

- «Разве не способен кто-нибудь из вас приобретать каждый день по тысяче благих дел? Пусть он сто раз скажет „Субхана-Ллах“, и ему запишется тысяча благих дел или с него будет снята тысяча грехов».  
  *“Is any of you unable to earn a thousand good deeds every day? He glorifies Allah a hundred times, and a thousand good deeds are written for him or a thousand sins are wiped away.”*  
  **Муслим, 2698** · Muslim 2698
- «„Аль-хамду ли-Ллях“ наполняет весы, а „Субхана-Ллах“ и „аль-хамду ли-Ллях“ наполняют то, что между небесами и землёй».  
  *“Alhamdulillah fills the Scale, and SubhanAllah and Alhamdulillah fill what is between the heavens and the earth.”*  
  **Муслим, 223** · Muslim 223
- «Самых любимых Аллахом слов четыре: „Субхана-Ллах“, „аль-хамду ли-Ллях“, „ля иляха илля-Ллах“ и „Аллаху акбар“. Неважно, с какого из них ты начнёшь».  
  *“The most beloved words to Allah are four: SubhanAllah, Alhamdulillah, La ilaha illallah and Allahu akbar. It does not matter which you begin with.”*  
  **Муслим, 2137** · Muslim 2137

### `builtin.alhamdulillah`

- «„Аль-хамду ли-Ллях“ наполняет весы, а „Субхана-Ллах“ и „аль-хамду ли-Ллях“ наполняют то, что между небесами и землёй».  
  *“Alhamdulillah fills the Scale, and SubhanAllah and Alhamdulillah fill what is between the heavens and the earth.”*  
  **Муслим, 223** · Muslim 223
- «Поистине, Аллах доволен Своим рабом, который, поев, восхваляет Его за это и, попив, восхваляет Его за это».  
  *“Allah is pleased with His servant who eats and praises Him for it, and drinks and praises Him for it.”*  
  **Муслим, 2734** · Muslim 2734
- «Если вы будете благодарны, Я непременно дам вам ещё больше».  
  *“If you are grateful, I will surely give you more.”*  
  **Ибрахим 14:7** · Ibrahim 14:7

### `builtin.allahu-akbar`

- «Самых любимых Аллахом слов четыре: „Субхана-Ллах“, „аль-хамду ли-Ллях“, „ля иляха илля-Ллах“ и „Аллаху акбар“. Неважно, с какого из них ты начнёшь».  
  *“The most beloved words to Allah are four: SubhanAllah, Alhamdulillah, La ilaha illallah and Allahu akbar. It does not matter which you begin with.”*  
  **Муслим, 2137** · Muslim 2137
- «Сказать „Субхана-Ллах, валь-хамду ли-Ллях, ва ля иляха илля-Ллах, ва-Ллаху акбар“ для меня любимее всего, над чем восходит солнце».  
  *“Saying SubhanAllah, Alhamdulillah, La ilaha illallah and Allahu akbar is more beloved to me than everything the sun rises over.”*  
  **Муслим, 2695** · Muslim 2695

### `builtin.la-ilaha-illallah`

- «Лучший зикр — „ля иляха илля-Ллах“».  
  *“The best remembrance is La ilaha illallah.”*  
  **ат-Тирмизи, 3383; хасан (аль-Албани)** · at-Tirmidhi 3383; hasan (al-Albani)
- «Знай же, что нет божества, кроме Аллаха, и проси прощения за свой грех».  
  *“Know that there is no god but Allah, and ask forgiveness for your sin.”*  
  **Мухаммад 47:19** · Muhammad 47:19
- «Самых любимых Аллахом слов четыре: „Субхана-Ллах“, „аль-хамду ли-Ллях“, „ля иляха илля-Ллах“ и „Аллаху акбар“. Неважно, с какого из них ты начнёшь».  
  *“The most beloved words to Allah are four: SubhanAllah, Alhamdulillah, La ilaha illallah and Allahu akbar. It does not matter which you begin with.”*  
  **Муслим, 2137** · Muslim 2137

### `builtin.astaghfirullah`

- «Клянусь Аллахом, поистине, я прошу у Аллаха прощения и приношу Ему покаяние более семидесяти раз в день».  
  *“By Allah, I ask Allah's forgiveness and turn to Him in repentance more than seventy times a day.”*  
  **аль-Бухари, 6307** · al-Bukhari 6307
- «Просите прощения у вашего Господа, ибо Он — Прощающий. Он пошлёт вам с неба обильные дожди, поможет вам имуществом и сыновьями».  
  *“Ask forgiveness of your Lord. Indeed, He is ever a Perpetual Forgiver. He will send rain from the sky upon you in abundance and give you increase in wealth and children.”*  
  **Нух 71:10–12** · Nuh 71:10–12

### `builtin.subhanallahi-wa-bihamdihi`

- «Тому, кто сто раз в день скажет „Субхана-Ллахи ва би-хамдихи“, простятся его грехи, даже если их было столько, сколько пены в море».  
  *“Whoever says ‘SubhanAllahi wa bihamdihi’ a hundred times a day, his sins are wiped away, even if they were like the foam of the sea.”*  
  **аль-Бухари, 6405; Муслим, 2691** · al-Bukhari 6405, Muslim 2691
- «Самые любимые Аллахом слова: „Субхана-Ллахи ва би-хамдихи“».  
  *“The most beloved words to Allah: SubhanAllahi wa bihamdihi.”*  
  **Муслим, 2731** · Muslim 2731

### `builtin.subhanallahil-azim`

- «Два слова, лёгкие для языка, тяжёлые на весах и любимые Милостивым: „Субхана-Ллахи ва би-хамдихи, Субхана-Ллахиль-‘Азым“».  
  *“Two words, light on the tongue, heavy on the Scale, beloved to the Most Merciful: SubhanAllahi wa bihamdihi, SubhanAllahil-'Azim.”*  
  **аль-Бухари, 6406; Муслим, 2694** · al-Bukhari 6406, Muslim 2694
- «Тому, кто скажет „Субхана-Ллахиль-‘Азыми ва би-хамдихи“, будет посажена пальма в Раю».  
  *“Whoever says ‘SubhanAllahil-'Azim wa bihamdihi’, a palm tree is planted for him in Paradise.”*  
  **ат-Тирмизи, 3464; достоверный (аль-Албани)** · at-Tirmidhi 3464; sahih (al-Albani)
- «Прославляй же имя твоего Господа Великого!»  
  *“So glorify the name of your Lord, the Most Great.”*  
  **Аль-Ваки'а 56:74** · Al-Waqi'ah 56:74

### `builtin.la-hawla`

- «Не указать ли тебе на одно из сокровищ Рая? Это „ля хауля ва ля куввата илля би-Ллях“».  
  *“Shall I not tell you of a treasure from the treasures of Paradise? La hawla wa la quwwata illa billah.”*  
  **аль-Бухари, 6384; Муслим, 2704** · al-Bukhari 6384, Muslim 2704

### `builtin.salawat`

- «Тому, кто благословит меня один раз, Аллах воздаст за это десятикратно».  
  *“Whoever sends one blessing upon me, Allah sends ten blessings upon him.”*  
  **Муслим, 408** · Muslim 408
- «Воистину, Аллах и Его ангелы благословляют Пророка. О те, которые уверовали! Благословляйте его и приветствуйте миром».  
  *“Allah and His angels send blessings upon the Prophet. O you who believe, send blessings upon him and greet him with peace.”*  
  **Аль-Ахзаб 33:56** · Al-Ahzab 33:56
- «Почаще благословляйте меня в пятницу, ибо ваши благословения представляются мне».  
  *“Send many blessings upon me on Friday, for your blessings are shown to me.”*  
  **Абу Дауд, 1047; достоверный (аль-Албани)** · Abu Dawud 1047; sahih (al-Albani)

### `builtin.hasbunallah`

- „Хасбуна-Ллаху ва ни‘маль-вакиль“ сказал Ибрахим, когда его бросили в огонь, и это же сказал Мухаммад ﷺ, когда ему сказали: «Люди собрались против вас».  
  *Ibrahim said “Hasbunallahu wa ni'mal wakil” when he was thrown into the fire, and Muhammad ﷺ said it when told: “The people have gathered against you.”*  
  **аль-Бухари, 4563** · al-Bukhari 4563
- «Тому, кто уповает на Аллаха, достаточно Его».  
  *“Whoever relies upon Allah, He is sufficient for him.”*  
  **Ат-Таляк 65:3** · At-Talaq 65:3

### Any zikr (also your own)

- «Поминайте Меня, и Я буду помнить о вас».  
  *“Remember Me; I will remember you.”*  
  **Аль-Бакара 2:152** · Al-Baqarah 2:152
- «Воистину, сердца успокаиваются при поминании Аллаха».  
  *“Verily, in the remembrance of Allah do hearts find rest.”*  
  **Ар-Ра'д 13:28** · Ar-Ra'd 13:28
- «Тот, кто поминает своего Господа, и тот, кто не поминает Его, подобны живому и мёртвому».  
  *“The one who remembers his Lord and the one who does not are like the living and the dead.”*  
  **аль-Бухари, 6407** · al-Bukhari 6407
- Аллах говорит: «Я — с Моим рабом, когда он поминает Меня. Если он помянет Меня про себя, Я помяну его про Себя, а если помянет Меня среди людей, Я помяну его среди тех, кто лучше их».  
  *Allah says: “I am with My servant when he remembers Me. If he remembers Me to himself, I remember him to Myself; if he remembers Me in a gathering, I remember him in a better gathering.”*  
  **аль-Бухари, 7405; Муслим, 2675** · al-Bukhari 7405, Muslim 2675
- «Пусть твой язык не перестаёт быть влажным от поминания Аллаха».  
  *“Let your tongue stay moist with the remembrance of Allah.”*  
  **ат-Тирмизи, 3375; достоверный (аль-Албани)** · at-Tirmidhi 3375; sahih (al-Albani)
- «Муфарридун опередили всех». Его спросили: «А кто такие муфарридун?» Он ответил: «Мужчины и женщины, которые часто поминают Аллаха».  
  *“The mufarridun have gone ahead.” They asked: who are they? He said: “The men and women who remember Allah much.”*  
  **Муслим, 2676** · Muslim 2676
- «О те, которые уверовали! Поминайте Аллаха многократно и прославляйте Его утром и перед закатом».  
  *“O you who believe, remember Allah with much remembrance, and glorify Him morning and evening.”*  
  **Аль-Ахзаб 33:41–42** · Al-Ahzab 33:41–42

## 2. Daily wird

Counts said in the morning and evening adhkar (same words) are added to the day's wird.

### SubhanAllah — ×100

> سُبْحَانَ اللَّهِ

- Пречист Аллах  
  *Glory be to Allah*
- «Разве не способен кто-нибудь из вас приобретать каждый день по тысяче благих дел? Пусть он сто раз скажет „Субхана-Ллах“, и ему запишется тысяча благих дел или с него будет снята тысяча грехов».  
  *“Is any of you unable to earn a thousand good deeds every day? He glorifies Allah a hundred times, and a thousand good deeds are written for him or a thousand sins are wiped away.”*  
  **Муслим, 2698** · Muslim 2698

### SubhanAllahi wa bihamdihi — ×100

> سُبْحَانَ اللَّهِ وَبِحَمْدِهِ

- Пречист Аллах и хвала Ему  
  *Glory be to Allah and praise be to Him*
- «Тому, кто скажет это сто раз в день, простятся его грехи, даже если их было столько, сколько пены в море».  
  *“Whoever says it a hundred times a day, his sins are wiped away, even if they were like the foam of the sea.”*  
  **аль-Бухари, 6405; Муслим, 2691** · al-Bukhari 6405, Muslim 2691

### La ilaha illallahu wahdahu la sharika lah, lahul-mulku wa… — ×100

*La ilaha illallahu wahdahu la sharika lah, lahul-mulku wa lahul-hamd, wa huwa 'ala kulli shay'in qadir*

> لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ

- Нет божества, кроме одного лишь Аллаха, у Которого нет сотоварища. Ему принадлежит владычество, Ему хвала, и Он всё может.  
  *There is no god but Allah alone, with no partner. His is the dominion and His is the praise, and He has power over all things.*
- «Кто скажет это сто раз в день, получит награду, равную освобождению десяти рабов; ему запишется сто благих дел, с него снимется сто грехов, и это будет защитой от шайтана в тот день до вечера».  
  *“Whoever says it a hundred times a day: it equals freeing ten slaves, a hundred good deeds are written for him, a hundred sins are wiped away, and it protects him from Shaytan that day until evening.”*  
  **аль-Бухари, 3293, 6403; Муслим, 2691** · al-Bukhari 3293, 6403; Muslim 2691

### Astaghfirullaha wa atubu ilayh — ×100

> أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ

- Прошу прощения у Аллаха и приношу Ему покаяние.  
  *I seek Allah's forgiveness and turn to Him in repentance.*
- «О люди, приносите покаяние Аллаху, ибо, поистине, я приношу Ему покаяние сто раз в день».  
  *“O people, turn to Allah in repentance, for I turn to Him a hundred times a day.”*  
  **Муслим, 2702** · Muslim 2702

## 3. Sunnah moments

### Bismillah, tawakkaltu 'alallah, wa la hawla wa la quwwata… — ×1

*Bismillah, tawakkaltu 'alallah, wa la hawla wa la quwwata illa billah*

> بِسْمِ اللَّهِ، تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ

- С именем Аллаха, уповаю на Аллаха, и нет силы и мощи ни у кого, кроме Аллаха.  
  *In the name of Allah, I put my trust in Allah, and there is no power nor strength except with Allah.*
- Тому, кто скажет это, выходя из дома, говорится: «Ты наставлен на прямой путь, избавлен от забот и защищён», и шайтан отходит от него.  
  *Whoever says this when leaving home, it is said to him: “You are guided, you are sufficed and you are protected,” and Shaytan turns away from him.*  
  **Абу Дауд, 5095; ат-Тирмизи, 3426; достоверный (аль-Албани)** · Abu Dawud 5095, at-Tirmidhi 3426; sahih (al-Albani)

### Bismillah. As-salamu 'alaykum — ×1

> بِسْمِ اللَّهِ / السَّلَامُ عَلَيْكُمْ

- С именем Аллаха. Мир вам — приветствуй домашних.  
  *In the name of Allah. Peace be upon you — say it to those at home.*
- «Когда человек входит в свой дом и поминает Аллаха при входе и во время еды, шайтан говорит: „Нет вам ни ночлега, ни ужина“». И приветствуйте друг друга, входя в дома (ан-Нур 24:61).  
  *“When a man enters his house and remembers Allah as he enters and when he eats, Shaytan says: there is no place for you to stay and no dinner.” And greet one another when you enter houses (an-Nur 24:61).*  
  **Муслим, 2018; Ан-Нур 24:61** · Muslim 2018; An-Nur 24:61

### Bismillah. Alhamdulillah. Subhanal-ladhi sakhkhara lana… — ×1

*Bismillah. Alhamdulillah. Subhanal-ladhi sakhkhara lana hadha wa ma kunna lahu muqrinin, wa inna ila rabbina lamunqalibun. Alhamdulillah, alhamdulillah, alhamdulillah. Allahu akbar, Allahu akbar, Allahu akbar. Subhanakallahumma inni dhalamtu nafsi faghfir li, fa-innahu la yaghfirudh-dhunuba illa ant.*

> بِسْمِ اللَّهِ، الْحَمْدُ لِلَّهِ، سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَٰذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ، وَإِنَّا إِلَىٰ رَبِّنَا لَمُنْقَلِبُونَ، الْحَمْدُ لِلَّهِ، الْحَمْدُ لِلَّهِ، الْحَمْدُ لِلَّهِ، اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، سُبْحَانَكَ اللَّهُمَّ إِنِّي ظَلَمْتُ نَفْسِي فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ

- С именем Аллаха. Хвала Аллаху. Пречист Тот, Кто подчинил нам это, ведь сами мы не смогли бы этого сделать, и, поистине, мы вернёмся к нашему Господу. Хвала Аллаху (3 раза). Аллах велик (3 раза). Пречист Ты, о Аллах! Поистине, я поступил несправедливо по отношению к самому себе, прости же меня, ибо никто не прощает грехов, кроме Тебя.  
  *In the name of Allah. Praise be to Allah. Glory be to Him who has subjected this to us, and we could never have done it by ourselves, and to our Lord we will surely return. Praise be to Allah (3 times). Allah is the Greatest (3 times). Glory be to You, O Allah; I have wronged myself, so forgive me, for none forgives sins but You.*
- Это сказал Али, садясь верхом, а потом засмеялся и сказал, что так делал Пророк ﷺ, который сказал: «Поистине, твой Господь удивляется Своему рабу, когда тот говорит: „Прости мне мои грехи“, — зная, что никто, кроме Него, не прощает грехов». Аят — аз-Зухруф 43:13–14.  
  *Said by Ali when he mounted his riding animal; then he laughed and said the Prophet ﷺ had done the same, and said: “Your Lord marvels at His servant when he says ‘forgive me my sins’, knowing that none forgives sins but Him.” The verse is az-Zukhruf 43:13–14.*  
  **Абу Дауд, 2602; ат-Тирмизи, 3446; достоверный (аль-Албани)** · Abu Dawud 2602, at-Tirmidhi 3446; sahih (al-Albani)

## 4. Before sleep

Ayat al-Kursi and the three Quls use the same Arabic and translations as the morning/evening adhkar (`Adhkar.kt`).

### Ayat al-Kursi — ×1

- «Когда ляжешь в постель, прочитай „Аят аль-Курси“: Аллах приставит к тебе хранителя, и шайтан не приблизится к тебе до утра».  
  *“When you go to bed, recite Ayat al-Kursi: a guardian from Allah will stay with you, and no devil will come near you until morning.”*  
  **аль-Бухари, 5010** · al-Bukhari 5010

### Amanar-rasulu bima unzila ilayhi mir-rabbihi wal-mu'minun.… — ×1

*Amanar-rasulu bima unzila ilayhi mir-rabbihi wal-mu'minun. Kullun amana billahi wa mala'ikatihi wa kutubihi wa rusulih, la nufarriqu bayna ahadim-mir-rusulih. Wa qalu sami'na wa ata'na, ghufranaka rabbana wa ilaykal-masir. La yukallifullahu nafsan illa wus'aha, laha ma kasabat wa 'alayha maktasabat. Rabbana la tu'akhidhna in nasina aw akhta'na. Rabbana wa la tahmil 'alayna isran kama hamaltahu 'alal-ladhina min qablina. Rabbana wa la tuhammilna ma la taqata lana bih. Wa'fu 'anna, waghfir lana, warhamna. Anta mawlana fansurna 'alal-qawmil-kafirin.*

> آمَنَ الرَّسُولُ بِمَا أُنْزِلَ إِلَيْهِ مِنْ رَبِّهِ وَالْمُؤْمِنُونَ ۚ كُلٌّ آمَنَ بِاللَّهِ وَمَلَائِكَتِهِ وَكُتُبِهِ وَرُسُلِهِ لَا نُفَرِّقُ بَيْنَ أَحَدٍ مِنْ رُسُلِهِ ۚ وَقَالُوا سَمِعْنَا وَأَطَعْنَا ۖ غُفْرَانَكَ رَبَّنَا وَإِلَيْكَ الْمَصِيرُ ۝ لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا ۚ لَهَا مَا كَسَبَتْ وَعَلَيْهَا مَا اكْتَسَبَتْ ۗ رَبَّنَا لَا تُؤَاخِذْنَا إِنْ نَسِينَا أَوْ أَخْطَأْنَا ۚ رَبَّنَا وَلَا تَحْمِلْ عَلَيْنَا إِصْرًا كَمَا حَمَلْتَهُ عَلَى الَّذِينَ مِنْ قَبْلِنَا ۚ رَبَّنَا وَلَا تُحَمِّلْنَا مَا لَا طَاقَةَ لَنَا بِهِ ۖ وَاعْفُ عَنَّا وَاغْفِرْ لَنَا وَارْحَمْنَا ۚ أَنْتَ مَوْلَانَا فَانْصُرْنَا عَلَى الْقَوْمِ الْكَافِرِينَ

- Посланник и верующие уверовали в то, что ниспослано ему от Господа. Все они уверовали в Аллаха, Его ангелов, Его Писания и Его посланников. Они говорят: «Мы не делаем различий между Его посланниками». Они говорят: «Слушаем и повинуемся! Прощения Твоего просим, Господь наш, и к Тебе предстоит прибытие». Аллах не возлагает на человека сверх его возможностей. Ему достанется то, что он приобрёл, и против него будет то, что он приобрёл. «Господь наш! Не наказывай нас, если мы забыли или ошиблись. Господь наш! Не возлагай на нас бремя, которое Ты возложил на наших предшественников. Господь наш! Не обременяй нас тем, что нам не по силам. Будь снисходителен к нам! Прости нас и помилуй! Ты — наш Покровитель. Помоги же нам одержать верх над неверующими людьми». (Аль-Бакара 2:285–286)  
  *The Messenger has believed in what was revealed to him from his Lord, and so have the believers. All of them have believed in Allah, His angels, His books and His messengers: “We make no distinction between any of His messengers.” And they say: “We hear and we obey. Your forgiveness, our Lord, and to You is the final return.” Allah does not burden a soul beyond what it can bear. It gets the good it has earned, and bears the evil it has earned. “Our Lord, do not take us to task if we forget or make a mistake. Our Lord, do not place on us a burden like the one You placed on those before us. Our Lord, do not burden us with what we cannot bear. Pardon us, forgive us and have mercy on us. You are our Protector, so help us against the disbelieving people.” (Al-Baqarah 2:285–286)*
- «Тому, кто прочтёт ночью два последних аята суры „аль-Бакара“, их будет достаточно».  
  *“Whoever recites the last two verses of Surat al-Baqarah at night, they will suffice him.”*  
  **аль-Бухари, 5009; Муслим, 807** · al-Bukhari 5009, Muslim 807

### Qul huwallahu ahad… · Qul a'udhu bi-rabbil-falaq… · Qul… — ×3

*Qul huwallahu ahad… · Qul a'udhu bi-rabbil-falaq… · Qul a'udhu bi-rabbin-nas…*

- Сложи ладони, слегка подуй в них и прочитай суры «Аль-Ихлас», «Аль-Фаляк» и «Ан-Нас». Затем оботри ладонями тело, сколько сможешь, начиная с головы и лица. Сделай так три раза.  
  *Cup your hands, blow into them lightly and recite Al-Ikhlas, Al-Falaq and An-Nas. Then wipe your hands over as much of your body as you can, starting with your head and face. Do this three times.*
- Так Пророк ﷺ делал каждую ночь, ложась в постель.  
  *What the Prophet ﷺ did every night when he went to bed.*  
  **аль-Бухари, 5017** · al-Bukhari 5017

### SubhanAllah — ×33

> سُبْحَانَ اللَّهِ

- Пречист Аллах  
  *Glory be to Allah*
- Пророк ﷺ научил Али и Фатиму: когда ляжете в постель, скажите „Субхана-Ллах“ 33 раза, „аль-хамду ли-Ллях“ 33 раза и „Аллаху акбар“ 34 раза — «это лучше для вас, чем слуга».  
  *The Prophet ﷺ taught Ali and Fatimah: when you go to bed, say SubhanAllah 33 times, Alhamdulillah 33 times and Allahu akbar 34 times — “that is better for you than a servant.”*  
  **аль-Бухари, 6318; Муслим, 2727** · al-Bukhari 6318, Muslim 2727

### Alhamdulillah — ×33

> الْحَمْدُ لِلَّهِ

- Хвала Аллаху  
  *All praise is due to Allah*
- Пророк ﷺ научил Али и Фатиму: когда ляжете в постель, скажите „Субхана-Ллах“ 33 раза, „аль-хамду ли-Ллях“ 33 раза и „Аллаху акбар“ 34 раза — «это лучше для вас, чем слуга».  
  *The Prophet ﷺ taught Ali and Fatimah: when you go to bed, say SubhanAllah 33 times, Alhamdulillah 33 times and Allahu akbar 34 times — “that is better for you than a servant.”*  
  **аль-Бухари, 6318; Муслим, 2727** · al-Bukhari 6318, Muslim 2727

### Allahu akbar — ×34

> اللَّهُ أَكْبَرُ

- Аллах велик  
  *Allah is the Greatest*
- Пророк ﷺ научил Али и Фатиму: когда ляжете в постель, скажите „Субхана-Ллах“ 33 раза, „аль-хамду ли-Ллях“ 33 раза и „Аллаху акбар“ 34 раза — «это лучше для вас, чем слуга».  
  *The Prophet ﷺ taught Ali and Fatimah: when you go to bed, say SubhanAllah 33 times, Alhamdulillah 33 times and Allahu akbar 34 times — “that is better for you than a servant.”*  
  **аль-Бухари, 6318; Муслим, 2727** · al-Bukhari 6318, Muslim 2727

### Bismika Allahumma amutu wa ahya — ×1

> بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا

- С Твоим именем, о Аллах, я умираю и оживаю.  
  *In Your name, O Allah, I die and I live.*
- Так говорил Пророк ﷺ, когда ложился спать.  
  *What the Prophet ﷺ said when he lay down to sleep.*  
  **аль-Бухари, 6312, 6324** · al-Bukhari 6312, 6324

## 5. Islamic calendar

Hijri dates are calculated with the Umm al-Qura calendar (ICU on both phone and Mac) and can be moved −2…+2 days in Settings to match local moon sighting.

### Zikr shown on special days

#### Allahu akbar, Allahu akbar, la ilaha illallah, wallahu…

> اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، لَا إِلَٰهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، وَلِلَّهِ الْحَمْدُ

- Аллах велик, Аллах велик, нет божества, кроме Аллаха; Аллах велик, Аллах велик, и хвала Аллаху.  
  *Allah is the Greatest, Allah is the Greatest, there is no god but Allah; Allah is the Greatest, Allah is the Greatest, and all praise is for Allah.*
- Такбир Ибн Мас‘уда. В десять дней зуль-хиджа Ибн Умар и Абу Хурайра выходили на рынок, произнося такбир, и люди произносили такбир вслед за ними.  
  *The takbir of Ibn Mas'ud. In the ten days of Dhul Hijjah, Ibn Umar and Abu Hurayrah would go out to the market saying takbir, and the people said takbir with them.*  
  **Ибн Аби Шейба, иснад достоверный (аль-Албани, «Ирва аль-галиль», 3/125); аль-Бухари, «Книга двух праздников», перед 969** · Ibn Abi Shaybah, chain sahih (al-Albani, Irwa' al-Ghalil 3/125); al-Bukhari, Book of the Two Eids, before 969

#### La ilaha illallahu wahdahu la sharika lah, lahul-mulku wa…

> لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ

- Нет божества, кроме одного лишь Аллаха, у Которого нет сотоварища. Ему принадлежит владычество, Ему хвала, и Он всё может.  
  *There is no god but Allah alone, with no partner. His is the dominion and His is the praise, and He has power over all things.*
- «Лучшая мольба — мольба в день Арафа, и лучшее из того, что говорил я и пророки до меня: „Ля иляха илля-Ллаху вахдаху ля шарика лях…“».  
  *“The best supplication is the supplication of the day of Arafah, and the best thing that I and the prophets before me have said is: La ilaha illallahu wahdahu la sharika lah…”*  
  **ат-Тирмизи, 3585; хасан (аль-Албани)** · at-Tirmidhi 3585; hasan (al-Albani)

#### Allahumma innaka 'afuwwun tuhibbul-'afwa fa'fu 'anni

> اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي

- О Аллах, поистине, Ты — Прощающий, любишь прощать, так прости же меня.  
  *O Allah, You are Pardoning and You love to pardon, so pardon me.*
- Аиша спросила, что говорить, если она узнает, какая ночь — Ночь предопределения, и Пророк ﷺ научил её этим словам.  
  *Aishah asked what to say if she knew which night is Laylat al-Qadr, and the Prophet ﷺ taught her this.*  
  **ат-Тирмизи, 3513; Ибн Маджа, 3850; достоверный (аль-Албани)** · at-Tirmidhi 3513, Ibn Majah 3850; sahih (al-Albani)

When: takbir on 1–13 Dhul Hijjah and on Eid al-Fitr; on 9 Dhul Hijjah the Arafah dua or takbir; the 'afw dua from 21 Ramadan. About half of reminders on those days.

### Special days

A fasting reminder comes the evening before days marked *fast* (Mondays and Thursdays only if turned on; for the white days and the six of Shawwal only before the first day). No fasting reminder for a day on which fasting is not allowed.

#### День Арафа — Day of Arafah (fast)

`d.month == 12 && d.day == 9`

- Пост в этот день искупает грехи прошлого и будущего года (для тех, кто не в хадже). Лучшая мольба — в этот день.  
  *Fasting it expiates the sins of the past year and the coming year (for those not on Hajj). The best dua is on this day.*  
  **Муслим, 1162; ат-Тирмизи, 3585, хасан (аль-Албани)** · Muslim 1162; at-Tirmidhi 3585, hasan (al-Albani)

#### Курбан-байрам — Eid al-Adha (noFasting)

`d.month == 12 && d.day == 10`

- Такбир, праздничная молитва и жертвоприношение. В день праздника не постятся.  
  *Takbir, the Eid prayer and the sacrifice. No fasting on the day of Eid.*  
  **аль-Бухари, 1990; Муслим, 1137** · al-Bukhari 1990, Muslim 1137

#### Дни ташрика — Days of tashriq (noFasting)

`d.month == 12 && d.day in 11..13`

- «Дни еды, питья и поминания Аллаха». Такбир продолжается; поститься нельзя.  
  *“Days of eating, drinking and remembering Allah.” Takbir continues; no fasting.*  
  **Муслим, 1141** · Muslim 1141

#### Десять дней зуль-хиджа — The ten days of Dhul Hijjah

`d.month == 12 && d.day in 1..8`

- Нет дней, в которые благие дела были бы лучше, чем в эти. Чаще произноси такбир.  
  *No days are better for good deeds than these. Say takbir often.*  
  **аль-Бухари, 969, и глава перед ним** · al-Bukhari 969 and the chapter before it

#### Ураза-байрам — Eid al-Fitr (noFasting)

`d.month == 10 && d.day == 1`

- Такбир и праздничная молитва. В день праздника не постятся.  
  *Takbir and the Eid prayer. No fasting on the day of Eid.*  
  **Аль-Бакара 2:185; аль-Бухари, 1990; Муслим, 1137** · Al-Baqarah 2:185; al-Bukhari 1990, Muslim 1137

#### Последние десять ночей Рамадана — The last ten nights of Ramadan

`d.month == 9 && d.day >= 21`

- Ищите Ночь предопределения в нечётные ночи последней десятки. Она лучше тысячи месяцев.  
  *Seek Laylat al-Qadr in the odd nights of the last ten. It is better than a thousand months.*  
  **аль-Бухари, 2017; Аль-Кадр 97:3** · al-Bukhari 2017; Al-Qadr 97:3

#### Рамадан — Ramadan

`d.month == 9`

- Месяц, в который был ниспослан Коран. «Тому, кто постился в Рамадан с верой и надеждой на награду, простятся прежние грехи».  
  *The month in which the Qur'an was revealed. “Whoever fasts Ramadan out of faith and hoping for reward, his past sins are forgiven.”*  
  **Аль-Бакара 2:185; аль-Бухари, 38; Муслим, 760** · Al-Baqarah 2:185; al-Bukhari 38, Muslim 760

#### Тасу‘а (9 мухаррама) — Tasu'a (9 Muharram) (fast)

`d.month == 1 && d.day == 9`

- Пророк ﷺ собирался поститься девятого числа вместе с Ашурой.  
  *The Prophet ﷺ intended to fast the ninth together with Ashura.*  
  **Муслим, 1134** · Muslim 1134

#### Ашура (10 мухаррама) — Ashura (10 Muharram) (fast)

`d.month == 1 && d.day == 10`

- Пост в этот день искупает грехи прошлого года.  
  *Fasting it expiates the sins of the past year.*  
  **Муслим, 1162** · Muslim 1162

#### Шесть дней шавваля — Six days of Shawwal (fast)

`d.month == 10 && d.day >= 2`

- «Кто постился в Рамадан, а затем добавил к нему шесть дней шавваля, тот словно постился весь год».  
  *“Whoever fasts Ramadan and follows it with six days of Shawwal, it is as if he fasted the whole year.”*  
  **Муслим, 1164** · Muslim 1164

#### Мухаррам — месяц Аллаха — Muharram, the month of Allah

`d.month == 1`

- «Лучший пост после Рамадана — в месяц Аллаха мухаррам».  
  *“The best fasting after Ramadan is in Allah's month, Muharram.”*  
  **Муслим, 1163** · Muslim 1163

#### Белые дни — The white days (fast)

`d.day in 13..15 && d.month != 9 && d.month != 12`

- Пост трёх дней каждого месяца подобен посту весь год; Пророк ﷺ назвал 13-е, 14-е и 15-е числа.  
  *Fasting three days every month is like fasting all year; the Prophet ﷺ named the 13th, 14th and 15th.*  
  **аль-Бухари, 1981; Муслим, 721; ат-Тирмизи, 761, хасан (аль-Албани)** · al-Bukhari 1981, Muslim 721; at-Tirmidhi 761, hasan (al-Albani)

#### Понедельник и четверг — Monday and Thursday (fast, weekly)

`(w == MONDAY || w == THURSDAY) && d.month != 9`

- «Деяния представляются в понедельник и четверг, и я люблю, чтобы мои деяния представлялись, когда я пощусь».  
  *“Deeds are presented on Monday and Thursday, and I love that my deeds are presented while I am fasting.”*  
  **ат-Тирмизи, 747; достоверный (аль-Албани)** · at-Tirmidhi 747; sahih (al-Albani)

#### Пятница — Friday (weekly)

`w == FRIDAY`

- Почаще благословляй Пророка ﷺ и прочитай суру «Аль-Кахф».  
  *Send many blessings upon the Prophet ﷺ, and read Surat al-Kahf.*  
  **Абу Дауд, 1047; аль-Хаким — оба достоверны (аль-Албани, «Сахих аль-джами‘», 6470)** · Abu Dawud 1047; al-Hakim — both sahih (al-Albani, Sahih al-Jami' 6470)
