---
description: Yeni texnologiya xəbərlərini tapır, 100 ballıq sistemlə seçir, yoxlayır, AZ və RU dillərində yazır və 20 dəqiqəlik növbəyə qoyur
argument-hint: "[son neçə saat, məs. 2]"
---
BYTEPRESS.AZ saytını yenilə. Vaxt aralığı: son $ARGUMENTS saat (boşdursa, son 7 saat). Bütün əmrlər bu layihənin qovluğunda işləyir.

**Əsas təlimat `.claude/redaksiya-qaydalari.md` faylıdır. İşə başlamazdan əvvəl onu oxu.** Keyfiyyət kəmiyyətdən, etibarlılıq sürətdən üstündür.

0. **Hazırlıq:** `git pull --ff-only`. Alınmasa, dayan və səbəbini yaz.
1. **Axtarış:** `xeber-axtaran` agentinə vaxt aralığını ver. O, 12 istiqamət üzrə namizədləri, təkrar yoxlamasını və ilkin 100 ballıq qiyməti qaytarır.
2. **Yoxlama:** bütün namizədləri `fakt-yoxlayan` agentinə A rejimində ver (ən çoxu iki agent, siyahını aralarında böl). RƏDD edilənləri burax. Mənbə etibarlılığı 10/15-dən azdırsa və ya cəmi bal 55-dən azdırsa, xəbəri götürmə. Bir araşdırmada ən çoxu 6 xəbər götür, ən yüksək bal birinci.
3. **Yazı:** qəbul edilənləri faktları, orijinal mənbəsi, URL-ləri, təsdiqlənmiş `bal_izah`-ı və video linki ilə `tercumeci-yazar` agentinə ver. O, hər xəbəri AZ və RU dillərində, istinad cümləsi və SEO ilə yazır.
4. **Redaktə:** yeni faylları `fakt-yoxlayan` agentinə B rejimində yoxlat (faktlar, AZ–RU uyğunluğu, istinad linki). Səhvləri düzəlt. Düzəlməyən yazını sil, amma yalnız bu işdə yaranmış faylları.
5. **Şəkil:** YouTube videosu olmayan hər yeni xəbər üçün şəkil axtar. Axtarış sözlərini **xəbərin başlığından** götür.
   - Başlıqdakı xüsusi adları çıxar: məhsul, şirkət, şəxs, tətbiq, cihaz. İngiliscə rəsmi yazılışı ilə, ən vacibi birinci. Çoxmənalı adı dəqiqləşdir: «Gemini» → `Google Gemini`.
   - İşlət (tək-tək, bir çağırışda ən çoxu 4 ad): `powershell.exe -NoProfile -ExecutionPolicy Bypass -File sekil.ps1 "Roblox,Montana" -Vereq sekil-vereq.png`. Sonra `sekil-vereq.png` faylını aç və nömrələnmiş şəkillərə **gözlə bax**.
   - Seçim sırası: (1) başlıqdakı əsas məhsulun, şəxsin və ya cihazın fotosu; (2) şirkətin adı görünən binası; (3) rəsmi loqo (`"logo": true`).
   - **Qadağandır:** başlıqda adı olmayan ümumi foto, eyni adlı başqa şey, yanlış şirkətin loqosu, başqa xəbərdə işlənmiş foto (loqo təkrarlana bilər), başqa saytdan, agentlikdən və ya Google-dan götürülmüş şəkil, süni yaradılmış «saxta» vizual.
   - Seçdiyin `"sekil"` sətrini olduğu kimi xəbər faylına `"etibar"`-dan əvvəl əlavə et. Foto köhnə və ya oxşar bir şeyi göstərirsə, qısa `"izah"` yaz. `seo.alt` və `ru.seo.alt` şəkildə real görünəni təsvir etməlidir.
   - Uyğun şəkil yoxdursa, `sekil` yazma: sayt mövzunun standart illüstrasiyasını göstərir. Bu halda ALT mətni illüstrasiyanı təsvir edir. Xəbəri şəkil üçün dayandırma.
6. **Son yoxlama:** hər yeni xəbəri redaksiya qaydalarının 14-cü bəndindəki 14 maddəlik siyahı ilə yoxla. Bir maddə keçmirsə (xüsusən bir dil, fakt və ya mənbə linki), faylı düzəlt və ya sil. Sonra işlət: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File yayimla.ps1 -YalnizYoxla` və bütün XƏTA-ları düzəlt. `DIQQET` sətirləri (məsələn söz sayı) xəta deyil, amma bax.
7. **Dərc:** işlət: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File derc.ps1`. Skript xəbərləri bala görə düzür, hər birinə 20 dəqiqəlik növbəti boş yeri verir, səhifəni qurur və GitHub-a göndərir. Xəta verirsə, xəbər faylındakı səbəbi düzəlt. Adminin yazdığı və ya düzəltdiyi mətni dəyişmə, `"sabit": true` olan xəbərin vaxtına toxunma. Yoxlamanı söndürmə, skriptləri dəyişmə, `git push --force` işlətmə.

`xeber-axtaran`, `fakt-yoxlayan`, `tercumeci-yazar` agent növləri yoxdursa, `.claude/agents/` qovluğundakı təlimatları oxu və işi həmin qaydalarla özün gör.
Yeni və etibarlı xəbər yoxdursa, heç nə dərc etmə və 7-ci addımı keçmə. Boşluğu doldurmaq üçün zəif xəbər götürmə, xəbər uydurma.
Sonda qısa hesabat ver: neçə xəbər növbəyə qoyuldu, hansı vaxtlarda çıxacaq, hansılar niyə rədd edildi.
