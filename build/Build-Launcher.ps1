<#
.SYNOPSIS
  Compila o AZTools.exe (launcher/atualizador) com o csc do .NET Framework 4 (ja vem no Windows; nada para instalar).

.PARAMETER TestBuild
  Gera um executavel de TESTE: sem pedido de elevacao (asInvoker), com override de pasta/URL por variavel de
  ambiente (AZTOOLS_TEST_ROOT / AZTOOLS_TEST_BASEURL). NUNCA distribua o build de teste.

.PARAMETER Out
  Pasta de saida (padrao: dist\).
#>
[CmdletBinding()]
param([switch]$TestBuild, [string]$Out, [string]$IconImage)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (-not $Out) { $Out = Join-Path $root 'dist' }
New-Item -ItemType Directory -Path $Out -Force | Out-Null
$obj = Join-Path $root 'launcher\obj'
New-Item -ItemType Directory -Path $obj -Force | Out-Null

$csc = Get-ChildItem "$env:WINDIR\Microsoft.NET\Framework64\v4*\csc.exe" -ErrorAction SilentlyContinue | Sort-Object FullName | Select-Object -Last 1
if (-not $csc) { throw "csc.exe do .NET Framework 4 nao encontrado." }

# Versao (version.txt = "2.2" -> 2.2.0.0)
$ver = (Get-Content (Join-Path $root 'version.txt') -Raw).Trim()
if ($ver -notmatch '^\d+(\.\d+){0,3}$') { throw "version.txt invalido: '$ver'" }
$parts = @($ver.Split('.')); while ($parts.Count -lt 4) { $parts += '0' }
$asmVer = ($parts -join '.')

# Icone (gerado uma vez; troque launcher\AZTools.ico por um arquivo seu se quiser)
$ico = Join-Path $root 'launcher\AZTools.ico'
# Imagem de origem: -IconImage, ou launcher\icone.png/.jpg/.jpeg/.bmp (se existir) gera o .ico a partir dela
if (-not $IconImage) { $IconImage = @('png', 'jpg', 'jpeg', 'bmp') | ForEach-Object { Join-Path $root "launcher\icone.$_" } | Where-Object { Test-Path $_ } | Select-Object -First 1 }
if ($IconImage) { & (Join-Path $PSScriptRoot 'New-Icon.ps1') -Path $ico -Source $IconImage }
elseif (-not (Test-Path $ico)) { & (Join-Path $PSScriptRoot 'New-Icon.ps1') -Path $ico }

# AssemblyInfo gerado
$asm = Join-Path $obj 'AssemblyInfo.g.cs'
@"
using System.Reflection;
[assembly: AssemblyTitle("AZTools")]
[assembly: AssemblyDescription("Launcher e atualizador do AZTools")]
[assembly: AssemblyCompany("AZCorp Tech")]
[assembly: AssemblyProduct("AZTools")]
[assembly: AssemblyVersion("$asmVer")]
[assembly: AssemblyFileVersion("$asmVer")]
"@ | Set-Content -Path $asm -Encoding UTF8

# Manifesto: producao exige administrador; teste roda sem elevacao
$level = if ($TestBuild) { 'asInvoker' } else { 'requireAdministrator' }
$manifest = Join-Path $obj 'app.manifest'
@"
<?xml version="1.0" encoding="utf-8"?>
<assembly manifestVersion="1.0" xmlns="urn:schemas-microsoft-com:asm.v1">
  <assemblyIdentity version="$asmVer" name="AZCorpTech.AZTools.Launcher" type="win32" />
  <trustInfo xmlns="urn:schemas-microsoft-com:asm.v3">
    <security>
      <requestedPrivileges>
        <requestedExecutionLevel level="$level" uiAccess="false" />
      </requestedPrivileges>
    </security>
  </trustInfo>
  <compatibility xmlns="urn:schemas-microsoft-com:compatibility.v1">
    <application>
      <supportedOS Id="{8e0f7a12-bfb3-4fe8-b9a5-48fd50a15a9a}" />
      <supportedOS Id="{1f676c76-80e1-4239-95bb-83d0f6d0da78}" />
    </application>
  </compatibility>
</assembly>
"@ | Set-Content -Path $manifest -Encoding UTF8

$exeName = if ($TestBuild) { 'AZTools-test.exe' } else { 'AZTools.exe' }
$exe = Join-Path $Out $exeName
$cscArgs = @('/nologo', '/target:winexe', '/optimize+', "/out:$exe", "/win32icon:$ico", "/win32manifest:$manifest",
             '/r:System.dll', '/r:System.Core.dll', '/r:System.Windows.Forms.dll',
             (Join-Path $root 'launcher\Program.cs'), $asm)
if ($TestBuild) { $cscArgs += '/define:TEST_BUILD' }
& $csc.FullName @cscArgs
if ($LASTEXITCODE -ne 0) { throw "Falha na compilacao (csc codigo $LASTEXITCODE)." }
$size = [math]::Round((Get-Item $exe).Length / 1KB, 1)
Write-Host "Gerado: $exe ($size KB) | versao $asmVer | elevacao: $level" -ForegroundColor Green
# Copia publicada no GitHub (launcher\AZTools.exe + .sha256): instalacoes antigas se atualizam a partir dela (ver Start-AZLauncherRefresh).
# Faça commit dos dois arquivos quando o launcher/icone mudar.
if (-not $TestBuild -and $Out -eq (Join-Path $root 'dist')) {
    Copy-Item -LiteralPath $exe -Destination (Join-Path $root 'launcher\AZTools.exe') -Force
    $h = (Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash.ToLower()
    [System.IO.File]::WriteAllText((Join-Path $root 'launcher\AZTools.exe.sha256'), "$h  AZTools.exe`n", (New-Object System.Text.UTF8Encoding($false)))
}
