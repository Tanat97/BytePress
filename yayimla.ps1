# BYTEPRESS.AZ: checks every article in xeberler\*.json and builds docs\index.html from sablon\index.html
# Nothing is written if any article fails. ASCII only, so PowerShell 5.1 reads it correctly.
param([switch]$YalnizYoxla)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$utf8 = New-Object Text.UTF8Encoding($false, $true)
$errors = @(); $items = @(); $ids = @{}; $urls = @{}

function U([string]$s) { [regex]::Unescape($s) }
$topics = @((U 'S\u00fcni intellekt'), (U 'Siyas\u0259t v\u0259 \u00e7ipl\u0259r'), (U '\u0130nvestorlar v\u0259 m\u00fcsahib\u0259l\u0259r'), (U '\u015eirk\u0259tl\u0259r v\u0259 startaplar'), (U '\u0130stifad\u0259\u00e7i yenilikl\u0259ri'), (U 'Trendl\u0259r'))
$two = U 'iki m\u0259nb\u0259'; $official = U 'r\u0259smi m\u0259nb\u0259'; $one = U 't\u0259k m\u0259nb\u0259'; $unofficial = U 'qeyri-r\u0259smi'
$now = [DateTime]::UtcNow.AddHours(4)
$warnings = @(); $ruSlugs = @{}
$scoreMax = [ordered]@{ texnoloji = 25; maraq = 20; aktual = 20; iqtisadi = 15; menbe = 15; innovasiya = 5 }
$lengths = [ordered]@{}
foreach ($row in @(
  @('Gadget v\u0259 m\u0259hsullar', 120, 180), @('Proqram yenilikl\u0259ri', 100, 160), @('AI modell\u0259ri v\u0259 funksiyalar\u0131', 150, 220),
  @('Startap investisiyalar\u0131', 180, 250), @('Sat\u0131nalmalar', 200, 300), @('Maliyy\u0259 n\u0259tic\u0259l\u0259ri', 180, 280),
  @('Texnologiya iqtisadiyyat\u0131', 220, 350), @('\u00c7ip s\u0259nayesi', 200, 300), @('Kibert\u0259hl\u00fck\u0259sizlik hadis\u0259l\u0259ri', 180, 280),
  @('Elmi ara\u015fd\u0131rmalar', 200, 350), @('\u015eayi\u0259 v\u0259 s\u0131zmalar', 100, 160), @('Strateji investisiyalar', 250, 350))) { $lengths[(U $row[0])] = @($row[1], $row[2]) }
$kinds = @($lengths.Keys)
$sourceLine = '^\s*(M\u0259nb\u0259|\u0418\u0441\u0442\u043e\u0447\u043d\u0438\u043a|Source)\s*:'

foreach ($f in Get-ChildItem (Join-Path $root 'xeberler') -Filter *.json | Sort-Object Name) {
  $n = $f.Name
  try { $raw = [IO.File]::ReadAllText($f.FullName, $utf8).Trim(); $x = $raw | ConvertFrom-Json }
  catch { $errors += "${n}: invalid JSON or not UTF-8"; continue }

  foreach ($k in 'id','tarix','movzu','basliq','xulase','niye','etibar') {
    if (-not ($x.$k -is [string]) -or -not $x.$k.Trim()) { $errors += "${n}: missing field '$k'" }
  }
  if ($x.id -notmatch '^[a-z0-9-]+$') { $errors += "${n}: id must be a-z, 0-9 and '-'" }
  elseif ($ids[$x.id]) { $errors += "${n}: id already used in $($ids[$x.id])" } else { $ids[$x.id] = $n }
  if ($x.id -in 'lent','haqqinda','ru') { $errors += "${n}: reserved id" }

  $d = [DateTime]::MinValue
  $okDate = [DateTime]::TryParseExact([string]$x.tarix, [string[]]@('yyyy-MM-dd','yyyy-MM-ddTHH:mm'), [Globalization.CultureInfo]::InvariantCulture, 'None', [ref]$d)
  if (-not $okDate) { $errors += "${n}: tarix must be yyyy-MM-dd or yyyy-MM-ddTHH:mm (Baku time)" }
  elseif ($d -gt $now) { $errors += "${n}: tarix is in the future" }

  if ($x.movzu -notin $topics) { $errors += "${n}: unknown movzu" }
  if (@($x.metn).Count -lt 2) { $errors += "${n}: metn needs at least 2 paragraphs" }

  $hosts = @()
  foreach ($m in @($x.menbeler | Where-Object { $_ })) {
    $u = $null
    if (-not $m.ad -or -not [Uri]::TryCreate([string]$m.url, 'Absolute', [ref]$u) -or $u.Scheme -ne 'https') { $errors += "${n}: every source needs 'ad' and an https 'url'"; continue }
    $hosts += $u.Host -replace '^www\.', ''
  }
  if ($hosts.Count -eq 0) { if ($x.etibar -ne $unofficial) { $errors += "${n}: no source" } }
  elseif ($m1 = @($x.menbeler)[0].url) {
    if ($urls[$m1]) { $errors += "${n}: same main source as $($urls[$m1]) (duplicate story?)" } else { $urls[$m1] = $n }
  }
  $distinct = @($hosts | Sort-Object -Unique).Count
  if ($x.etibar -notin $two, $official, $one, $unofficial) { $errors += "${n}: unknown etibar" }
  if ($x.etibar -eq $two -and $distinct -lt 2) { $errors += "${n}: 'iki menbe' needs two different sites" }

  if ($null -ne $x.vaciblik -and ($x.vaciblik -isnot [int] -or $x.vaciblik -lt 1 -or $x.vaciblik -gt 10)) { $errors += "${n}: vaciblik must be a whole number from 1 to 10" }
  if ($null -ne $x.cixis -and $x.cixis -notmatch '^\d{4}-\d\d-\d\dT\d\d:\d\d$') { $errors += "${n}: cixis must be yyyy-MM-ddTHH:mm" }
  if ($x.sekil) {
    if ([string]$x.sekil.url -match "^sekiller/[a-z0-9-]+\.jpg$") {   # uploaded in the admin panel
      if (-not (Test-Path (Join-Path $root ("docs\" + $x.sekil.url.Replace("/", "\"))))) { $errors += "${n}: image file docs/$($x.sekil.url) is missing" }
    } else { foreach ($k in "url", "sehife") { $v = $null
      if (-not [Uri]::TryCreate([string]$x.sekil.$k, "Absolute", [ref]$v) -or $v.Scheme -ne "https" -or $v.Host -notmatch "(^|\.)(wikimedia\.org|staticflickr\.com|flickr\.com)$") { $errors += "${n}: sekil.$k must be an https Wikimedia or Flickr address (use sekil.ps1)" } } }
    if (-not $x.sekil.ad) { $errors += "${n}: sekil needs 'ad' (author and licence)" }
  }
  # no sekil and no video: the site shows the standard topic illustration (editorial rules, point 13)
  if ($x.video) {
    $v = $null
    if (-not $x.video.ad -or -not [Uri]::TryCreate([string]$x.video.url, "Absolute", [ref]$v) -or $v.Scheme -ne "https") { $errors += "${n}: video needs 'ad' and an https 'url'" }
  }

  # --- BytePress editorial rules: AZ + RU, score, source sentence, SEO (see .claude/redaksiya-qaydalari.md) ---
  if ($null -eq $x.dil) {
    # older articles are Azerbaijani only; a new article without "dil" is refused
    if (-not $x.cixis -or [string]::CompareOrdinal([string]$x.tarix, '2026-12-30') -ge 0) { $errors += "${n}: new articles must have both languages: add ""dil"": [""az"", ""ru""] and the ""ru"" part" }
  } else {
    $dl = @($x.dil)
    if ($dl.Count -ne 2 -or $dl -notcontains 'az' -or $dl -notcontains 'ru') { $errors += "${n}: dil must be [""az"", ""ru""]" }
    if ($x.nov -notin $kinds) { $errors += "${n}: unknown nov (news type)" }
    if ($x.bal -isnot [int] -or $x.bal -lt 0 -or $x.bal -gt 100) { $errors += "${n}: bal must be a whole number from 0 to 100" }
    $sum = 0
    foreach ($k in $scoreMax.Keys) {
      $v = $x.bal_izah.$k
      if ($v -isnot [int] -or $v -lt 0 -or $v -gt $scoreMax[$k]) { $errors += "${n}: bal_izah.$k must be a whole number from 0 to $($scoreMax[$k])" } else { $sum += $v }
    }
    if ($x.bal -is [int] -and $sum -ne $x.bal) { $errors += "${n}: bal ($($x.bal)) is not the sum of bal_izah ($sum)" }
    if ($x.bal_izah.menbe -is [int] -and $x.bal_izah.menbe -lt 10) { $errors += "${n}: source reliability (bal_izah.menbe) is below 10 of 15: not published" }
    if ($hosts.Count -eq 0) { $errors += "${n}: every article needs at least one source" }
    $mainUrl = [string]@($x.menbeler)[0].url
    $srcUrls = @($x.menbeler | ForEach-Object { [string]$_.url })
    $ru = $x.ru
    if (-not $ru) { $errors += "${n}: missing the Russian part ""ru""" }
    else {
      foreach ($k in 'basliq','xulase','niye','istinad') { if (-not ($ru.$k -is [string]) -or -not $ru.$k.Trim()) { $errors += "${n}: missing ru.$k" } }
      if (@($ru.metn | Where-Object { $_ }).Count -lt 2) { $errors += "${n}: ru.metn needs at least 2 paragraphs" }
      if ([string]$ru.basliq -notmatch '[\u0400-\u04FF]') { $errors += "${n}: ru.basliq is not in Russian" }
    }
    $links = @{}
    foreach ($pair in @(@('az', $x.istinad), @('ru', $ru.istinad))) {
      $lang = $pair[0]; $s = [string]$pair[1]
      $ms = [regex]::Matches($s, '\[([^\]]+)\]\((https://[^)\s]+)\)')
      if ($ms.Count -ne 1) { $errors += "${n}: istinad ($lang) needs exactly one link written as [Name](https://...)"; continue }
      $u = $ms[0].Groups[2].Value; $links[$lang] = $u
      if ($srcUrls -notcontains $u) { $errors += "${n}: the istinad ($lang) link must be one of the menbeler addresses" }
      elseif ($u -ne $mainUrl) { $errors += "${n}: the istinad ($lang) link must be the first (original) source" }
      if (($s.Length - $ms[0].Length) -lt 25) { $errors += "${n}: istinad ($lang) must be a full sentence, not only a source name" }
    }
    if ($links.az -and $links.ru -and $links.az -ne $links.ru) { $errors += "${n}: istinad links differ between AZ and RU" }
    foreach ($pair in @(@('az', @($x.metn)), @('ru', @($ru.metn)))) {
      foreach ($pp in $pair[1]) { if ([string]$pp -match $sourceLine) { $errors += "${n}: separate 'source:' line in metn ($($pair[0])); use the istinad sentence instead" } }
    }
    foreach ($pair in @(@('az', $x.seo), @('ru', $ru.seo))) {
      $lang = $pair[0]; $o = $pair[1]
      if (-not $o) { $errors += "${n}: missing seo ($lang)"; continue }
      if (-not ($o.basliq -is [string]) -or -not $o.basliq.Trim() -or $o.basliq.Length -gt 70) { $errors += "${n}: seo.basliq ($lang) must be 1-70 characters" }
      if (-not ($o.tesvir -is [string]) -or $o.tesvir.Length -lt 50 -or $o.tesvir.Length -gt 200) { $errors += "${n}: seo.tesvir ($lang) must be 50-200 characters (aim for 120-160)" }
      if ([string]$o.slug -notmatch '^[a-z0-9]+(-[a-z0-9]+)*$' -or ([string]$o.slug).Length -gt 80) { $errors += "${n}: seo.slug ($lang) must be a-z, 0-9 and '-'" }
      $kw = @($o.acar_sozler | Where-Object { $_ -is [string] -and $_.Trim() })
      if ($kw.Count -lt 3 -or $kw.Count -gt 10) { $errors += "${n}: seo.acar_sozler ($lang) needs 3-10 keywords" }
      if (-not ($o.alt -is [string]) -or -not $o.alt.Trim()) { $errors += "${n}: seo.alt ($lang) is missing" }
    }
    if ($x.seo -and $x.seo.slug -ne $x.id) { $errors += "${n}: seo.slug (az) must be the same as id" }
    if ($ru.seo.slug) {
      if ($ruSlugs[$ru.seo.slug]) { $errors += "${n}: ru slug already used in $($ruSlugs[$ru.seo.slug])" } else { $ruSlugs[$ru.seo.slug] = $n }
    }
    # length targets are not hard limits: warn only
    $range = $lengths[[string]$x.nov]
    if ($range) {
      foreach ($pair in @(@('az', @($x.metn)), @('ru', @($ru.metn)))) {
        $w = @((($pair[1] | ForEach-Object { [string]$_ }) -join ' ') -split '\s+' | Where-Object { $_ }).Count
        if ($w -lt [int]($range[0] * 0.8) -or $w -gt [int]($range[1] * 1.25)) { $warnings += "${n}: metn ($($pair[0])) has $w words, target for '$($x.nov)' is $($range[0])-$($range[1])" }
      }
    }
  }

  $items += [pscustomobject]@{ Key = $(if ($x.tarix.Length -gt 10) { $x.tarix } else { "$($x.tarix)T99" }); Raw = $raw }
}

$warnings | ForEach-Object { Write-Output "DIQQET  $_" }
if ($errors) { $errors | ForEach-Object { Write-Output "XETA  $_" }; Write-Output "Nothing published: $($errors.Count) error(s)."; exit 1 }
if (-not $items) { Write-Output 'No articles.'; exit 1 }
if ($YalnizYoxla) { Write-Output "OK: $($items.Count) article(s) valid."; exit 0 }

$js = 'window.XEBERLER=[' + "`n" + (($items | Sort-Object Key | ForEach-Object { $_.Raw }) -join ",`n") + "`n];"
$js = $js.Replace('<', '\u003c')
$page = [IO.File]::ReadAllText((Join-Path $root 'sablon\index.html'), $utf8)
if (-not $page.Contains('/*XEBERLER*/')) { Write-Output 'XETA  sablon\index.html has no /*XEBERLER*/ mark'; exit 1 }
[IO.File]::WriteAllText((Join-Path $root 'docs\index.html'), $page.Replace('/*XEBERLER*/', $js), $utf8)
Write-Output "OK: $($items.Count) article(s) written to docs\index.html"
