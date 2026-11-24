# Religious texts and their sources

Everything below is generated from `android/app/src/main/java/app/zikrreminder/Sunnah.kt` by `android/scripts/sources_doc.py`. It is exactly what the phone (and, for virtues and the calendar in English and Russian, the Mac) shows.

**How texts were chosen.** Only the Qur'an, Sahih al-Bukhari and Sahih Muslim, or hadith graded sahih or hasan by Shaykh al-Albani — as collected in *Hisn al-Muslim* (Sa'id al-Qahtani), which follows his gradings. Hadith numbers: al-Bukhari and Muslim as in Fath al-Bari and Muhammad Fu'ad 'Abd al-Baqi; the Sunan as on sunnah.com. Nothing is included for days without an established sunnah (15 Sha'ban, Rajab, the Mawlid, the night of Isra and Mi'raj). Attributes of Allah are translated literally (e.g. «удивляется» for يعجب), without interpretation.

**Translations.** Qur'an verses: Sahih International (English), Elmir Kuliev (Russian), Vasim Məmmədəliyev and Ziya Bünyadov (Azerbaijani) and the Diyanet İşleri meal (Turkish). Məmmədəliyev–Bünyadov is shown without its explanatory brackets and in today's spelling (*mömin*, not *mö’min*), the way the Russian leaves out Kuliev's brackets. Hadith and duas in Azerbaijani and Turkish were translated for the app from the Arabic, following the English and Russian; they need the same check by someone you trust.

**Please have someone you trust check every text, translation and number before relying on it.** To change something, edit `Sunnah.kt` (and the same text in `Sources/Sunnah.swift` for the Mac), then run the script.

Each entry: Russian as shown in the app, *English as shown in the app*, 🇦🇿 Azerbaijani, 🇹🇷 Turkish, then **source in Russian** · English · Azerbaijani · Turkish.

## 1. Virtues on reminders

Rotated under each reminder (Settings → Reminders → Show virtues): the zikr's own virtue about two times in three, otherwise a general one.

### `builtin.subhanallah`

- «Разве не способен кто-нибудь из вас приобретать каждый день по тысяче благих дел? Пусть он сто раз скажет „Субхана-Ллах“, и ему запишется тысяча благих дел или с него будет снята тысяча грехов».  
  *“Is any of you unable to earn a thousand good deeds every day? He glorifies Allah a hundred times, and a thousand good deeds are written for him or a thousand sins are wiped away.”*  
  🇦🇿 «Məgər sizdən biriniz hər gün min savab qazanmaqdan acizdirmi? Allahı yüz dəfə təsbih etsin, ona min savab yazılar və ya min günahı silinər».  
  🇹🇷 “Sizden biriniz her gün bin sevap kazanmaktan aciz midir? Allah'ı yüz defa tesbih etsin; ona bin sevap yazılır ya da bin günahı silinir.”  
  **Муслим, 2698** · Muslim 2698 · Müslim, 2698 · Müslim, 2698
- «„Аль-хамду ли-Ллях“ наполняет весы, а „Субхана-Ллах“ и „аль-хамду ли-Ллях“ наполняют то, что между небесами и землёй».  
  *“Alhamdulillah fills the Scale, and SubhanAllah and Alhamdulillah fill what is between the heavens and the earth.”*  
  🇦🇿 «„Əlhəmdulillah“ Mizanı doldurur, „Sübhanallah“ və „Əlhəmdulillah“ isə göylərlə yer arasını doldurur».  
  🇹🇷 “Elhamdülillah mizanı doldurur; Sübhanallah ve Elhamdülillah ise gökler ile yer arasını doldurur.”  
  **Муслим, 223** · Muslim 223 · Müslim, 223 · Müslim, 223
- «Самых любимых Аллахом слов четыре: „Субхана-Ллах“, „аль-хамду ли-Ллях“, „ля иляха илля-Ллах“ и „Аллаху акбар“. Неважно, с какого из них ты начнёшь».  
  *“The most beloved words to Allah are four: SubhanAllah, Alhamdulillah, La ilaha illallah and Allahu akbar. It does not matter which you begin with.”*  
  🇦🇿 «Allaha ən sevimli sözlər dörddür: „Sübhanallah“, „Əlhəmdulillah“, „La ilahə illallah“ və „Allahu əkbər“. Hansından başlamağının fərqi yoxdur».  
  🇹🇷 “Allah'a en sevimli söz dörttür: Sübhanallah, Elhamdülillah, La ilahe illallah ve Allahu ekber. Hangisiyle başladığının bir önemi yoktur.”  
  **Муслим, 2137** · Muslim 2137 · Müslim, 2137 · Müslim, 2137

### `builtin.alhamdulillah`

- «„Аль-хамду ли-Ллях“ наполняет весы, а „Субхана-Ллах“ и „аль-хамду ли-Ллях“ наполняют то, что между небесами и землёй».  
  *“Alhamdulillah fills the Scale, and SubhanAllah and Alhamdulillah fill what is between the heavens and the earth.”*  
  🇦🇿 «„Əlhəmdulillah“ Mizanı doldurur, „Sübhanallah“ və „Əlhəmdulillah“ isə göylərlə yer arasını doldurur».  
  🇹🇷 “Elhamdülillah mizanı doldurur; Sübhanallah ve Elhamdülillah ise gökler ile yer arasını doldurur.”  
  **Муслим, 223** · Muslim 223 · Müslim, 223 · Müslim, 223
- «Поистине, Аллах доволен Своим рабом, который, поев, восхваляет Его за это и, попив, восхваляет Его за это».  
  *“Allah is pleased with His servant who eats and praises Him for it, and drinks and praises Him for it.”*  
  🇦🇿 «Allah yeyib buna görə Ona həmd edən, içib buna görə Ona həmd edən bəndəsindən razı qalır».  
  🇹🇷 “Allah, yiyip de bunun için O'na hamd eden, içip de bunun için O'na hamd eden kulundan razı olur.”  
  **Муслим, 2734** · Muslim 2734 · Müslim, 2734 · Müslim, 2734
- «Если вы будете благодарны, Я непременно дам вам ещё больше».  
  *“If you are grateful, I will surely give you more.”*  
  🇦🇿 «Əgər Mənə şükür etsəniz, sizə olan nemətimi artıracağam».  
  🇹🇷 “Şükrederseniz and olsun ki, size karşılığını artıracağım.”  
  **Ибрахим 14:7** · Ibrahim 14:7 · İbrahim 14:7 · İbrahim 14:7

### `builtin.allahu-akbar`

- «Самых любимых Аллахом слов четыре: „Субхана-Ллах“, „аль-хамду ли-Ллях“, „ля иляха илля-Ллах“ и „Аллаху акбар“. Неважно, с какого из них ты начнёшь».  
  *“The most beloved words to Allah are four: SubhanAllah, Alhamdulillah, La ilaha illallah and Allahu akbar. It does not matter which you begin with.”*  
  🇦🇿 «Allaha ən sevimli sözlər dörddür: „Sübhanallah“, „Əlhəmdulillah“, „La ilahə illallah“ və „Allahu əkbər“. Hansından başlamağının fərqi yoxdur».  
  🇹🇷 “Allah'a en sevimli söz dörttür: Sübhanallah, Elhamdülillah, La ilahe illallah ve Allahu ekber. Hangisiyle başladığının bir önemi yoktur.”  
  **Муслим, 2137** · Muslim 2137 · Müslim, 2137 · Müslim, 2137
- «Сказать „Субхана-Ллах, валь-хамду ли-Ллях, ва ля иляха илля-Ллах, ва-Ллаху акбар“ для меня любимее всего, над чем восходит солнце».  
  *“Saying SubhanAllah, Alhamdulillah, La ilaha illallah and Allahu akbar is more beloved to me than everything the sun rises over.”*  
  🇦🇿 «„Sübhanallah, əlhəmdulillah, la ilahə illallah, Allahu əkbər“ deməyim mənim üçün üzərinə günəş doğan hər şeydən daha sevimlidir».  
  🇹🇷 “Sübhanallah, elhamdülillah, la ilahe illallah ve Allahu ekber demem, bana üzerine güneşin doğduğu her şeyden daha sevimlidir.”  
  **Муслим, 2695** · Muslim 2695 · Müslim, 2695 · Müslim, 2695

### `builtin.la-ilaha-illallah`

- «Лучший зикр — „ля иляха илля-Ллах“».  
  *“The best remembrance is La ilaha illallah.”*  
  🇦🇿 «Zikrin ən fəzilətlisi „La ilahə illallah“dır».  
  🇹🇷 “Zikrin en faziletlisi ‘La ilahe illallah’tır.”  
  **ат-Тирмизи, 3383; хасан (аль-Албани)** · at-Tirmidhi 3383; hasan (al-Albani) · Tirmizi, 3383; həsən (Albani) · Tirmizi, 3383; hasen (Elbani)
- «Знай же, что нет божества, кроме Аллаха, и проси прощения за свой грех».  
  *“Know that there is no god but Allah, and ask forgiveness for your sin.”*  
  🇦🇿 «Bil ki, Allahdan başqa heç bir tanrı yoxdur. Həm öz günahlarının, həm də mömin kişilərin və qadınların bağışlanmasını dilə».  
  🇹🇷 “Bil ki, Allah'tan başka tanrı yoktur; kendinin, inanmış erkek ve kadınların günahlarının bağışlanmasını dile.”  
  **Мухаммад 47:19** · Muhammad 47:19 · Muhəmməd 47:19 · Muhammed 47:19
- «Самых любимых Аллахом слов четыре: „Субхана-Ллах“, „аль-хамду ли-Ллях“, „ля иляха илля-Ллах“ и „Аллаху акбар“. Неважно, с какого из них ты начнёшь».  
  *“The most beloved words to Allah are four: SubhanAllah, Alhamdulillah, La ilaha illallah and Allahu akbar. It does not matter which you begin with.”*  
  🇦🇿 «Allaha ən sevimli sözlər dörddür: „Sübhanallah“, „Əlhəmdulillah“, „La ilahə illallah“ və „Allahu əkbər“. Hansından başlamağının fərqi yoxdur».  
  🇹🇷 “Allah'a en sevimli söz dörttür: Sübhanallah, Elhamdülillah, La ilahe illallah ve Allahu ekber. Hangisiyle başladığının bir önemi yoktur.”  
  **Муслим, 2137** · Muslim 2137 · Müslim, 2137 · Müslim, 2137

### `builtin.astaghfirullah`

- «Клянусь Аллахом, поистине, я прошу у Аллаха прощения и приношу Ему покаяние более семидесяти раз в день».  
  *“By Allah, I ask Allah's forgiveness and turn to Him in repentance more than seventy times a day.”*  
  🇦🇿 «Allaha and olsun ki, mən gündə yetmiş dəfədən çox Allahdan bağışlanma diləyir və Ona tövbə edirəm».  
  🇹🇷 “Allah'a yemin ederim ki, ben günde yetmiş defadan fazla Allah'tan bağışlanma diler ve O'na tövbe ederim.”  
  **аль-Бухари, 6307** · al-Bukhari 6307 · Buxari, 6307 · Buhari, 6307
- «Просите прощения у вашего Господа, ибо Он — Прощающий. Он пошлёт вам с неба обильные дожди, поможет вам имуществом и сыновьями».  
  *“Ask forgiveness of your Lord. Indeed, He is ever a Perpetual Forgiver. He will send rain from the sky upon you in abundance and give you increase in wealth and children.”*  
  🇦🇿 «Rəbbinizdən bağışlanmağınızı diləyin. Çünki O, çox bağışlayandır! O sizə göydən bol yağış göndərər, sizə mal-dövlət, oğul-uşaq əta edər».  
  🇹🇷 “Rabbinizden bağışlanma dileyin; doğrusu O, çok bağışlayandır. Size gökten bol bol yağmur indirsin, sizi mallar ve oğullarla desteklesin.”  
  **Нух 71:10–12** · Nuh 71:10–12 · Nuh 71:10–12 · Nuh 71:10–12

### `builtin.subhanallahi-wa-bihamdihi`

- «Тому, кто сто раз в день скажет „Субхана-Ллахи ва би-хамдихи“, простятся его грехи, даже если их было столько, сколько пены в море».  
  *“Whoever says ‘SubhanAllahi wa bihamdihi’ a hundred times a day, his sins are wiped away, even if they were like the foam of the sea.”*  
  🇦🇿 «Kim gündə yüz dəfə „Sübhanallahi və bihəmdihi“ desə, günahları dəniz köpüyü qədər olsa belə, silinər».  
  🇹🇷 “Kim günde yüz defa ‘Sübhanallahi ve bihamdihi’ derse, günahları deniz köpüğü kadar olsa bile silinir.”  
  **аль-Бухари, 6405; Муслим, 2691** · al-Bukhari 6405, Muslim 2691 · Buxari, 6405; Müslim, 2691 · Buhari, 6405; Müslim, 2691
- «Самые любимые Аллахом слова: „Субхана-Ллахи ва би-хамдихи“».  
  *“The most beloved words to Allah: SubhanAllahi wa bihamdihi.”*  
  🇦🇿 «Allaha ən sevimli söz: „Sübhanallahi və bihəmdihi“».  
  🇹🇷 “Allah'a en sevimli söz: Sübhanallahi ve bihamdihi.”  
  **Муслим, 2731** · Muslim 2731 · Müslim, 2731 · Müslim, 2731

### `builtin.subhanallahil-azim`

- «Два слова, лёгкие для языка, тяжёлые на весах и любимые Милостивым: „Субхана-Ллахи ва би-хамдихи, Субхана-Ллахиль-‘Азым“».  
  *“Two words, light on the tongue, heavy on the Scale, beloved to the Most Merciful: SubhanAllahi wa bihamdihi, SubhanAllahil-'Azim.”*  
  🇦🇿 «İki kəlmə var ki, dilə yüngül, Mizanda ağır, Rəhmana sevimlidir: „Sübhanallahi və bihəmdihi, Sübhanallahil-Əzim“».  
  🇹🇷 “İki kelime vardır ki dile hafif, mizanda ağır, Rahman'a sevimlidir: Sübhanallahi ve bihamdihi, Sübhanallahil-azim.”  
  **аль-Бухари, 6406; Муслим, 2694** · al-Bukhari 6406, Muslim 2694 · Buxari, 6406; Müslim, 2694 · Buhari, 6406; Müslim, 2694
- «Тому, кто скажет „Субхана-Ллахиль-‘Азыми ва би-хамдихи“, будет посажена пальма в Раю».  
  *“Whoever says ‘SubhanAllahil-'Azim wa bihamdihi’, a palm tree is planted for him in Paradise.”*  
  🇦🇿 «Kim „Sübhanallahil-Əzimi və bihəmdihi“ desə, onun üçün Cənnətdə bir xurma ağacı əkilər».  
  🇹🇷 “Kim ‘Sübhanallahil-azimi ve bihamdihi’ derse, onun için cennette bir hurma ağacı dikilir.”  
  **ат-Тирмизи, 3464; достоверный (аль-Албани)** · at-Tirmidhi 3464; sahih (al-Albani) · Tirmizi, 3464; səhih (Albani) · Tirmizi, 3464; sahih (Elbani)
- «Прославляй же имя твоего Господа Великого!»  
  *“So glorify the name of your Lord, the Most Great.”*  
  🇦🇿 «Belə olduqda ulu olan Rəbbinin adını müqəddəs tutub zikr et!»  
  🇹🇷 “Öyleyse çok büyük Rabbinin adını tesbih et.”  
  **Аль-Ваки'а 56:74** · Al-Waqi'ah 56:74 · Vaqiə 56:74 · Vakıa 56:74

### `builtin.la-hawla`

- «Не указать ли тебе на одно из сокровищ Рая? Это „ля хауля ва ля куввата илля би-Ллях“».  
  *“Shall I not tell you of a treasure from the treasures of Paradise? La hawla wa la quwwata illa billah.”*  
  🇦🇿 «Sənə Cənnət xəzinələrindən bir xəzinəni xəbər verimmi? „La həvlə və la quvvətə illa billah“».  
  🇹🇷 “Sana cennet hazinelerinden bir hazineyi haber vereyim mi? La havle ve la kuvvete illa billah.”  
  **аль-Бухари, 6384; Муслим, 2704** · al-Bukhari 6384, Muslim 2704 · Buxari, 6384; Müslim, 2704 · Buhari, 6384; Müslim, 2704

### `builtin.salawat`

- «Тому, кто благословит меня один раз, Аллах воздаст за это десятикратно».  
  *“Whoever sends one blessing upon me, Allah sends ten blessings upon him.”*  
  🇦🇿 «Kim mənə bir dəfə salavat göndərsə, Allah ona on dəfə rəhmət göndərər».  
  🇹🇷 “Kim bana bir defa salavat getirirse, Allah da ona on defa rahmet eder.”  
  **Муслим, 408** · Muslim 408 · Müslim, 408 · Müslim, 408
- «Воистину, Аллах и Его ангелы благословляют Пророка. О те, которые уверовали! Благословляйте его и приветствуйте миром».  
  *“Allah and His angels send blessings upon the Prophet. O you who believe, send blessings upon him and greet him with peace.”*  
  🇦🇿 «Həqiqətən, Allah və Onun mələkləri Peyğəmbərə salavat göndərirlər. Ey iman gətirənlər! Siz də ona salavat göndərib layiqincə salamlayın!»  
  🇹🇷 “Şüphesiz Allah ve melekleri Peygamberi överler. Ey inananlar! Siz de onu övün, ona salat ve selam getirin.”  
  **Аль-Ахзаб 33:56** · Al-Ahzab 33:56 · Əhzab 33:56 · Ahzab 33:56
- «Почаще благословляйте меня в пятницу, ибо ваши благословения представляются мне».  
  *“Send many blessings upon me on Friday, for your blessings are shown to me.”*  
  🇦🇿 «Cümə günü mənə çoxlu salavat göndərin, çünki salavatlarınız mənə təqdim olunur».  
  🇹🇷 “Cuma günü bana çokça salavat getirin; çünkü salavatınız bana arz olunur.”  
  **Абу Дауд, 1047; достоверный (аль-Албани)** · Abu Dawud 1047; sahih (al-Albani) · Əbu Davud, 1047; səhih (Albani) · Ebu Davud, 1047; sahih (Elbani)

### `builtin.hasbunallah`

- „Хасбуна-Ллаху ва ни‘маль-вакиль“ сказал Ибрахим, когда его бросили в огонь, и это же сказал Мухаммад ﷺ, когда ему сказали: «Люди собрались против вас».  
  *Ibrahim said “Hasbunallahu wa ni'mal wakil” when he was thrown into the fire, and Muhammad ﷺ said it when told: “The people have gathered against you.”*  
  🇦🇿 „Həsbunallahu və nimal-vəkil“ sözlərini İbrahim oda atılanda dedi, Məhəmməd ﷺ də ona «İnsanlar sizə qarşı toplaşıblar» deyiləndə bunu söylədi.  
  🇹🇷 İbrahim, ateşe atıldığında “Hasbunallahu ve ni'mel vekil” dedi; Muhammed ﷺ de kendisine “İnsanlar size karşı toplandı” denildiğinde bunu söyledi.  
  **аль-Бухари, 4563** · al-Bukhari 4563 · Buxari, 4563 · Buhari, 4563
- «Тому, кто уповает на Аллаха, достаточно Его».  
  *“Whoever relies upon Allah, He is sufficient for him.”*  
  🇦🇿 «Kim Allaha təvəkkül etsə, Allah ona kifayət edər».  
  🇹🇷 “Allah'a güvenen kimseye O yeter.”  
  **Ат-Таляк 65:3** · At-Talaq 65:3 · Talaq 65:3 · Talak 65:3

### Any zikr (also your own)

- «Поминайте Меня, и Я буду помнить о вас».  
  *“Remember Me; I will remember you.”*  
  🇦🇿 «Belə olduqda siz Məni xatırlayın ki, Mən də sizi yada salım!»  
  🇹🇷 “Artık Beni anın, Ben de sizi anayım.”  
  **Аль-Бакара 2:152** · Al-Baqarah 2:152 · Bəqərə 2:152 · Bakara 2:152
- «Воистину, сердца успокаиваются при поминании Аллаха».  
  *“Verily, in the remembrance of Allah do hearts find rest.”*  
  🇦🇿 «Bilin ki, qəlblər yalnız Allahı zikr etməklə aram tapar!»  
  🇹🇷 “Dikkat edin, kalbler ancak Allah'ı anmakla huzura kavuşur.”  
  **Ар-Ра'д 13:28** · Ar-Ra'd 13:28 · Rəd 13:28 · Ra'd 13:28
- «Тот, кто поминает своего Господа, и тот, кто не поминает Его, подобны живому и мёртвому».  
  *“The one who remembers his Lord and the one who does not are like the living and the dead.”*  
  🇦🇿 «Rəbbini zikr edənlə zikr etməyən diri ilə ölü kimidir».  
  🇹🇷 “Rabbini anan ile anmayan, diri ile ölü gibidir.”  
  **аль-Бухари, 6407** · al-Bukhari 6407 · Buxari, 6407 · Buhari, 6407
- Аллах говорит: «Я — с Моим рабом, когда он поминает Меня. Если он помянет Меня про себя, Я помяну его про Себя, а если помянет Меня среди людей, Я помяну его среди тех, кто лучше их».  
  *Allah says: “I am with My servant when he remembers Me. If he remembers Me to himself, I remember him to Myself; if he remembers Me in a gathering, I remember him in a better gathering.”*  
  🇦🇿 Allah buyurur: «Bəndəm Məni zikr edəndə Mən onunlayam. Əgər Məni içində zikr etsə, Mən də onu Öz yanımda zikr edərəm; Məni bir camaat içində zikr etsə, Mən də onu daha xeyirli bir camaat içində zikr edərəm».  
  🇹🇷 Allah buyurur: “Kulum Beni andığında Ben onunla beraberim. Beni içinden anarsa, Ben de onu kendi katımda anarım; Beni bir topluluk içinde anarsa, Ben de onu daha hayırlı bir topluluk içinde anarım.”  
  **аль-Бухари, 7405; Муслим, 2675** · al-Bukhari 7405, Muslim 2675 · Buxari, 7405; Müslim, 2675 · Buhari, 7405; Müslim, 2675
- «Пусть твой язык не перестаёт быть влажным от поминания Аллаха».  
  *“Let your tongue stay moist with the remembrance of Allah.”*  
  🇦🇿 «Dilin daim Allahın zikri ilə nəm olsun».  
  🇹🇷 “Dilin daima Allah'ın zikriyle ıslak olsun.”  
  **ат-Тирмизи, 3375; достоверный (аль-Албани)** · at-Tirmidhi 3375; sahih (al-Albani) · Tirmizi, 3375; səhih (Albani) · Tirmizi, 3375; sahih (Elbani)
- «Муфарридун опередили всех». Его спросили: «А кто такие муфарридун?» Он ответил: «Мужчины и женщины, которые часто поминают Аллаха».  
  *“The mufarridun have gone ahead.” They asked: who are they? He said: “The men and women who remember Allah much.”*  
  🇦🇿 «Müfərridun önə keçdi». Soruşdular: «Müfərridun kimlərdir?» Buyurdu: «Allahı çox zikr edən kişilər və qadınlar».  
  🇹🇷 “Müferridun öne geçti.” “Müferridun kimlerdir?” diye sordular. Buyurdu ki: “Allah'ı çokça anan erkekler ve kadınlar.”  
  **Муслим, 2676** · Muslim 2676 · Müslim, 2676 · Müslim, 2676
- «О те, которые уверовали! Поминайте Аллаха многократно и прославляйте Его утром и перед закатом».  
  *“O you who believe, remember Allah with much remembrance, and glorify Him morning and evening.”*  
  🇦🇿 «Ey iman gətirənlər! Allahı çox zikr edin! Onu səhər-axşam təqdis edib şəninə təriflər deyin!»  
  🇹🇷 “Ey inananlar! Allah'ı çok anın. O'nu sabah akşam tesbih edin.”  
  **Аль-Ахзаб 33:41–42** · Al-Ahzab 33:41–42 · Əhzab 33:41–42 · Ahzab 33:41–42

## 2. Daily wird

Counts said in the morning and evening adhkar (same words) are added to the day's wird.

### SubhanAllah — ×100

> سُبْحَانَ اللَّهِ

- Пречист Аллах  
  *Glory be to Allah*  
  🇦🇿 Allah hər cür nöqsandan pakdır  
  🇹🇷 Allah her türlü eksiklikten münezzehtir
- «Разве не способен кто-нибудь из вас приобретать каждый день по тысяче благих дел? Пусть он сто раз скажет „Субхана-Ллах“, и ему запишется тысяча благих дел или с него будет снята тысяча грехов».  
  *“Is any of you unable to earn a thousand good deeds every day? He glorifies Allah a hundred times, and a thousand good deeds are written for him or a thousand sins are wiped away.”*  
  🇦🇿 «Məgər sizdən biriniz hər gün min savab qazanmaqdan acizdirmi? Allahı yüz dəfə təsbih etsin, ona min savab yazılar və ya min günahı silinər».  
  🇹🇷 “Sizden biriniz her gün bin sevap kazanmaktan aciz midir? Allah'ı yüz defa tesbih etsin; ona bin sevap yazılır ya da bin günahı silinir.”  
  **Муслим, 2698** · Muslim 2698 · Müslim, 2698 · Müslim, 2698

### SubhanAllahi wa bihamdihi — ×100

> سُبْحَانَ اللَّهِ وَبِحَمْدِهِ

- Пречист Аллах и хвала Ему  
  *Glory be to Allah and praise be to Him*  
  🇦🇿 Allah hər cür nöqsandan pakdır, həmd Ona məxsusdur  
  🇹🇷 Allah her türlü eksiklikten münezzehtir, hamd O'na mahsustur
- «Тому, кто скажет это сто раз в день, простятся его грехи, даже если их было столько, сколько пены в море».  
  *“Whoever says it a hundred times a day, his sins are wiped away, even if they were like the foam of the sea.”*  
  🇦🇿 «Kim bunu gündə yüz dəfə desə, günahları dəniz köpüyü qədər olsa belə, silinər».  
  🇹🇷 “Kim bunu günde yüz defa söylerse, günahları deniz köpüğü kadar olsa bile silinir.”  
  **аль-Бухари, 6405; Муслим, 2691** · al-Bukhari 6405, Muslim 2691 · Buxari, 6405; Müslim, 2691 · Buhari, 6405; Müslim, 2691

### La ilaha illallahu wahdahu la sharika lah, lahul-mulku wa… — ×100

*La ilaha illallahu wahdahu la sharika lah, lahul-mulku wa lahul-hamd, wa huwa 'ala kulli shay'in qadir*

> لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ

- Нет божества, кроме одного лишь Аллаха, у Которого нет сотоварища. Ему принадлежит владычество, Ему хвала, и Он всё может.  
  *There is no god but Allah alone, with no partner. His is the dominion and His is the praise, and He has power over all things.*  
  🇦🇿 Allahdan başqa ilah yoxdur; O təkdir, şəriki yoxdur. Mülk Onundur, həmd Ona məxsusdur və O, hər şeyə qadirdir.  
  🇹🇷 Allah'tan başka ilah yoktur; O tektir, ortağı yoktur. Mülk O'nundur, hamd O'na mahsustur ve O her şeye kadirdir.
- «Кто скажет это сто раз в день, получит награду, равную освобождению десяти рабов; ему запишется сто благих дел, с него снимется сто грехов, и это будет защитой от шайтана в тот день до вечера».  
  *“Whoever says it a hundred times a day: it equals freeing ten slaves, a hundred good deeds are written for him, a hundred sins are wiped away, and it protects him from Shaytan that day until evening.”*  
  🇦🇿 «Kim bunu gündə yüz dəfə desə, on qul azad etmiş kimi savab alar, ona yüz savab yazılar, yüz günahı silinər və o gün axşama qədər şeytandan qorunar».  
  🇹🇷 “Kim bunu günde yüz defa söylerse, on köle azat etmiş gibi sevap alır, ona yüz sevap yazılır, yüz günahı silinir ve o gün akşama kadar şeytandan korunur.”  
  **аль-Бухари, 3293, 6403; Муслим, 2691** · al-Bukhari 3293, 6403; Muslim 2691 · Buxari, 3293, 6403; Müslim, 2691 · Buhari, 3293, 6403; Müslim, 2691

### Astaghfirullaha wa atubu ilayh — ×100

> أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ

- Прошу прощения у Аллаха и приношу Ему покаяние.  
  *I seek Allah's forgiveness and turn to Him in repentance.*  
  🇦🇿 Allahdan bağışlanma diləyir, Ona tövbə edirəm.  
  🇹🇷 Allah'tan bağışlanma diler, O'na tövbe ederim.
- «О люди, приносите покаяние Аллаху, ибо, поистине, я приношу Ему покаяние сто раз в день».  
  *“O people, turn to Allah in repentance, for I turn to Him a hundred times a day.”*  
  🇦🇿 «Ey insanlar! Allaha tövbə edin, çünki mən Ona gündə yüz dəfə tövbə edirəm».  
  🇹🇷 “Ey insanlar! Allah'a tövbe edin; ben O'na günde yüz defa tövbe ediyorum.”  
  **Муслим, 2702** · Muslim 2702 · Müslim, 2702 · Müslim, 2702

## 3. Sunnah moments

### Bismillah, tawakkaltu 'alallah, wa la hawla wa la quwwata… — ×1

*Bismillah, tawakkaltu 'alallah, wa la hawla wa la quwwata illa billah*

> بِسْمِ اللَّهِ، تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ

- С именем Аллаха, уповаю на Аллаха, и нет силы и мощи ни у кого, кроме Аллаха.  
  *In the name of Allah, I put my trust in Allah, and there is no power nor strength except with Allah.*  
  🇦🇿 Allahın adı ilə. Allaha təvəkkül etdim. Güc və qüvvət yalnız Allahın köməyi ilədir.  
  🇹🇷 Allah'ın adıyla. Allah'a tevekkül ettim. Güç ve kuvvet ancak Allah'ın yardımıyladır.
- Тому, кто скажет это, выходя из дома, говорится: «Ты наставлен на прямой путь, избавлен от забот и защищён», и шайтан отходит от него.  
  *Whoever says this when leaving home, it is said to him: “You are guided, you are sufficed and you are protected,” and Shaytan turns away from him.*  
  🇦🇿 Kim evdən çıxanda bunu desə, ona: «Doğru yola yönəldildin, ehtiyacın ödəndi və qorundun» deyilər və şeytan ondan uzaqlaşar.  
  🇹🇷 Kim evinden çıkarken bunu söylerse, ona: “Doğru yola iletildin, ihtiyacın karşılandı ve korundun” denir ve şeytan ondan uzaklaşır.  
  **Абу Дауд, 5095; ат-Тирмизи, 3426; достоверный (аль-Албани)** · Abu Dawud 5095, at-Tirmidhi 3426; sahih (al-Albani) · Əbu Davud, 5095; Tirmizi, 3426; səhih (Albani) · Ebu Davud, 5095; Tirmizi, 3426; sahih (Elbani)

### Bismillah. As-salamu 'alaykum — ×1

> بِسْمِ اللَّهِ / السَّلَامُ عَلَيْكُمْ

- С именем Аллаха. Мир вам — приветствуй домашних.  
  *In the name of Allah. Peace be upon you — say it to those at home.*  
  🇦🇿 Allahın adı ilə. Salam olsun sizə — evdəkiləri salamla.  
  🇹🇷 Allah'ın adıyla. Selam üzerinize olsun — ev halkına selam ver.
- «Когда человек входит в свой дом и поминает Аллаха при входе и во время еды, шайтан говорит: „Нет вам ни ночлега, ни ужина“». И приветствуйте друг друга, входя в дома (ан-Нур 24:61).  
  *“When a man enters his house and remembers Allah as he enters and when he eats, Shaytan says: there is no place for you to stay and no dinner.” And greet one another when you enter houses (an-Nur 24:61).*  
  🇦🇿 «Kişi evinə girəndə və yemək yeyəndə Allahı zikr etsə, şeytan deyər: „Sizə burada nə gecələməyə yer var, nə də şam yeməyi“». Evlərə girəndə də bir-birinizi salamlayın (Nur 24:61).  
  🇹🇷 “Kişi evine girerken ve yemek yerken Allah'ı anarsa, şeytan der ki: ‘Size burada ne kalacak yer var ne de akşam yemeği.’” Evlere girdiğinizde de birbirinize selam verin (Nur 24:61).  
  **Муслим, 2018; Ан-Нур 24:61** · Muslim 2018; An-Nur 24:61 · Müslim, 2018; Nur 24:61 · Müslim, 2018; Nur 24:61

### Bismillah. Alhamdulillah. Subhanal-ladhi sakhkhara lana… — ×1

*Bismillah. Alhamdulillah. Subhanal-ladhi sakhkhara lana hadha wa ma kunna lahu muqrinin, wa inna ila rabbina lamunqalibun. Alhamdulillah, alhamdulillah, alhamdulillah. Allahu akbar, Allahu akbar, Allahu akbar. Subhanakallahumma inni dhalamtu nafsi faghfir li, fa-innahu la yaghfirudh-dhunuba illa ant.*

> بِسْمِ اللَّهِ، الْحَمْدُ لِلَّهِ، سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَٰذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ، وَإِنَّا إِلَىٰ رَبِّنَا لَمُنْقَلِبُونَ، الْحَمْدُ لِلَّهِ، الْحَمْدُ لِلَّهِ، الْحَمْدُ لِلَّهِ، اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، سُبْحَانَكَ اللَّهُمَّ إِنِّي ظَلَمْتُ نَفْسِي فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ

- С именем Аллаха. Хвала Аллаху. Пречист Тот, Кто подчинил нам это, ведь сами мы не смогли бы этого сделать, и, поистине, мы вернёмся к нашему Господу. Хвала Аллаху (3 раза). Аллах велик (3 раза). Пречист Ты, о Аллах! Поистине, я поступил несправедливо по отношению к самому себе, прости же меня, ибо никто не прощает грехов, кроме Тебя.  
  *In the name of Allah. Praise be to Allah. Glory be to Him who has subjected this to us, and we could never have done it by ourselves, and to our Lord we will surely return. Praise be to Allah (3 times). Allah is the Greatest (3 times). Glory be to You, O Allah; I have wronged myself, so forgive me, for none forgives sins but You.*  
  🇦🇿 Allahın adı ilə. Həmd Allaha məxsusdur. Bunu bizə ram edən Allah pakdır, yoxsa bizim buna gücümüz çatmazdı. Həqiqətən, biz Rəbbimizə qayıdacağıq. Həmd Allaha məxsusdur (3 dəfə). Allah ən böyükdür (3 dəfə). Allahım, Sən paksan! Mən özümə zülm etdim, məni bağışla, çünki günahları Səndən başqa bağışlayan yoxdur.  
  🇹🇷 Allah'ın adıyla. Hamd Allah'a mahsustur. Bunu bizim hizmetimize veren Allah ne yücedir; yoksa bizim buna gücümüz yetmezdi. Şüphesiz biz Rabbimize döneceğiz. Hamd Allah'a mahsustur (3 kez). Allah en büyüktür (3 kez). Allah'ım, Sen münezzehsin! Ben kendime zulmettim, beni bağışla; çünkü günahları Senden başka bağışlayan yoktur.
- Это сказал Али, садясь верхом, а потом засмеялся и сказал, что так делал Пророк ﷺ, который сказал: «Поистине, твой Господь удивляется Своему рабу, когда тот говорит: „Прости мне мои грехи“, — зная, что никто, кроме Него, не прощает грехов». Аят — аз-Зухруф 43:13–14.  
  *Said by Ali when he mounted his riding animal; then he laughed and said the Prophet ﷺ had done the same, and said: “Your Lord marvels at His servant when he says ‘forgive me my sins’, knowing that none forgives sins but Him.” The verse is az-Zukhruf 43:13–14.*  
  🇦🇿 Bunu Əli minik heyvanına minəndə dedi, sonra güldü və Peyğəmbərin ﷺ də belə etdiyini və belə buyurduğunu söylədi: «Bəndə „Günahlarımı bağışla“ deyəndə, günahları Ondan başqa heç kəsin bağışlamadığını bildiyi üçün Rəbbin ona təəccüblənir». Ayə: Zuxruf 43:13–14.  
  🇹🇷 Ali bineğine binerken bunu söyledi; sonra güldü ve Peygamber'in ﷺ de böyle yapıp şöyle buyurduğunu anlattı: “Rabbin, kulu ‘Günahlarımı bağışla’ dediğinde, günahları O'ndan başkasının bağışlamadığını bildiği için ona hayret eder.” Ayet: Zuhruf 43:13–14.  
  **Абу Дауд, 2602; ат-Тирмизи, 3446; достоверный (аль-Албани)** · Abu Dawud 2602, at-Tirmidhi 3446; sahih (al-Albani) · Əbu Davud, 2602; Tirmizi, 3446; səhih (Albani) · Ebu Davud, 2602; Tirmizi, 3446; sahih (Elbani)

## 4. Before sleep

Ayat al-Kursi and the three Quls use the same Arabic and translations as the morning/evening adhkar (`Adhkar.kt`).

### Ayat al-Kursi — ×1

- «Когда ляжешь в постель, прочитай „Аят аль-Курси“: Аллах приставит к тебе хранителя, и шайтан не приблизится к тебе до утра».  
  *“When you go to bed, recite Ayat al-Kursi: a guardian from Allah will stay with you, and no devil will come near you until morning.”*  
  🇦🇿 «Yatağa girəndə Ayətəl-Kürsünü oxu: Allah tərəfindən bir qoruyucu səninlə olar və səhərə qədər şeytan sənə yaxınlaşmaz».  
  🇹🇷 “Yatağına girdiğinde Ayetel Kürsi'yi oku; Allah tarafından bir koruyucu seninle olur ve sabaha kadar şeytan sana yaklaşmaz.”  
  **аль-Бухари, 5010** · al-Bukhari 5010 · Buxari, 5010 · Buhari, 5010

### Amanar-rasulu bima unzila ilayhi mir-rabbihi wal-mu'minun.… — ×1

*Amanar-rasulu bima unzila ilayhi mir-rabbihi wal-mu'minun. Kullun amana billahi wa mala'ikatihi wa kutubihi wa rusulih, la nufarriqu bayna ahadim-mir-rusulih. Wa qalu sami'na wa ata'na, ghufranaka rabbana wa ilaykal-masir. La yukallifullahu nafsan illa wus'aha, laha ma kasabat wa 'alayha maktasabat. Rabbana la tu'akhidhna in nasina aw akhta'na. Rabbana wa la tahmil 'alayna isran kama hamaltahu 'alal-ladhina min qablina. Rabbana wa la tuhammilna ma la taqata lana bih. Wa'fu 'anna, waghfir lana, warhamna. Anta mawlana fansurna 'alal-qawmil-kafirin.*

> آمَنَ الرَّسُولُ بِمَا أُنْزِلَ إِلَيْهِ مِنْ رَبِّهِ وَالْمُؤْمِنُونَ ۚ كُلٌّ آمَنَ بِاللَّهِ وَمَلَائِكَتِهِ وَكُتُبِهِ وَرُسُلِهِ لَا نُفَرِّقُ بَيْنَ أَحَدٍ مِنْ رُسُلِهِ ۚ وَقَالُوا سَمِعْنَا وَأَطَعْنَا ۖ غُفْرَانَكَ رَبَّنَا وَإِلَيْكَ الْمَصِيرُ ۝ لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا ۚ لَهَا مَا كَسَبَتْ وَعَلَيْهَا مَا اكْتَسَبَتْ ۗ رَبَّنَا لَا تُؤَاخِذْنَا إِنْ نَسِينَا أَوْ أَخْطَأْنَا ۚ رَبَّنَا وَلَا تَحْمِلْ عَلَيْنَا إِصْرًا كَمَا حَمَلْتَهُ عَلَى الَّذِينَ مِنْ قَبْلِنَا ۚ رَبَّنَا وَلَا تُحَمِّلْنَا مَا لَا طَاقَةَ لَنَا بِهِ ۖ وَاعْفُ عَنَّا وَاغْفِرْ لَنَا وَارْحَمْنَا ۚ أَنْتَ مَوْلَانَا فَانْصُرْنَا عَلَى الْقَوْمِ الْكَافِرِينَ

- Посланник и верующие уверовали в то, что ниспослано ему от Господа. Все они уверовали в Аллаха, Его ангелов, Его Писания и Его посланников. Они говорят: «Мы не делаем различий между Его посланниками». Они говорят: «Слушаем и повинуемся! Прощения Твоего просим, Господь наш, и к Тебе предстоит прибытие». Аллах не возлагает на человека сверх его возможностей. Ему достанется то, что он приобрёл, и против него будет то, что он приобрёл. «Господь наш! Не наказывай нас, если мы забыли или ошиблись. Господь наш! Не возлагай на нас бремя, которое Ты возложил на наших предшественников. Господь наш! Не обременяй нас тем, что нам не по силам. Будь снисходителен к нам! Прости нас и помилуй! Ты — наш Покровитель. Помоги же нам одержать верх над неверующими людьми». (Аль-Бакара 2:285–286)  
  *The Messenger has believed in what was revealed to him from his Lord, and so have the believers. All of them have believed in Allah, His angels, His books and His messengers: “We make no distinction between any of His messengers.” And they say: “We hear and we obey. Your forgiveness, our Lord, and to You is the final return.” Allah does not burden a soul beyond what it can bear. It gets the good it has earned, and bears the evil it has earned. “Our Lord, do not take us to task if we forget or make a mistake. Our Lord, do not place on us a burden like the one You placed on those before us. Our Lord, do not burden us with what we cannot bear. Pardon us, forgive us and have mercy on us. You are our Protector, so help us against the disbelieving people.” (Al-Baqarah 2:285–286)*  
  🇦🇿 Peyğəmbər Rəbbi tərəfindən ona nazil edilənə inanmış və möminlər də iman gətirmişlər. Onların hamısı Allaha, Onun mələklərinə, kitablarına və peyğəmbərlərinə iman gətirərək dedilər: «Biz Onun peyğəmbərləri arasında fərq qoymuruq. Eşitdik və itaət etdik. Ey Rəbbimiz, bizi bağışla, Sənin hüzuruna qayıdacağıq!» Allah hər kəsi yalnız qüvvəsi yetdiyi qədər yükləyər. Hər kəsin qazandığı yaxşı əməl də, pis əməl də özünə aiddir. «Ey Rəbbimiz, unutduqda və ya yanıldıqda bizi cəzalandırma! Ey Rəbbimiz, bizdən əvvəlkiləri yüklədiyin kimi, bizi ağır yükləmə! Ey Rəbbimiz, gücümüz çatmayan şeyi bizə yükləyib daşıtdırma! Bizi əfv edib bağışla, bizə rəhm et! Sən bizim ixtiyar sahibimizsən. Kafirlərə qələbə çalmaqda bizə kömək et!» (Bəqərə 2:285–286)  
  🇹🇷 Peygamber ve inananlar, ona Rabb'inden indirilene inandı. Hepsi Allah'a, meleklerine, kitaplarına, peygamberlerine inandı. “Peygamberleri arasından hiçbirini ayırdetmeyiz, işittik, itaat ettik, Rabbimiz! Affını dileriz, dönüş Sanadır” dediler. Allah kişiye ancak gücünün yeteceği kadar yükler; kazandığı iyilik lehine, ettiği kötülük de aleyhinedir. “Rabbimiz! Eğer unutacak veya yanılacak olursak bizi sorumlu tutma. Rabbimiz! Bizden öncekilere yüklediğin gibi, bize de ağır yük yükleme. Rabbimiz! Bize gücümüzün yetmeyeceği şeyi taşıtma, bizi affet, bizi bağışla, bize acı. Sen Mevlamızsın, kafirlere karşı bize yardım et.” (Bakara 2:285–286)
- «Тому, кто прочтёт ночью два последних аята суры „аль-Бакара“, их будет достаточно».  
  *“Whoever recites the last two verses of Surat al-Baqarah at night, they will suffice him.”*  
  🇦🇿 «Kim gecə Bəqərə surəsinin son iki ayəsini oxusa, bu ona kifayət edər».  
  🇹🇷 “Kim geceleyin Bakara suresinin son iki ayetini okursa, bu ona yeter.”  
  **аль-Бухари, 5009; Муслим, 807** · al-Bukhari 5009, Muslim 807 · Buxari, 5009; Müslim, 807 · Buhari, 5009; Müslim, 807

### Qul huwallahu ahad… · Qul a'udhu bi-rabbil-falaq… · Qul… — ×3

*Qul huwallahu ahad… · Qul a'udhu bi-rabbil-falaq… · Qul a'udhu bi-rabbin-nas…*

- Сложи ладони, слегка подуй в них и прочитай суры «Аль-Ихлас», «Аль-Фаляк» и «Ан-Нас». Затем оботри ладонями тело, сколько сможешь, начиная с головы и лица. Сделай так три раза.  
  *Cup your hands, blow into them lightly and recite Al-Ikhlas, Al-Falaq and An-Nas. Then wipe your hands over as much of your body as you can, starting with your head and face. Do this three times.*  
  🇦🇿 Ovuclarını birləşdir, onlara yüngülcə üfür və İxlas, Fələq və Nas surələrini oxu. Sonra başından və üzündən başlayaraq əllərini bədənində çata bildiyin yerlərə çək. Bunu üç dəfə et.  
  🇹🇷 Avuçlarını birleştir, içine hafifçe üfle ve İhlas, Felak ve Nas surelerini oku. Sonra başından ve yüzünden başlayarak ellerini vücudunun yetişebildiğin yerlerine sür. Bunu üç kez yap.
- Так Пророк ﷺ делал каждую ночь, ложась в постель.  
  *What the Prophet ﷺ did every night when he went to bed.*  
  🇦🇿 Peyğəmbər ﷺ hər gecə yatağa girəndə belə edərdi.  
  🇹🇷 Peygamber ﷺ her gece yatağına girdiğinde böyle yapardı.  
  **аль-Бухари, 5017** · al-Bukhari 5017 · Buxari, 5017 · Buhari, 5017

### SubhanAllah — ×33

> سُبْحَانَ اللَّهِ

- Пречист Аллах  
  *Glory be to Allah*  
  🇦🇿 Allah hər cür nöqsandan pakdır  
  🇹🇷 Allah her türlü eksiklikten münezzehtir
- Пророк ﷺ научил Али и Фатиму: когда ляжете в постель, скажите „Субхана-Ллах“ 33 раза, „аль-хамду ли-Ллях“ 33 раза и „Аллаху акбар“ 34 раза — «это лучше для вас, чем слуга».  
  *The Prophet ﷺ taught Ali and Fatimah: when you go to bed, say SubhanAllah 33 times, Alhamdulillah 33 times and Allahu akbar 34 times — “that is better for you than a servant.”*  
  🇦🇿 Peyğəmbər ﷺ Əli ilə Fatiməyə öyrətdi: yatağa girəndə 33 dəfə „Sübhanallah“, 33 dəfə „Əlhəmdulillah“ və 34 dəfə „Allahu əkbər“ deyin — «bu sizin üçün xidmətçidən daha xeyirlidir».  
  🇹🇷 Peygamber ﷺ Ali ile Fatıma'ya şunu öğretti: yatağınıza girdiğinizde 33 kez Sübhanallah, 33 kez Elhamdülillah ve 34 kez Allahu ekber deyin — “bu sizin için bir hizmetçiden daha hayırlıdır.”  
  **аль-Бухари, 6318; Муслим, 2727** · al-Bukhari 6318, Muslim 2727 · Buxari, 6318; Müslim, 2727 · Buhari, 6318; Müslim, 2727

### Alhamdulillah — ×33

> الْحَمْدُ لِلَّهِ

- Хвала Аллаху  
  *All praise is due to Allah*  
  🇦🇿 Həmd Allaha məxsusdur  
  🇹🇷 Hamd Allah'a mahsustur
- Пророк ﷺ научил Али и Фатиму: когда ляжете в постель, скажите „Субхана-Ллах“ 33 раза, „аль-хамду ли-Ллях“ 33 раза и „Аллаху акбар“ 34 раза — «это лучше для вас, чем слуга».  
  *The Prophet ﷺ taught Ali and Fatimah: when you go to bed, say SubhanAllah 33 times, Alhamdulillah 33 times and Allahu akbar 34 times — “that is better for you than a servant.”*  
  🇦🇿 Peyğəmbər ﷺ Əli ilə Fatiməyə öyrətdi: yatağa girəndə 33 dəfə „Sübhanallah“, 33 dəfə „Əlhəmdulillah“ və 34 dəfə „Allahu əkbər“ deyin — «bu sizin üçün xidmətçidən daha xeyirlidir».  
  🇹🇷 Peygamber ﷺ Ali ile Fatıma'ya şunu öğretti: yatağınıza girdiğinizde 33 kez Sübhanallah, 33 kez Elhamdülillah ve 34 kez Allahu ekber deyin — “bu sizin için bir hizmetçiden daha hayırlıdır.”  
  **аль-Бухари, 6318; Муслим, 2727** · al-Bukhari 6318, Muslim 2727 · Buxari, 6318; Müslim, 2727 · Buhari, 6318; Müslim, 2727

### Allahu akbar — ×34

> اللَّهُ أَكْبَرُ

- Аллах велик  
  *Allah is the Greatest*  
  🇦🇿 Allah ən böyükdür  
  🇹🇷 Allah en büyüktür
- Пророк ﷺ научил Али и Фатиму: когда ляжете в постель, скажите „Субхана-Ллах“ 33 раза, „аль-хамду ли-Ллях“ 33 раза и „Аллаху акбар“ 34 раза — «это лучше для вас, чем слуга».  
  *The Prophet ﷺ taught Ali and Fatimah: when you go to bed, say SubhanAllah 33 times, Alhamdulillah 33 times and Allahu akbar 34 times — “that is better for you than a servant.”*  
  🇦🇿 Peyğəmbər ﷺ Əli ilə Fatiməyə öyrətdi: yatağa girəndə 33 dəfə „Sübhanallah“, 33 dəfə „Əlhəmdulillah“ və 34 dəfə „Allahu əkbər“ deyin — «bu sizin üçün xidmətçidən daha xeyirlidir».  
  🇹🇷 Peygamber ﷺ Ali ile Fatıma'ya şunu öğretti: yatağınıza girdiğinizde 33 kez Sübhanallah, 33 kez Elhamdülillah ve 34 kez Allahu ekber deyin — “bu sizin için bir hizmetçiden daha hayırlıdır.”  
  **аль-Бухари, 6318; Муслим, 2727** · al-Bukhari 6318, Muslim 2727 · Buxari, 6318; Müslim, 2727 · Buhari, 6318; Müslim, 2727

### Bismika Allahumma amutu wa ahya — ×1

> بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا

- С Твоим именем, о Аллах, я умираю и оживаю.  
  *In Your name, O Allah, I die and I live.*  
  🇦🇿 Allahım, Sənin adınla ölür və dirilirəm.  
  🇹🇷 Allah'ım, Senin adınla ölür ve dirilirim.
- Так говорил Пророк ﷺ, когда ложился спать.  
  *What the Prophet ﷺ said when he lay down to sleep.*  
  🇦🇿 Peyğəmbər ﷺ yatmaq üçün uzananda belə deyərdi.  
  🇹🇷 Peygamber ﷺ uyumak için uzandığında böyle derdi.  
  **аль-Бухари, 6312, 6324** · al-Bukhari 6312, 6324 · Buxari, 6312, 6324 · Buhari, 6312, 6324

## 5. Islamic calendar

Hijri dates are calculated with the Umm al-Qura calendar (ICU on both phone and Mac) and can be moved −2…+2 days in Settings to match local moon sighting.

### Zikr shown on special days

#### Allahu akbar, Allahu akbar, la ilaha illallah, wallahu…

> اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، لَا إِلَٰهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، وَلِلَّهِ الْحَمْدُ

- Аллах велик, Аллах велик, нет божества, кроме Аллаха; Аллах велик, Аллах велик, и хвала Аллаху.  
  *Allah is the Greatest, Allah is the Greatest, there is no god but Allah; Allah is the Greatest, Allah is the Greatest, and all praise is for Allah.*  
  🇦🇿 Allah ən böyükdür, Allah ən böyükdür, Allahdan başqa ilah yoxdur; Allah ən böyükdür, Allah ən böyükdür və həmd Allaha məxsusdur.  
  🇹🇷 Allah en büyüktür, Allah en büyüktür, Allah'tan başka ilah yoktur; Allah en büyüktür, Allah en büyüktür ve hamd Allah'a mahsustur.
- Такбир Ибн Мас‘уда. В десять дней зуль-хиджа Ибн Умар и Абу Хурайра выходили на рынок, произнося такбир, и люди произносили такбир вслед за ними.  
  *The takbir of Ibn Mas'ud. In the ten days of Dhul Hijjah, Ibn Umar and Abu Hurayrah would go out to the market saying takbir, and the people said takbir with them.*  
  🇦🇿 İbn Məsudun təkbiri. Zilhiccənin ilk on günündə İbn Ömər və Əbu Hureyrə təkbir deyərək bazara çıxar, camaat da onlarla birlikdə təkbir deyərdi.  
  🇹🇷 İbn Mes'ud'un tekbiri. Zilhicce'nin ilk on gününde İbn Ömer ve Ebu Hureyre tekbir getirerek çarşıya çıkar, insanlar da onlarla birlikte tekbir getirirdi.  
  **Ибн Аби Шейба, иснад достоверный (аль-Албани, «Ирва аль-галиль», 3/125); аль-Бухари, «Книга двух праздников», перед 969** · Ibn Abi Shaybah, chain sahih (al-Albani, Irwa' al-Ghalil 3/125); al-Bukhari, Book of the Two Eids, before 969 · İbn Əbi Şeybə, sənədi səhih (Albani, «İrvaul-Ğəlil», 3/125); Buxari, «İki bayram kitabı», 969-dan əvvəl · İbn Ebi Şeybe, senedi sahih (Elbani, İrvâü'l-Ğalîl, 3/125); Buhari, İki Bayram Kitabı, 969'dan önce

#### La ilaha illallahu wahdahu la sharika lah, lahul-mulku wa…

> لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ

- Нет божества, кроме одного лишь Аллаха, у Которого нет сотоварища. Ему принадлежит владычество, Ему хвала, и Он всё может.  
  *There is no god but Allah alone, with no partner. His is the dominion and His is the praise, and He has power over all things.*  
  🇦🇿 Allahdan başqa ilah yoxdur; O təkdir, şəriki yoxdur. Mülk Onundur, həmd Ona məxsusdur və O, hər şeyə qadirdir.  
  🇹🇷 Allah'tan başka ilah yoktur; O tektir, ortağı yoktur. Mülk O'nundur, hamd O'na mahsustur ve O her şeye kadirdir.
- «Лучшая мольба — мольба в день Арафа, и лучшее из того, что говорил я и пророки до меня: „Ля иляха илля-Ллаху вахдаху ля шарика лях…“».  
  *“The best supplication is the supplication of the day of Arafah, and the best thing that I and the prophets before me have said is: La ilaha illallahu wahdahu la sharika lah…”*  
  🇦🇿 «Duaların ən xeyirlisi Ərəfə günü edilən duadır. Mənim və məndən əvvəlki peyğəmbərlərin dediyi sözlərin ən xeyirlisi isə budur: „La ilahə illallahu vəhdəhu la şərikə ləh…“».  
  🇹🇷 “Duaların en hayırlısı Arefe günü yapılan duadır. Benim ve benden önceki peygamberlerin söylediği sözlerin en hayırlısı da şudur: La ilahe illallahu vahdehu la şerike leh…”  
  **ат-Тирмизи, 3585; хасан (аль-Албани)** · at-Tirmidhi 3585; hasan (al-Albani) · Tirmizi, 3585; həsən (Albani) · Tirmizi, 3585; hasen (Elbani)

#### Allahumma innaka 'afuwwun tuhibbul-'afwa fa'fu 'anni

> اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي

- О Аллах, поистине, Ты — Прощающий, любишь прощать, так прости же меня.  
  *O Allah, You are Pardoning and You love to pardon, so pardon me.*  
  🇦🇿 Allahım! Sən əfv edənsən, əfv etməyi sevirsən, məni də əfv et.  
  🇹🇷 Allah'ım! Sen affedicisin, affetmeyi seversin; beni de affet.
- Аиша спросила, что говорить, если она узнает, какая ночь — Ночь предопределения, и Пророк ﷺ научил её этим словам.  
  *Aishah asked what to say if she knew which night is Laylat al-Qadr, and the Prophet ﷺ taught her this.*  
  🇦🇿 Aişə Qədr gecəsinin hansı gecə olduğunu bilsə, nə deməli olduğunu soruşdu və Peyğəmbər ﷺ ona bu sözləri öyrətdi.  
  🇹🇷 Aişe, Kadir Gecesi'nin hangi gece olduğunu bilirse ne söylemesi gerektiğini sordu; Peygamber ﷺ de ona bunu öğretti.  
  **ат-Тирмизи, 3513; Ибн Маджа, 3850; достоверный (аль-Албани)** · at-Tirmidhi 3513, Ibn Majah 3850; sahih (al-Albani) · Tirmizi, 3513; İbn Macə, 3850; səhih (Albani) · Tirmizi, 3513; İbn Mace, 3850; sahih (Elbani)

When: takbir on 1–13 Dhul Hijjah and on Eid al-Fitr; on 9 Dhul Hijjah the Arafah dua or takbir; the 'afw dua from 21 Ramadan. About half of reminders on those days.

### Special days

A fasting reminder comes the evening before days marked *fast* (Mondays and Thursdays only if turned on; for the white days and the six of Shawwal only before the first day). No fasting reminder for a day on which fasting is not allowed.

#### День Арафа — Day of Arafah — Ərəfə günü — Arefe günü (fast)

`d.month == 12 && d.day == 9`

- Пост в этот день искупает грехи прошлого и будущего года (для тех, кто не в хадже). Лучшая мольба — в этот день.  
  *Fasting it expiates the sins of the past year and the coming year (for those not on Hajj). The best dua is on this day.*  
  🇦🇿 Bu günün orucu keçən və gələn ilin günahlarına kəffarə olur (həcdə olmayanlar üçün). Ən xeyirli dua bu gün edilən duadır.  
  🇹🇷 Bu günün orucu geçmiş ve gelecek yılın günahlarına kefaret olur (hacda olmayanlar için). En hayırlı dua bu gün yapılandır.  
  **Муслим, 1162; ат-Тирмизи, 3585, хасан (аль-Албани)** · Muslim 1162; at-Tirmidhi 3585, hasan (al-Albani) · Müslim, 1162; Tirmizi, 3585, həsən (Albani) · Müslim, 1162; Tirmizi, 3585, hasen (Elbani)

#### Курбан-байрам — Eid al-Adha — Qurban bayramı — Kurban Bayramı (noFasting)

`d.month == 12 && d.day == 10`

- Такбир, праздничная молитва и жертвоприношение. В день праздника не постятся.  
  *Takbir, the Eid prayer and the sacrifice. No fasting on the day of Eid.*  
  🇦🇿 Təkbir, bayram namazı və qurban. Bayram günü oruc tutulmur.  
  🇹🇷 Tekbir, bayram namazı ve kurban. Bayram günü oruç tutulmaz.  
  **аль-Бухари, 1990; Муслим, 1137** · al-Bukhari 1990, Muslim 1137 · Buxari, 1990; Müslim, 1137 · Buhari, 1990; Müslim, 1137

#### Дни ташрика — Days of tashriq — Təşriq günləri — Teşrik günleri (noFasting)

`d.month == 12 && d.day in 11..13`

- «Дни еды, питья и поминания Аллаха». Такбир продолжается; поститься нельзя.  
  *“Days of eating, drinking and remembering Allah.” Takbir continues; no fasting.*  
  🇦🇿 «Yemək, içmək və Allahı zikr etmək günləridir». Təkbir davam edir; oruc tutulmur.  
  🇹🇷 “Yeme, içme ve Allah'ı anma günleridir.” Tekbir devam eder; oruç tutulmaz.  
  **Муслим, 1141** · Muslim 1141 · Müslim, 1141 · Müslim, 1141

#### Десять дней зуль-хиджа — The ten days of Dhul Hijjah — Zilhiccənin ilk on günü — Zilhicce'nin ilk on günü

`d.month == 12 && d.day in 1..8`

- Нет дней, в которые благие дела были бы лучше, чем в эти. Чаще произноси такбир.  
  *No days are better for good deeds than these. Say takbir often.*  
  🇦🇿 Saleh əməl üçün bu günlərdən daha xeyirli günlər yoxdur. Tez-tez təkbir de.  
  🇹🇷 Salih amel için bu günlerden daha hayırlı günler yoktur. Sık sık tekbir getir.  
  **аль-Бухари, 969, и глава перед ним** · al-Bukhari 969 and the chapter before it · Buxari, 969, və ondan əvvəlki fəsil · Buhari, 969, ve ondan önceki bab

#### Ураза-байрам — Eid al-Fitr — Ramazan bayramı — Ramazan Bayramı (noFasting)

`d.month == 10 && d.day == 1`

- Такбир и праздничная молитва. В день праздника не постятся.  
  *Takbir and the Eid prayer. No fasting on the day of Eid.*  
  🇦🇿 Təkbir və bayram namazı. Bayram günü oruc tutulmur.  
  🇹🇷 Tekbir ve bayram namazı. Bayram günü oruç tutulmaz.  
  **Аль-Бакара 2:185; аль-Бухари, 1990; Муслим, 1137** · Al-Baqarah 2:185; al-Bukhari 1990, Muslim 1137 · Bəqərə 2:185; Buxari, 1990; Müslim, 1137 · Bakara 2:185; Buhari, 1990; Müslim, 1137

#### Последние десять ночей Рамадана — The last ten nights of Ramadan — Ramazanın son on gecəsi — Ramazan'ın son on gecesi

`d.month == 9 && d.day >= 21`

- Ищите Ночь предопределения в нечётные ночи последней десятки. Она лучше тысячи месяцев.  
  *Seek Laylat al-Qadr in the odd nights of the last ten. It is better than a thousand months.*  
  🇦🇿 Qədr gecəsini son on gecənin tək gecələrində axtarın. O, min aydan xeyirlidir.  
  🇹🇷 Kadir Gecesi'ni son on gecenin tek gecelerinde arayın. O, bin aydan hayırlıdır.  
  **аль-Бухари, 2017; Аль-Кадр 97:3** · al-Bukhari 2017; Al-Qadr 97:3 · Buxari, 2017; Qədr 97:3 · Buhari, 2017; Kadir 97:3

#### Рамадан — Ramadan — Ramazan — Ramazan

`d.month == 9`

- Месяц, в который был ниспослан Коран. «Тому, кто постился в Рамадан с верой и надеждой на награду, простятся прежние грехи».  
  *The month in which the Qur'an was revealed. “Whoever fasts Ramadan out of faith and hoping for reward, his past sins are forgiven.”*  
  🇦🇿 Quranın nazil edildiyi ay. «Kim iman edərək və savabını Allahdan umaraq Ramazan orucunu tutsa, keçmiş günahları bağışlanar».  
  🇹🇷 Kur'an'ın indirildiği ay. “Kim inanarak ve sevabını Allah'tan umarak Ramazan orucunu tutarsa, geçmiş günahları bağışlanır.”  
  **Аль-Бакара 2:185; аль-Бухари, 38; Муслим, 760** · Al-Baqarah 2:185; al-Bukhari 38, Muslim 760 · Bəqərə 2:185; Buxari, 38; Müslim, 760 · Bakara 2:185; Buhari, 38; Müslim, 760

#### Тасу‘а (9 мухаррама) — Tasu'a (9 Muharram) — Tasua (9 Məhərrəm) — Tasua (9 Muharrem) (fast)

`d.month == 1 && d.day == 9`

- Пророк ﷺ собирался поститься девятого числа вместе с Ашурой.  
  *The Prophet ﷺ intended to fast the ninth together with Ashura.*  
  🇦🇿 Peyğəmbər ﷺ Aşura ilə birlikdə doqquzuncu günü də oruc tutmağa niyyət etmişdi.  
  🇹🇷 Peygamber ﷺ Aşure ile birlikte dokuzuncu günü de oruç tutmaya niyet etmişti.  
  **Муслим, 1134** · Muslim 1134 · Müslim, 1134 · Müslim, 1134

#### Ашура (10 мухаррама) — Ashura (10 Muharram) — Aşura (10 Məhərrəm) — Aşure (10 Muharrem) (fast)

`d.month == 1 && d.day == 10`

- Пост в этот день искупает грехи прошлого года.  
  *Fasting it expiates the sins of the past year.*  
  🇦🇿 Bu günün orucu keçən ilin günahlarına kəffarə olur.  
  🇹🇷 Bu günün orucu geçmiş yılın günahlarına kefaret olur.  
  **Муслим, 1162** · Muslim 1162 · Müslim, 1162 · Müslim, 1162

#### Шесть дней шавваля — Six days of Shawwal — Şəvvalın altı günü — Şevval'in altı günü (fast)

`d.month == 10 && d.day >= 2`

- «Кто постился в Рамадан, а затем добавил к нему шесть дней шавваля, тот словно постился весь год».  
  *“Whoever fasts Ramadan and follows it with six days of Shawwal, it is as if he fasted the whole year.”*  
  🇦🇿 «Kim Ramazan orucunu tutub, ardınca Şəvvaldan altı gün də oruc tutsa, sanki bütün ili oruc tutmuş olar».  
  🇹🇷 “Kim Ramazan orucunu tutar, ardından Şevval'den altı gün daha oruç tutarsa, bütün yılı oruçlu geçirmiş gibi olur.”  
  **Муслим, 1164** · Muslim 1164 · Müslim, 1164 · Müslim, 1164

#### Мухаррам — месяц Аллаха — Muharram, the month of Allah — Məhərrəm — Allahın ayı — Muharrem, Allah'ın ayı

`d.month == 1`

- «Лучший пост после Рамадана — в месяц Аллаха мухаррам».  
  *“The best fasting after Ramadan is in Allah's month, Muharram.”*  
  🇦🇿 «Ramazandan sonra ən fəzilətli oruc Allahın ayı Məhərrəmdə tutulan orucdur».  
  🇹🇷 “Ramazan'dan sonra en faziletli oruç, Allah'ın ayı Muharrem'de tutulan oruçtur.”  
  **Муслим, 1163** · Muslim 1163 · Müslim, 1163 · Müslim, 1163

#### Белые дни — The white days — Ağ günlər — Beyaz günler (fast)

`d.day in 13..15 && d.month != 9 && d.month != 12`

- Пост трёх дней каждого месяца подобен посту весь год; Пророк ﷺ назвал 13-е, 14-е и 15-е числа.  
  *Fasting three days every month is like fasting all year; the Prophet ﷺ named the 13th, 14th and 15th.*  
  🇦🇿 Hər ay üç gün oruc tutmaq bütün ili oruc tutmaq kimidir; Peyğəmbər ﷺ ayın 13, 14 və 15-ci günlərini göstərdi.  
  🇹🇷 Her ay üç gün oruç tutmak, bütün yılı oruçlu geçirmek gibidir; Peygamber ﷺ ayın 13, 14 ve 15. günlerini belirtti.  
  **аль-Бухари, 1981; Муслим, 721; ат-Тирмизи, 761, хасан (аль-Албани)** · al-Bukhari 1981, Muslim 721; at-Tirmidhi 761, hasan (al-Albani) · Buxari, 1981; Müslim, 721; Tirmizi, 761, həsən (Albani) · Buhari, 1981; Müslim, 721; Tirmizi, 761, hasen (Elbani)

#### Понедельник и четверг — Monday and Thursday — Bazar ertəsi və cümə axşamı — Pazartesi ve perşembe (fast, weekly)

`(w == MONDAY || w == THURSDAY) && d.month != 9`

- «Деяния представляются в понедельник и четверг, и я люблю, чтобы мои деяния представлялись, когда я пощусь».  
  *“Deeds are presented on Monday and Thursday, and I love that my deeds are presented while I am fasting.”*  
  🇦🇿 «Əməllər bazar ertəsi və cümə axşamı təqdim olunur, mən də əməllərimin oruclu olduğum halda təqdim olunmasını sevirəm».  
  🇹🇷 “Ameller pazartesi ve perşembe günleri arz olunur. Ben de amelimin oruçlu iken arz olunmasını severim.”  
  **ат-Тирмизи, 747; достоверный (аль-Албани)** · at-Tirmidhi 747; sahih (al-Albani) · Tirmizi, 747; səhih (Albani) · Tirmizi, 747; sahih (Elbani)

#### Пятница — Friday — Cümə — Cuma (weekly)

`w == FRIDAY`

- Почаще благословляй Пророка ﷺ и прочитай суру «Аль-Кахф».  
  *Send many blessings upon the Prophet ﷺ, and read Surat al-Kahf.*  
  🇦🇿 Peyğəmbərə ﷺ çoxlu salavat göndər və Kəhf surəsini oxu.  
  🇹🇷 Peygamber'e ﷺ çokça salavat getir ve Kehf suresini oku.  
  **Абу Дауд, 1047; аль-Хаким — оба достоверны (аль-Албани, «Сахих аль-джами‘», 6470)** · Abu Dawud 1047; al-Hakim — both sahih (al-Albani, Sahih al-Jami' 6470) · Əbu Davud, 1047; Hakim — hər ikisi səhih (Albani, «Səhihul-Cami», 6470) · Ebu Davud, 1047; Hâkim — ikisi de sahih (Elbani, Sahîhu'l-Câmi', 6470)

## 6. Times for dua

Shown in My duas and in the reminder for each time (Settings → Times for dua). The times come from the prayer times: the night from Maghrib to Fajr (its last third ends at Fajr), the hour before Maghrib on Fridays, and from each adhan until the iqamah (counted as 20 minutes).

### The last third of the night

- «Каждую ночь, когда остаётся последняя треть ночи, наш Господь, благословен Он и превознесён, спускается к ближнему небу и говорит: „Кто взывает ко Мне, чтобы Я ответил ему? Кто просит Меня, чтобы Я дал ему? Кто просит у Меня прощения, чтобы Я простил его?“»  
  *“Our Lord, blessed and exalted is He, descends every night to the lowest heaven when the last third of the night remains, and says: Who is calling upon Me, that I may answer him? Who is asking of Me, that I may give him? Who is seeking My forgiveness, that I may forgive him?”*  
  🇦🇿 «Rəbbimiz — mübarək və uca olan — hər gecə, gecənin son üçdə biri qalanda dünya səmasına enir və buyurur: „Kim Mənə dua edir ki, ona cavab verim? Kim Məndən istəyir ki, ona verim? Kim Məndən bağışlanma diləyir ki, onu bağışlayım?“»  
  🇹🇷 “Tebareke ve Teâlâ olan Rabbimiz her gece, gecenin son üçte biri kaldığında dünya semasına iner ve şöyle buyurur: ‘Kim Bana dua eder ki duasını kabul edeyim? Kim Benden ister ki ona vereyim? Kim Benden bağışlanma diler ki onu bağışlayayım?’”  
  **аль-Бухари, 1145; Муслим, 758** · al-Bukhari 1145, Muslim 758 · Buxari, 1145; Müslim, 758 · Buhari, 1145; Müslim, 758

### The last hour of Friday

- «В пятницу есть час, когда любой мусульманин, попросивший Аллаха о чём-либо, непременно получит это, так ищите же его в последний час после ‘асра».  
  *“On Friday there is an hour in which no Muslim asks Allah for anything but He gives it to him; so seek it in the last hour after ‘Asr.”*  
  🇦🇿 «Cümə günü elə bir saat var ki, müsəlman o saatda Allahdan nə istəsə, Allah ona verər. Onu əsrdən sonrakı son saatda axtarın».  
  🇹🇷 “Cuma gününde bir saat vardır ki, Müslüman o saatte Allah'tan ne isterse Allah ona verir. Onu ikindiden sonraki son saatte arayın.”  
  **Абу Дауд, 1048; достоверный (аль-Албани). О самом часе: аль-Бухари, 935; Муслим, 852** · Abu Dawud 1048; sahih (al-Albani). The hour itself: al-Bukhari 935, Muslim 852 · Əbu Davud, 1048; səhih (Albani). Saatın özü haqqında: Buxari, 935; Müslim, 852 · Ebu Davud, 1048; sahih (Elbani). Saatin kendisi: Buhari, 935; Müslim, 852

### Between the adhan and the iqamah

- «Мольба, произнесённая между азаном и икамой, не отвергается».  
  *“A dua made between the adhan and the iqamah is not turned away.”*  
  🇦🇿 «Azanla iqamə arasında edilən dua rədd olunmur».  
  🇹🇷 “Ezan ile kamet arasında yapılan dua geri çevrilmez.”  
  **Абу Дауд, 521; ат-Тирмизи, 212; достоверный (аль-Албани)** · Abu Dawud 521, at-Tirmidhi 212; sahih (al-Albani) · Əbu Davud, 521; Tirmizi, 212; səhih (Albani) · Ebu Davud, 521; Tirmizi, 212; sahih (Elbani)

## 7. Duas to add to My duas

Offered under *From the Qur'an and sunnah* in My duas; + adds one to your list.

### Rabbana atina fid-dunya hasanatan wa fil-akhirati hasanatan…

*Rabbana atina fid-dunya hasanatan wa fil-akhirati hasanatan wa qina 'adhaban-nar*

> رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ

- Господь наш! Одари нас в этом мире добром и в Последней жизни добром, и защити нас от мучений в Огне.  
  *Our Lord, give us good in this world and good in the Hereafter, and protect us from the punishment of the Fire.*  
  🇦🇿 Ey Rəbbimiz, bizə dünyada da, axirətdə də gözəl nemətlər ver, bizi cəhənnəm əzabından qoru!  
  🇹🇷 Rabbimiz! Bize dünyada iyiyi, ahirette de iyiyi ver, bizi ateşin azabından koru.
- Мольба, которую Пророк ﷺ произносил чаще всего (Анас).  
  *The dua the Prophet ﷺ made most often (Anas).*  
  🇦🇿 Peyğəmbərin ﷺ ən çox etdiyi dua (Ənəs).  
  🇹🇷 Peygamber'in ﷺ en çok yaptığı dua (Enes).  
  **Аль-Бакара 2:201; аль-Бухари, 6389; Муслим, 2690** · Al-Baqarah 2:201; al-Bukhari 6389, Muslim 2690 · Bəqərə 2:201; Buxari, 6389; Müslim, 2690 · Bakara 2:201; Buhari, 6389; Müslim, 2690

### Rabbana dhalamna anfusana wa in lam taghfir lana wa…

*Rabbana dhalamna anfusana wa in lam taghfir lana wa tarhamna lanakunanna minal-khasirin*

> رَبَّنَا ظَلَمْنَا أَنْفُسَنَا وَإِنْ لَمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا لَنَكُونَنَّ مِنَ الْخَاسِرِينَ

- Господь наш! Мы поступили несправедливо по отношению к самим себе. Если Ты не простишь нас и не помилуешь, то мы непременно окажемся среди потерпевших убыток.  
  *Our Lord, we have wronged ourselves, and if You do not forgive us and have mercy on us, we will surely be among the losers.*  
  🇦🇿 Ey Rəbbimiz! Biz özümüzə zülm etdik. Əgər bizi bağışlamasan, rəhm etməsən, biz, şübhəsiz ki, ziyana uğrayanlardan olarıq!  
  🇹🇷 Rabbimiz! Kendimize yazık ettik; bizi bağışlamaz ve bize merhamet etmezsen biz kaybedenlerden oluruz.
- Мольба Адама и Хаввы.  
  *The dua of Adam and Hawwa.*  
  🇦🇿 Adəm ilə Həvvanın duası.  
  🇹🇷 Âdem ile Havva'nın duası.  
  **Аль-А'раф 7:23** · Al-A'raf 7:23 · Əraf 7:23 · A'raf 7:23

### Rabbana la tuzigh qulubana ba'da idh hadaytana wa hab lana…

*Rabbana la tuzigh qulubana ba'da idh hadaytana wa hab lana min ladunka rahmah, innaka antal-wahhab*

> رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِنْ لَدُنْكَ رَحْمَةً إِنَّكَ أَنْتَ الْوَهَّابُ

- Господь наш! Не уклоняй наши сердца после того, как Ты наставил нас на прямой путь, и даруй нам милость от Тебя, ведь Ты — Дарующий.  
  *Our Lord, do not let our hearts deviate after You have guided us, and grant us mercy from Yourself. Indeed, You are the Bestower.*  
  🇦🇿 Ey Rəbbimiz! Bizi doğru yola yönəltdikdən sonra ürəklərimizə şəkk-şübhə salma! Bizə Öz tərəfindən bir mərhəmət bəxş et, çünki Sən, həqiqətən, bəxş edənsən!  
  🇹🇷 Rabbimiz! Bizi doğru yola erdirdikten sonra kalblerimizi eğriltme, katından bize rahmet bağışla; şüphesiz Sen sonsuz bağışta bulunansın.
- Мольба утверждённых в знании.  
  *The dua of those firm in knowledge.*  
  🇦🇿 Elmdə dərin olanların duası.  
  🇹🇷 İlimde derinleşmiş olanların duası.  
  **Аль Имран 3:8** · Al 'Imran 3:8 · Ali-İmran 3:8 · Âl-i İmran 3:8

### Rabbi zidni 'ilma

> رَبِّ زِدْنِي عِلْمًا

- Господи! Приумножь мои знания.  
  *My Lord, increase me in knowledge.*  
  🇦🇿 Ey Rəbbim! Mənim elmimi artır!  
  🇹🇷 Rabbim! İlmimi artır.
- Аллах повелел Своему Пророку ﷺ просить об этом.  
  *Allah told His Prophet ﷺ to ask for this.*  
  🇦🇿 Allah Öz Peyğəmbərinə ﷺ bunu istəməyi əmr etdi.  
  🇹🇷 Allah, Peygamber'ine ﷺ bunu istemesini emretti.  
  **Та Ха 20:114** · Ta-Ha 20:114 · Taha 20:114 · Taha 20:114

### Rabbana hab lana min azwajina wa dhurriyyatina qurrata…

*Rabbana hab lana min azwajina wa dhurriyyatina qurrata a'yunin waj'alna lil-muttaqina imama*

> رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا

- Господь наш! Даруй нам в наших супругах и потомках усладу для очей и сделай нас образцом для богобоязненных.  
  *Our Lord, grant us from our spouses and children what will comfort our eyes, and make us an example for the righteous.*  
  🇦🇿 Ey Rəbbimiz, bizə zövcələrimizdən və uşaqlarımızdan gözümüzün işığı olacaq övladlar ehsan buyur və bizi müttəqilərə imam et!  
  🇹🇷 Rabbimiz! Bize eşlerimizden ve çocuklarımızdan gözümüzün aydınlığı olacak insanlar ihsan et ve bizi, Allah'a karşı gelmekten sakınanlara önder yap.
- Мольба рабов Милостивого.  
  *The dua of the servants of the Most Merciful.*  
  🇦🇿 Rəhmanın bəndələrinin duası.  
  🇹🇷 Rahman'ın kullarının duası.  
  **Аль-Фуркан 25:74** · Al-Furqan 25:74 · Furqan 25:74 · Furkan 25:74

### Allahumma inni as'alukal-huda wat-tuqa wal-'afafa wal-ghina

> اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَى وَالتُّقَى وَالْعَفَافَ وَالْغِنَى

- О Аллах, поистине, я прошу Тебя о верном руководстве, богобоязненности, целомудрии и достатке.  
  *O Allah, I ask You for guidance, piety, chastity and self-sufficiency.*  
  🇦🇿 Allahım! Səndən hidayət, təqva, iffət və ehtiyacsızlıq diləyirəm.  
  🇹🇷 Allah'ım! Senden hidayet, takva, iffet ve gönül zenginliği dilerim.
- Мольба, с которой обращался Пророк ﷺ.  
  *A dua the Prophet ﷺ used to make.*  
  🇦🇿 Peyğəmbərin ﷺ etdiyi bir dua.  
  🇹🇷 Peygamber'in ﷺ yaptığı bir dua.  
  **Муслим, 2721** · Muslim 2721 · Müslim, 2721 · Müslim, 2721
