# BYTEPRESS.AZ

Texnologiyanın nəbzi. Azərbaycan və rus dillərində texnologiya xəbərləri: https://tanat97.github.io/BytePress/

Süni intellekt agentləri dünya mediasını araşdırır, xəbərləri 100 ballıq sistemlə seçir, mənbələrlə tutuşdurur və iki dildə ayrıca yazır. Xəbərlər bala görə sıralanır və 20 dəqiqədən bir saytda çıxır. Redaksiya qaydaları: [`.claude/redaksiya-qaydalari.md`](.claude/redaksiya-qaydalari.md). Texniki quruluş və avtomatik yoxlama: [`TEXNIKI.md`](TEXNIKI.md).

| Yer | Nə üçündür |
| --- | --- |
| `xeberler/` | Hər xəbər ayrıca JSON faylıdır |
| `.claude/redaksiya-qaydalari.md` | Baş redaksiya təlimatı, bütün agentlər əvvəlcə onu oxuyur |
| `.claude/agents/` | Axtaran, fakt yoxlayan və yazar agentlərin təlimatları |
| `.github/workflows/xeber.yml` | Hər 20 dəqiqədən bir avtomatik yoxlama (açar əlavə olunanda işləyir) |
| `.claude/commands/xeber.md` | Bütün axını işə salan `/xeber` əmri |
| `sekil.ps1` | Başlıqdakı adlar üzrə açıq lisenziyalı foto və loqo axtarır |
| `docs/admin.html` | Admin panel: https://tanat97.github.io/BytePress/admin.html |
| `silinenler.json` | Adminin sildiyi xəbərlər, agentlər onları təkrar yazmır |
| `planla.ps1` | Bala görə 20 dəqiqəlik çıxış vaxtları verir |
| `yayimla.ps1` | Xəbərləri yoxlayır, `docs/index.html` səhifəsini qurur |
| `derc.ps1` | Planlayır, qurur və GitHub-a göndərir |
| `sablon/index.html` | Saytın dizaynı (tünd göy və mavi, BytePress loqosu ilə) |
| `docs/img/` | Loqo, favicon və paylaşım şəkli (`og.png`) |
| `docs/fonts/` | Saytın şriftləri (Montserrat, IBM Plex Sans, JetBrains Mono; açıq lisenziya) |

Mətnlər Anthropic-in Claude modeli ilə hazırlanır. «Qeyri-rəsmi» nişanı etibarlı nəşrin yazdığı sızma və şayiələr üçündür.
