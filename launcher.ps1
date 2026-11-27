# ===================================================================================
# AZTools - Launcher (Modo: Sempre Online com Cache Buster + verificacao de integridade)
# ===================================================================================
# Fluxo:
#   1. Eleva o proprio launcher (quando possivel) ANTES de baixar nada.
#   2. Baixa o script principal para uma pasta de nome aleatorio com ACL restrita
#      a Administradores/SYSTEM (evita troca do arquivo por processo nao-elevado).
#   3. Confere o SHA256 contra o arquivo AZTools-main.ps1.sha256 do repositorio.
#      Se nao bater (ou o hash nao existir), a execucao e abortada.
#
# IMPORTANTE: a cada alteracao no AZTools-main.ps1, rode .\Update-Hash.ps1 e
# faca commit do arquivo AZTools-main.ps1.sha256 junto.
# ===================================================================================

# --- Bloco de Configuracao ---
$config = @{
    CurrentVersion  = "3"
    BaseUrl         = "https://raw.githubusercontent.com/aalves90/aztools/main"
    ScriptName      = "AZTools-main.ps1"
    HashName        = "AZTools-main.ps1.sha256"
}

# Desempenho: sem a barra de progresso, o download no PowerShell 5.1 e muito mais rapido
$ProgressPreference = 'SilentlyContinue'

# TLS 1.2 (necessario em Windows/PowerShell 5.1 mais antigos)
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}

# --- Elevacao do launcher (antes de baixar) ---
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin -and $PSCommandPath) {
    try {
        Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
        exit
    } catch {
        Write-Host "Elevacao cancelada pelo usuario." -ForegroundColor Red
        Read-Host "Pressione ENTER para fechar"
        exit 1
    }
}

$workDir = $null
try {
    Write-Host "======================================"
    Write-Host " AZTools Launcher v$($config.CurrentVersion) (Modo Online)"
    Write-Host "======================================"
    Write-Host ""
    Write-Host "Baixando a versao mais recente do AZTools..." -ForegroundColor Yellow

    # --- Pasta de trabalho aleatoria e protegida ---
    $root = if ($isAdmin) { Join-Path $env:ProgramData "AZTools\run" } else { Join-Path $env:TEMP "AZTools" }
    $workDir = Join-Path $root ([guid]::NewGuid().ToString("N"))
    New-Item -Path $workDir -ItemType Directory -Force | Out-Null
    if ($isAdmin) {
        # Remove heranca e deixa so SYSTEM e Administradores
        & icacls.exe $workDir /inheritance:r /grant:r "*S-1-5-18:(OI)(CI)F" "*S-1-5-32-544:(OI)(CI)F" | Out-Null
    }

    $cacheBuster = Get-Random
    $scriptPath = Join-Path $workDir $config.ScriptName
    $hashPath   = Join-Path $workDir $config.HashName

    try {
        Invoke-WebRequest -Uri "$($config.BaseUrl)/$($config.ScriptName)?v=$cacheBuster" -OutFile $scriptPath -UseBasicParsing
        Invoke-WebRequest -Uri "$($config.BaseUrl)/$($config.HashName)?v=$cacheBuster"   -OutFile $hashPath   -UseBasicParsing
    } catch {
        throw "ERRO FATAL: Nao foi possivel baixar os arquivos.`nVerifique sua conexao com a internet e se o link esta correto.`nDetalhes: $($_.Exception.Message)"
    }

    # --- Verificacao de integridade (fail closed) ---
    $expected = ((Get-Content -Path $hashPath -Raw -ErrorAction Stop) -split '\s+')[0].Trim().ToLower()
    $actual   = (Get-FileHash -Path $scriptPath -Algorithm SHA256).Hash.ToLower()
    if ($expected -notmatch '^[0-9a-f]{64}$') { throw "ERRO DE INTEGRIDADE: arquivo de hash invalido. Execucao cancelada." }
    if ($expected -ne $actual) {
        throw "ERRO DE INTEGRIDADE: o hash do script baixado nao confere.`nEsperado: $expected`nObtido:   $actual`nExecucao cancelada por seguranca."
    }
    Write-Host "Integridade verificada (SHA256 OK)." -ForegroundColor Green

    Unblock-File -Path $scriptPath
    Write-Host ""
    Write-Host "Iniciando AZTools..." -ForegroundColor Magenta
    Start-Sleep -Seconds 1

    if (-not (Test-Path $scriptPath)) { throw "ERRO CRITICO: O script baixado nao foi encontrado. A execucao foi cancelada." }

    $env:AZTOOLS_LAUNCHER = "ps1"   # o app sabe que foi aberto pelo launcher (a versao nova vem na proxima abertura)
    $powershellArgs = "-NoProfile -ExecutionPolicy Bypass -File `"$scriptPath`""
    if ($isAdmin) {
        # Ja elevado: executa e aguarda, para podermos limpar a pasta depois
        Start-Process powershell.exe -ArgumentList $powershellArgs -Wait
    } else {
        Start-Process powershell.exe -ArgumentList $powershellArgs -Verb RunAs -Wait
    }
}
catch {
    Write-Host ""
    Write-Host $_.Exception.Message -ForegroundColor Red
}
finally {
    if ($workDir -and (Test-Path -LiteralPath $workDir)) {
        Remove-Item -LiteralPath $workDir -Recurse -Force -ErrorAction SilentlyContinue
    }
    Write-Host ""
    Write-Host "------------------------------------------------" -ForegroundColor Gray
    Write-Host "O processo foi finalizado. Pressione ENTER para fechar esta janela." -ForegroundColor Gray
    Read-Host
}
