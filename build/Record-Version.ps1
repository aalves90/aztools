<#
.SYNOPSIS
  Mantem versions.txt: liga o hash do AZTools-main.ps1 de cada versao ao COMMIT que a publicou.

.DESCRIPTION
  O programa mostra "commit abc1234" e avisa quantos commits novos existem lendo versions.txt do GitHub
  (arquivo estatico, sem limite de API). Como o hash do script e o proprio conteudo, o numero do commit so existe
  DEPOIS do commit; por isso este passo roda depois dele:

    git commit ...            (src\, AZTools-main.ps1, .sha256)
    .\build\Record-Version.ps1  (acrescenta a linha do HEAD em versions.txt, faz o segundo commit e o push com -Push)

  -Backfill : reconstroi o arquivo inteiro a partir do historico do git (uso unico / conserto).
  Formato (mais novo primeiro):  <sha256 do script>|<commit curto>|<data ISO>|<assunto>
#>
[CmdletBinding()]
param([switch]$Backfill, [switch]$Push)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
$file = Join-Path $root 'versions.txt'
$utf8 = New-Object System.Text.UTF8Encoding($false)

function Get-Line([string]$c) {
    $h = ((git show "${c}:AZTools-main.ps1.sha256" 2>$null) -join '').Trim().Split()[0].ToLower()
    if ($h -notmatch '^[0-9a-f]{64}$') { return $null }
    $m = (git log -1 --format='%h|%cI|%s' $c)
    return "$h|$m"
}

if ($Backfill) {
    $lines = New-Object System.Collections.Generic.List[string]
    $seen = @{}
    foreach ($c in @(git log --format=%H -- AZTools-main.ps1.sha256)) {
        $l = Get-Line $c
        if (-not $l) { continue }
        $h = $l.Split('|')[0]
        if ($seen.ContainsKey($h)) { continue }     # varios commits com o mesmo script: vale o mais antigo mostrado por ultimo
        $seen[$h] = $true; $lines.Add($l)
    }
    [System.IO.File]::WriteAllText($file, (($lines -join "`n") + "`n"), $utf8)
    Write-Host "versions.txt reconstruido: $($lines.Count) versoes."
    return
}

$l = Get-Line 'HEAD'
if (-not $l) { throw "HEAD nao tem AZTools-main.ps1.sha256 valido." }
$h = $l.Split('|')[0]
$cur = if (Test-Path $file) { @([System.IO.File]::ReadAllLines($file) | Where-Object { $_ }) } else { @() }
if ($cur | Where-Object { $_.StartsWith($h) }) { Write-Host "versions.txt ja tem esta versao ($($h.Substring(0,8)))."; return }
[System.IO.File]::WriteAllText($file, ((@($l) + $cur) -join "`n") + "`n", $utf8)
git add versions.txt
git commit -q -m "versions: registra $($l.Split('|')[1])" -m "Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>"
if ($Push) { git push origin main 2>&1 | Select-Object -Last 1 }
Write-Host "Registrado: $l"
