# BytePress: texniki sənəd

Redaksiya qaydaları: [`.claude/redaksiya-qaydalari.md`](.claude/redaksiya-qaydalari.md) (Tanat-ın master təlimatı, olduğu kimi). Bu fayl həmin qaydaların saytda və avtomatlaşdırmada necə qurulduğunu izah edir.

## 1. Xəbər axını

`/xeber` əmri (`.claude/commands/xeber.md`) üç agentlə işləyir:

1. `xeber-axtaran`: 12 istiqamət üzrə namizədlər, təkrar yoxlaması, ilkin 100 ballıq qiymət
2. `fakt-yoxlayan` (A): mənbələri oxuyur, balı və mənbə etibarlılığını təsdiqləyir, orijinal mənbəni müəyyən edir
3. `tercumeci-yazar`: AZ və RU mətnlər (ayrıca, tərcümə yox), istinad cümləsi, SEO
4. `fakt-yoxlayan` (B): faktlar, AZ–RU uyğunluğu, istinad linki
5. şəkil (`sekil.ps1`), yoxdursa mövzunun standart illüstrasiyası
6. 14 maddəlik son yoxlama + `yayimla.ps1 -YalnizYoxla`
7. `derc.ps1`: növbə, səhifə, GitHub

Seçim həddləri (redaksiya qaydalarında rəqəm verilmədiyi üçün bizim başlanğıc seçimimizdir, dəyişmək olar):
- mənbə etibarlılığı 15-dən ən azı 10 olmalıdır, əks halda xəbər dərc olunmur (skript də yoxlayır);
- cəmi bal 55-dən azdırsa, xəbər götürülmür (`xeber.md`, 2-ci addım);
- bir araşdırmada ən çoxu 6 xəbər.

## 2. Xəbər faylı (`xeberler/*.json`)

AZ sahələri əvvəlki kimi yuxarıdadır, rus versiyası `ru` obyektindədir:

| Sahə | Nədir |
| --- | --- |
| `id` | AZ slug, saytda `#<id>` |
| `dil` | `["az", "ru"]`. Bu sahəsi olmayan köhnə xəbərlər yalnız AZ-dır |
| `nov` | xəbər növü (12 növ, söz sayı hədəfi buna görədir) |
| `bal`, `bal_izah` | 100 ballıq qiymət: texnoloji 25, maraq 20, aktual 20, iqtisadi 15, menbe 15, innovasiya 5 |
| `vaciblik` | köhnə 1–10 şkalası, `bal/10` |
| `basliq`, `xulase`, `metn`, `niye`, `qeyd` | AZ mətn |
| `istinad` | AZ istinad cümləsi, bir link: `[Reuters](https://...)`, link = `menbeler[0]` |
| `seo` | AZ: `basliq` (SEO title), `tesvir` (meta description), `slug`, `acar_sozler`, `alt` |
| `ru` | eyni sahələr rusca: `basliq`, `xulase`, `metn`, `niye`, `qeyd`, `istinad`, `seo` |
| `sekil`, `video`, `cixis`, `sabit`, `etibar`, `menbeler` | əvvəlki kimi |

Kateqoriya (`movzu`) hər iki dil üçün ortaqdır, sayt onu rusca göstərir: Süni intellekt → Искусственный интеллект, Siyasət və çiplər → Политика и чипы, İnvestorlar və müsahibələr → Инвесторы и интервью, Şirkətlər və startaplar → Компании и стартапы, İstifadəçi yenilikləri → Новинки для пользователей, Trendlər → Тренды. Yeni kateqoriya yaradılmayıb; 12 istiqamətin bu 6 mövzuya bölünməsi `xeber-axtaran.md`-dədir.

`yayimla.ps1` iki dilli xəbəri bu hallarda **rədd edir**: RU hissəsi və ya istinad yoxdur, istinad linki birinci mənbə deyil, AZ və RU linkləri fərqlidir, bal cəmi uyğun gəlmir, mənbə balı 10-dan azdır, SEO sahələri natamamdır, «Mənbə:» sətri var, RU slug təkrarlanır, mənbə yoxdur. Söz sayı hədəfdən xeyli kənardırsa, yalnız `DIQQET` xəbərdarlığı verir. `dil` sahəsi olmayan **yeni** xəbər də rədd olunur.

Köhnə 216 xəbərin mətninə toxunulmayıb. Rus versiyasında onlar azərbaycanca göstərilir və «AZ, на азербайджанском» nişanı daşıyır.

## 3. Sayt

- Dizayn `sablon/index.html`-dədir: tünd göy fon, loqonun mavi rəngi, əsas səhifədə ən son dərc olunmuş xəbər (böyük kart), «Ən son» siyahısı, «Son dəqiqə» zolağı, hər mövzu üçün blok, videolar və bütün xəbərlər. Xəbər səhifəsində oxuma vaxtı, paylaşma düymələri, yan tərəfdə ən son xəbərlər və oxşar xəbərlər var.
- Sıra və vaxt: bütün siyahılar (böyük kart, «Ən son», «Son dəqiqə», mövzu blokları, videolar, bütün xəbərlər, yan siyahı) dərc vaxtına (`cixis`) görə ən yenidən ən köhnəyə düzülür və kartlarda dərc vaxtı Bakı vaxtı ilə göstərilir: bu gün çıxıbsa yalnız saat, əks halda gün, ay və saat. Xəbər səhifəsində də yalnız dərc vaxtı yazılır. Növbədən əvvəlki xəbərlərdə (`cixis` = `2026-12-23T09:00`) əsl dərc vaxtı qeyd olunmayıb, onlarda `tarix` götürülür.
- Şablonda `/*XEBERLER*/` işarəsi bir dəfə qalmalıdır: `yayimla.ps1` və admin panel xəbərləri ora yazır. Xəbər faylının quruluşu dizayn üçün dəyişməyib.
- Loqo, favicon və paylaşım şəkli `docs/img/`, şriftlər `docs/fonts/` qovluğundadır (kənar şrift serverinə müraciət yoxdur).
- Başlıqda AZ | RU düyməsi. Seçim brauzerdə yadda qalır.
- Ünvanlar: AZ lent `#lent`, AZ xəbər `#<id>`; RU lent `#ru`, RU xəbər `#ru/<rus slug>`.
- Səhifənin başlığı və meta description seçilmiş dilin SEO sahələrindən qurulur, şəklin `alt` mətni də.
- İstinad cümləsi mətndən sonra gəlir; ikinci və sonrakı mənbələr «Digər mənbələr» siyahısındadır (ayrıca «Mənbə: X» sətri yoxdur).

Məhdudiyyət: sayt tək səhifəlidir və xəbərlər `#` ilə açılır. Axtarış sistemləri `#` hissəni ayrıca səhifə saymır, ona görə SEO sahələri hazırdır, amma onların tam faydası üçün hər xəbərə ayrıca statik səhifə (`/az/<slug>.html`, `/ru/<slug>.html`) lazımdır. Bu, növbəti addım ola bilər.

## 4. Növbə (20 dəqiqə)

`planla.ps1` hələ çıxmamış bütün xəbərləri `bal`-a görə düzür (köhnələrdə `vaciblik × 10`) və hər birinə 20 dəqiqəlik növbəti boş yer verir: indi, ya da son çıxmış xəbərdən 20 dəqiqə sonra. Yeni yüksək ballı xəbər gələndə növbədəki xəbərlər yenidən düzülür. Admin paneldə vaxtı əllə qoyulmuş (`sabit`) xəbərlərə toxunulmur. Xəbər saytda `cixis` vaxtı gələndə görünür (səhifə bunu hər 30 saniyədən bir yoxlayır).

## 5. Avtomatik yoxlama: GitHub Actions

Fayl: `.github/workflows/xeber.yml`.

- Cron: `7,27,47 * * * *` (UTC), yəni hər saatın 07, 27 və 47-ci dəqiqəsi. Saatın əvvəli GitHub-da ən yüklü vaxtdır, ona görə ondan qaçılıb.
- **Dəqiq 20 dəqiqə zəmanəti yoxdur.** GitHub planlaşdırılmış işləri növbəyə qoyur: adi gecikmə bir neçə dəqiqədir, yüklü saatlarda 10–30 dəqiqəyə çata bilər, nadir hallarda iş ümumiyyətlə buraxılır. Bir axın 20 dəqiqədən uzun çəkərsə, növbəti başlamır, gözləyir (`concurrency`). Real fasilə ona görə 20–40 dəqiqə arası dəyişə bilər. Xəbərlərin saytda çıxma vaxtı isə növbə ilə idarə olunur və bundan asılı deyil.
- Açıq repoda 60 gün heç bir fəaliyyət olmasa, GitHub planlaşdırılmış işləri özü dayandırır. Botun commit-ləri fəaliyyət sayılır.
- Hər axın Windows maşınında Claude Code-u işə salır və `/xeber 2` (son 2 saat) əmrini yerinə yetirir. Pəncərə 2 saatdır ki, gecikmələrdə xəbər qaçmasın; təkrarları dublikat yoxlaması saxlayır.

### İşə salmaq üçün

Repoda `ANTHROPIC_API_KEY` adlı sirr (secret) olmayana qədər axın heç nə etmir: hər 20 dəqiqədə yalnız bir neçə saniyəlik yoxlama işləyir və dayanır.

1. https://console.anthropic.com saytında API açarı yaradın.
2. GitHub: `BytePress` reposu → Settings → Secrets and variables → Actions → New repository secret.
3. Name: `ANTHROPIC_API_KEY`, Secret: açarın özü. Save.
4. İstəyə bağlı: Variables bölməsində `BYTEPRESS_MODEL` dəyişəni ilə modeli seçmək olar (boşdursa, Claude Code-un standart modeli).
5. Actions → «Xeber yoxlamasi (20 deqiqe)» → Run workflow ilə ilk axını əllə sınaqdan keçirin.

**Xərc:** hər axın Anthropic API-dən pul xərcləyir (axtarış, oxuma, iki dildə yazı). Gündə 72 axın deməkdir. Xəbər olmayan axın da axtarış apardığı üçün pul xərcləyir. Console-da xərc limiti (spend limit) qoymaq tövsiyə olunur. GitHub Actions maşınları açıq repoda pulsuzdur.

### Kompüterdəki agentlərlə birgə iş

Kompüterdəki `/xeber` (gündə 4 dəfə) və GitHub axını eyni repoya yazır. Hər ikisi işə `git pull` ilə başlayır, təkrar yoxlaması mövcud xəbərləri oxuyur, `yayimla.ps1` eyni əsas mənbəli ikinci xəbəri rədd edir, `derc.ps1` göndərmədən əvvəl yenidən `pull --rebase` edir. Bununla belə, ikisi eyni anda eyni hadisəni fərqli mənbədən yazarsa, təkrar mümkündür. Ona görə **açar əlavə olunandan sonra kompüterdəki planlaşdırılmış `/xeber` işini söndürmək** tövsiyə olunur; əllə işə salmaq problem yaratmır.

## 6. Yoxlama axını

`.github/workflows/yoxla.yml` xəbər faylları və ya skriptlər dəyişəndə Windows PowerShell 5.1-də `yayimla.ps1 -YalnizYoxla`, `planla.ps1` və səhifə qurulmasını sınaqdan keçirir. Heç nə dərc etmir.
