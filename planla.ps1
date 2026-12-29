# BYTEPRESS.AZ: gives every unreleased article a release time ("cixis").
# New articles and articles still waiting are sorted by score ("bal", 0-100; older articles: "vaciblik" x 10)
# and get one slot every $Aralig minutes (default 20), starting now, or 20 minutes after the last article
# that is already out. Articles with "sabit": true keep the time set in the admin panel. ASCII only (PowerShell 5.1).
param([string]$Indi, [int]$Aralig = 20)   # -Indi is for tests only: pretend that Baku time is yyyy-MM-ddTHH:mm
$ErrorActionPreference = 'Stop'
$utf8 = New-Object Text.UTF8Encoding($false, $true)
$inv = [Globalization.CultureInfo]::InvariantCulture
$fmt = 'yyyy-MM-ddTHH:mm'
if ($Indi) { $now = [DateTime]::ParseExact($Indi, $fmt, $inv) } else { $now = [DateTime]::UtcNow.AddHours(4) }
$now = $now.AddSeconds(-$now.Second).AddMilliseconds(-$now.Millisecond)
$nowText = $now.ToString($fmt, $inv)

$queue = @(); $lastOut = ''
foreach ($f in Get-ChildItem (Join-Path $PSScriptRoot 'xeberler') -Filter *.json) {
  $raw = [IO.File]::ReadAllText($f.FullName, $utf8)
  $x = $raw | ConvertFrom-Json
  if ($x.cixis -and [string]::CompareOrdinal($x.cixis, $nowText) -le 0) {   # already out
    if ([string]::CompareOrdinal($x.cixis, $lastOut) -gt 0) { $lastOut = $x.cixis }
    continue
  }
  if ($x.sabit) { continue }   # release time was set by hand in the admin panel
  $s = 50
  if ($null -ne $x.bal) { $s = [int]$x.bal } elseif ($null -ne $x.vaciblik) { $s = 10 * [int]$x.vaciblik }
  $queue += [pscustomobject]@{ File = $f.FullName; Raw = $raw; Id = $x.id; S = $s; Date = [string]$x.tarix }
}
if (-not $queue) { Write-Output 'Queue is empty.'; exit 0 }

$start = $now
if ($lastOut) {
  $next = [DateTime]::ParseExact($lastOut, $fmt, $inv).AddMinutes($Aralig)
  if ($next -gt $start) { $start = $next }
}
$queue = @($queue | Sort-Object @{ Expression = 'S'; Descending = $true }, @{ Expression = 'Date'; Descending = $true })
for ($i = 0; $i -lt $queue.Count; $i++) {
  $q = $queue[$i]
  $t = $start.AddMinutes($i * $Aralig).ToString($fmt, $inv)
  $body = [regex]::Replace($q.Raw, '(?m)^\s*"cixis"\s*:\s*"[^"]*",\r?\n', '')
  $at = $body.IndexOf('"etibar"')
  if ($at -lt 0) { Write-Output "XETA  $($q.Id): no etibar field"; exit 1 }
  [IO.File]::WriteAllText($q.File, $body.Insert($at, "`"cixis`": `"$t`",`n  "), $utf8)
  Write-Output ("{0}  [{1}]  {2}" -f $t, $q.S, $q.Id)
}
Write-Output ("{0} article(s), one every {1} minutes." -f $queue.Count, $Aralig)
