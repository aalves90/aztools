<#
.SYNOPSIS
  Gera o AZTools-main.ps1 (arquivo de release) a partir dos modulos em src\ e atualiza o .sha256.

.DESCRIPTION
  O codigo-fonte vive em src\*.ps1 (ordem alfabetica = ordem de execucao). O build apenas CONCATENA
  os modulos (UTF-8 com BOM, finais de linha LF) e confere a sintaxe. O resultado e o AZTools-main.ps1
  da raiz do repositorio, que o launcher e o AZTools.exe baixam e verificam pelo SHA256.

  Fluxo de trabalho:  editar src\  ->  .\build\Build-AZTools.ps1  ->  commit de src\, AZTools-main.ps1 e .sha256

  -Check  : nao grava nada; falha (exit 1) se o AZTools-main.ps1 / .sha256 da raiz nao forem
            exatamente o que o build gera a partir de src\ (usado no CI).
#>
[CmdletBinding()]
param([switch]$Check)

$ErrorActionPreference = 'Stop'
$root   = Split-Path -Parent $PSScriptRoot
$srcDir = Join-Path $root 'src'
$out    = Join-Path $root 'AZTools-main.ps1'
$outSha = Join-Path $root 'AZTools-main.ps1.sha256'
$utf8Bom = New-Object System.Text.UTF8Encoding($true)
$utf8    = New-Object System.Text.UTF8Encoding($false)

$parts = @(Get-ChildItem -LiteralPath $srcDir -Filter '*.ps1' | Sort-Object Name)
if ($parts.Count -eq 0) { throw "Nenhum modulo encontrado em $srcDir" }

$sb = New-Object System.Text.StringBuilder
foreach ($p in $parts) {
    $t = [System.IO.File]::ReadAllText($p.FullName)          # remove o BOM de cada modulo
    $t = $t.Replace("`r`n", "`n")                            # LF sempre (hash estavel em qualquer maquina/CI)
    if (-not $t.EndsWith("`n")) { $t += "`n" }
    [void]$sb.Append($t)
}
$content = $sb.ToString()

# Sintaxe
$tokens = $null; $errors = $null
[void][System.Management.Automation.Language.Parser]::ParseInput($content, [ref]$tokens, [ref]$errors)
if ($errors.Count -gt 0) {
    $errors | Select-Object -First 10 | ForEach-Object { Write-Host "ERRO DE SINTAXE (linha $($_.Extent.StartLineNumber)): $($_.Message)" -ForegroundColor Red }
    throw "O build gerou um script com $($errors.Count) erro(s) de sintaxe."
}

# Bytes finais = BOM + conteudo
$bytes = $utf8Bom.GetPreamble() + $utf8.GetBytes($content)
$sha   = [System.Security.Cryptography.SHA256]::Create()
$hash  = ([BitConverter]::ToString($sha.ComputeHash($bytes)) -replace '-', '').ToLower()
$shaText = "$hash`n"

if ($Check) {
    $ok = $true
    if (-not (Test-Path $out))    { Write-Host "FALTA: $out" -ForegroundColor Red; $ok = $false }
    elseif (-not [System.Linq.Enumerable]::SequenceEqual([byte[]][System.IO.File]::ReadAllBytes($out), [byte[]]$bytes)) {
        Write-Host "AZTools-main.ps1 esta DESATUALIZADO em relacao a src\. Rode .\build\Build-AZTools.ps1 e faca commit." -ForegroundColor Red; $ok = $false
    }
    if (-not (Test-Path $outSha) -or ([System.IO.File]::ReadAllText($outSha)) -ne $shaText) {
        Write-Host "AZTools-main.ps1.sha256 nao confere com o build (esperado $hash)." -ForegroundColor Red; $ok = $false
    }
    if ($ok) { Write-Host "OK: AZTools-main.ps1 e .sha256 correspondem a src\ ($($parts.Count) modulos). SHA256 $hash" -ForegroundColor Green; exit 0 }
    exit 1
}

[System.IO.File]::WriteAllBytes($out, [byte[]]$bytes)
[System.IO.File]::WriteAllText($outSha, $shaText, $utf8)
Write-Host "Gerado: $out ($($parts.Count) modulos, $($content.Split("`n").Count - 1) linhas)" -ForegroundColor Green
Write-Host "SHA256: $hash"
