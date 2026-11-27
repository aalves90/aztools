<#
.SYNOPSIS
  Gera dist\AZTools.exe (launcher) e, se a ferramenta WiX estiver instalada, dist\AZTools.msi.

.DESCRIPTION
  Pre-requisito para o MSI (uma vez):  dotnet tool install --global wix --version 5.0.2
  Sem o WiX, so o AZTools.exe e gerado (o CI do GitHub gera o MSI na Release).
  Assinatura (opcional): defina AZ_SIGN_PFX (caminho do .pfx) e AZ_SIGN_PASSWORD e use -Sign.
#>
[CmdletBinding()]
param([switch]$Sign)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

& (Join-Path $PSScriptRoot 'Build-AZTools.ps1') -Check
if ($LASTEXITCODE -ne 0) { throw "AZTools-main.ps1 esta desatualizado em relacao a src\. Rode .\build\Build-AZTools.ps1 primeiro." }
& (Join-Path $PSScriptRoot 'Build-Launcher.ps1')

$ver = (Get-Content (Join-Path $root 'version.txt') -Raw).Trim()
$parts = @($ver.Split('.')); while ($parts.Count -lt 3) { $parts += '0' }
$msiVer = ($parts[0..2] -join '.')

$wix = Get-Command wix -ErrorAction SilentlyContinue
if ($wix) {
    & $wix.Source build (Join-Path $root 'installer\AZTools.wxs') -arch x64 -d "Version=$msiVer" -d "ExePath=$(Join-Path $root 'dist\AZTools.exe')" -d "IconPath=$(Join-Path $root 'launcher\AZTools.ico')" -o (Join-Path $root 'dist\AZTools.msi')
    if ($LASTEXITCODE -ne 0) { throw "wix build falhou (codigo $LASTEXITCODE)." }
    Write-Host "Gerado: dist\AZTools.msi (versao $msiVer)" -ForegroundColor Green
} else {
    Write-Host "WiX nao encontrado: MSI nao gerado. Instale com:  dotnet tool install --global wix --version 5.0.2" -ForegroundColor Yellow
}

if ($Sign) {
    if (-not $env:AZ_SIGN_PFX -or -not (Test-Path $env:AZ_SIGN_PFX)) { throw "Defina AZ_SIGN_PFX com o caminho do certificado .pfx." }
    $signtool = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\bin\*\x64\signtool.exe" -ErrorAction SilentlyContinue | Sort-Object FullName | Select-Object -Last 1
    if (-not $signtool) { throw "signtool.exe (Windows SDK) nao encontrado." }
    foreach ($f in 'dist\AZTools.exe', 'dist\AZTools.msi') {
        if (Test-Path $f) {
            & $signtool.FullName sign /fd SHA256 /f $env:AZ_SIGN_PFX /p $env:AZ_SIGN_PASSWORD /tr http://timestamp.digicert.com /td SHA256 $f
            if ($LASTEXITCODE -ne 0) { throw "Falha ao assinar $f" }
        }
    }
}