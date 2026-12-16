# ==============================================================================
# [NOVO] FUNCOES DE CONTROLE DE PROCESSOS (KILL SWITCH)
# ==============================================================================

function Encerra-AplicativosBloqueadores {
    param([array]$NodesParaLimpar)

    # 1. Mapeamento Inteligente: Nome na Arvore (UI) -> Nome do Processo (Sistema)
    $MapaProcessos = @{
        "Google Chrome"    = "chrome"
        "Microsoft Edge"   = "msedge"
        "Opera"            = "opera"
        "Mozilla Firefox"  = "firefox"
        "Brave"            = "brave"
        "Internet Explorer"= "iexplore"
        "Teams"            = "Teams", "msteams", "ms-teams"
        "Discord"          = "Discord"
        "Spotify"          = "Spotify"
        "Steam"            = "steam"
        "OneDrive"         = "OneDrive"
        "WhatsApp"         = "WhatsApp"
    }

    $processosParaMatar = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)

    # 2. Varre o que o usuario marcou para limpar e descobre quais apps estao envolvidos
    foreach ($node in $NodesParaLimpar) {
        # Verifica pelo Nome do Grupo (Pai) ou Texto do Item
        $textoItem = if ($node.Parent) { $node.Parent.Text } else { $node.Text }
        
        foreach ($chave in $MapaProcessos.Keys) {
            if ($textoItem -like "*$chave*") {
                $procs = $MapaProcessos[$chave]
                if ($procs -is [string]) { $processosParaMatar.Add($procs) | Out-Null }
                else { $procs | ForEach-Object { $processosParaMatar.Add($_) | Out-Null } }
            }
        }
        
        # Verifica se o proprio node tem processos definidos no codigo (Tag.Processes)
        if ($node.Tag -is [System.Collections.IDictionary] -and $node.Tag.ContainsKey('Processes')) {
             $node.Tag['Processes'] | ForEach-Object { $processosParaMatar.Add($_) | Out-Null }
        }
    }

    if ($processosParaMatar.Count -eq 0) { return }

    # 3. Executa o Kill Switch
    $listaNomes = [string]::Join(", ", $processosParaMatar)
    if (Confirm-Action "Para uma limpeza profunda, os seguintes apps precisam ser fechados:`n`n$listaNomes`n`nDeseja fecha-los automaticamente agora?" "Modo de Limpeza Profunda") {
        Update-Status "Encerrando aplicativos para liberar arquivos..."
        foreach ($proc in $processosParaMatar) {
            Stop-Process-AndWait -processName $proc -timeoutSeconds 5
        }
        # Pausa vital para o Kernel do Windows liberar o handle do arquivo
        Start-Sleep -Seconds 2
    } else {
        Update-Status "AVISO: Você optou por manter apps abertos. A limpeza pode falhar em alguns arquivos."
    }
}

function Gerenciar-Explorer {
    param(
        [string]$Acao # "Fechar" ou "Restaurar"
    )
    if ($Acao -eq "Fechar") {
        Update-Status "Encerrando Windows Explorer para limpar caches de sistema..."
        # Mata o explorer e espera o sistema registrar a morte do processo
        Stop-Process -Name "explorer" -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 2 
    }
    elseif ($Acao -eq "Restaurar") {
        Update-Status "Verificando status do Explorer..."
        
        # Se nao existir processo explorer, inicia
        if (-not (Get-Process -Name "explorer" -ErrorAction SilentlyContinue)) {
            Update-Status "Iniciando nova instância do Explorer..."
            Start-Process "explorer.exe"
        }

        # O PULO DO GATO: Verificacao de Seguranca (Double Check)
        Start-Sleep -Seconds 3 # Da tempo do Windows carregar a barra
        if (-not (Get-Process -Name "explorer" -ErrorAction SilentlyContinue)) {
            Update-Status "AVISO: O Explorer não voltou na primeira tentativa. Forçando via caminho absoluto..."
            Start-Process "$env:windir\explorer.exe"
        } else {
            Update-Status "Explorer restaurado com sucesso."
        }
    }
}

function Test-NetConnectionSafe($hostname = "8.8.8.8") {
    # Teste por TCP 443 (HTTPS): o ping (ICMP) e bloqueado em muitas redes corporativas e gerava falso "sem internet".
    $targets = @("github.com", "community.chocolatey.org", "1.1.1.1")
    foreach ($t in $targets) {
        $client = New-Object System.Net.Sockets.TcpClient
        try {
            $iar = $client.BeginConnect($t, 443, $null, $null)
            if ($iar.AsyncWaitHandle.WaitOne(3000, $false) -and $client.Connected) { $client.EndConnect($iar); return }
        } catch { } finally { $client.Close() }
    }
    # Ultimo recurso: ping no host informado
    if (-not (Test-Connection -ComputerName $hostname -Count 1 -Quiet -ErrorAction SilentlyContinue)) {
        throw "Sem conexão com a internet (HTTPS e ping falharam)."
    }
}



function Download-File-Robust {
    param(
        [string]$Url, 
        [string]$OutFile,
        [string]$RefererUrl = $null
    )
    
    $webClient = $null
    try {
        # Criamos a nossa nova ferramenta de download
        $webClient = if ('AZWebClient' -as [type]) { New-Object AZWebClient } else { New-Object System.Net.WebClient }   # com timeout de 20 s

        # Adicionamos os mesmos cabecalhos de navegador que estavamos usando antes
        $webClient.Headers.Add("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36")
		$webClient.Headers.Add("Accept", "image/png,image/jpeg,image/apng,image/*,*/*;q=0.8")
        $webClient.Headers.Add("Accept-Language", "en-US,en;q=0.9,pt-BR;q=0.8,pt;q=0.7")

        if (-not [string]::IsNullOrWhiteSpace($RefererUrl)) {
            $webClient.Headers.Add("Referer", $RefererUrl)
        }

        # Usamos o metodo de download direto para arquivo.
        # Ele espera a conclusao e falha se houver um erro de rede (como 404, 403, etc.)
        $webClient.DownloadFile($Url, $OutFile)

    } catch {
        $errorMessage = "Falha no download (WebClient) de '$Url'. Motivo: $($_.Exception.Message.Trim())"
        Update-Status "ERRO: $errorMessage"
        throw $errorMessage
    } finally {
        # Garante que o objeto seja descartado para liberar recursos
        if ($webClient -ne $null) {
            $webClient.Dispose()
        }
    }
}

function Get-Image-List-From-Url {
    param([string]$Url, [string[]]$Fallback = @())
    Update-Status "... Lendo o conteúdo HTML de '$Url' (usando WebClient)..."

    $webClient = $null
    try {
        # --- ABORDAGEM FINAL: Usando WebClient para ler o HTML ---
        $webClient = if ('AZWebClient' -as [type]) { New-Object AZWebClient } else { New-Object System.Net.WebClient }
        
        $webClient.Headers.Add("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36")
        $webClient.Headers.Add("Accept", "text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,image/apng,*/*;q=0.8")

        $htmlContent = $webClient.DownloadString($Url)

        $regex = [regex] 'href="([^"]+\.(png|jpg|jpeg|bmp|gif|webp))"'
        $matches = $regex.Matches($htmlContent)

        $fileList = $matches | ForEach-Object { $_.Groups[1].Value }

        if ($fileList.Count -eq 0) {
            throw "Nenhuma imagem encontrada na página. O HTML pode estar vazio ou o formato mudou."
        }
        
        Update-Status "... Encontradas $($fileList.Count) imagens via análise de HTML."
        return $fileList
    } catch {
         if (@($Fallback).Count -gt 0) {
             Update-Status "AVISO: a pasta não permite listar os arquivos ($($_.Exception.Message)). Usando a lista embutida ($(@($Fallback).Count) imagens)."
             return @($Fallback)
         }
         throw "Não foi possível analisar a página '$Url'. Erro: $($_.Exception.Message)"
    } finally {
        if ($webClient -ne $null) {
            $webClient.Dispose()
        }
    }
}

function Get-DownloadsPath {
    $userShellFoldersPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders"
    $downloadsGuid = "{374DE290-123F-4565-9164-39C4925E467B}"
    $path = (Get-ItemProperty -Path $userShellFoldersPath -Name $downloadsGuid -ErrorAction SilentlyContinue).$downloadsGuid
    if ($path) { return [System.Environment]::ExpandEnvironmentVariables($path) }
    return [System.IO.Path]::Combine([System.Environment]::GetFolderPath('UserProfile'), 'Downloads')
}

function Get-And-Convert-ShortcutIcon {
    param([string]$IconUrl, [string]$ShortcutName, [string]$IconCachePath)
    $tempIconPath = Join-Path $env:TEMP "$($ShortcutName -replace '[^a-zA-Z0-9]', '_')_temp_download"
    $finalIconPath = Join-Path $IconCachePath "$($ShortcutName -replace '[^a-zA-Z0-9]', '_').ico"
    try {
        Update-Status "... Baixando ícone de '$IconUrl'."
		Download-File-Robust -Url $IconUrl -OutFile $tempIconPath -RefererUrl "$($uri.Scheme)://$($uri.Host)"    } catch {
        Update-Status "AVISO: Falha ao baixar o ícone de '$IconUrl'. Erro: $($_.Exception.Message.Trim())"
        return $null
    }
    try {
        $iconTest = New-Object System.Drawing.Icon($tempIconPath); [void]$iconTest.Dispose()
        Move-Item -Path $tempIconPath -Destination $finalIconPath -Force | Out-Null
        return $finalIconPath
    } catch { Update-Status "... O arquivo baixado não é um .ico. Tentando converter..." }
    try {
        Add-Type -AssemblyName System.Drawing
        $sourceImage = [System.Drawing.Image]::FromFile($tempIconPath)
        $newBitmap = New-Object System.Drawing.Bitmap($sourceImage, (New-Object System.Drawing.Size(32, 32))); [void]$sourceImage.Dispose()
        $iconHandle = $newBitmap.GetHicon(); $finalIcon = [System.Drawing.Icon]::FromHandle($iconHandle)
        $fileStream = New-Object System.IO.FileStream($finalIconPath, [System.IO.FileMode]::Create)
        [void]$finalIcon.Save($fileStream); [void]$fileStream.Close(); [void]$newBitmap.Dispose()
        Update-Status "... Conversão para .ico bem-sucedida."
        return $finalIconPath
    } catch {
        Update-Status "ERRO: Falha ao converter o arquivo de imagem para .ico. Detalhes: $($_.Exception.Message.Trim())"
        return $null
    } finally {
        if (Test-Path $tempIconPath) { Remove-Item $tempIconPath -Force }
    }
}

function Find-ExecutablePath {
    param ([string]$ExecutableName)
    $searchPaths = @( $env:ProgramFiles, ${env:ProgramFiles(x86)}, (Join-Path $env:LOCALAPPDATA "Programs") )
    foreach ($path in $searchPaths) {
        if (-not (Test-Path $path)) { continue }

        # arante que apenas o primeiro resultado (como string) seja retornado.
        $foundPath = Get-ChildItem -Path $path -Filter $ExecutableName -Recurse -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName -First 1
        if ($foundPath) {
		Update-Status "... Executável '$ExecutableName' encontrado em: $foundPath" | Out-Null
            return $foundPath
        }
    }
    Update-Status "AVISO: Não foi possível encontrar o executável '$ExecutableName' nas pastas padrão."
    return $null
}


function Ensure-ChocolateyIsInstalled {
    $chocoExe = "$env:ProgramData\chocolatey\bin\choco.exe"
    if (Test-Path $chocoExe) {
        return $true
    }
    
    Update-Status "AVISO: Chocolatey (gerenciador de pacotes) não está instalado. A instalação será iniciada automaticamente."
    try {
        Install-Chocolatey
        Update-Status "... Atualizando o PATH para a sessão atual."
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
        if (Test-Path $chocoExe) {
            Update-Status "Chocolatey instalado com sucesso e pronto para uso."
            return $true
        } else { 
            throw "A instalação do Chocolatey parece ter falhado, o executável não foi encontrado após a instalação." 
        }
    } catch { 
        throw "ERRO CRÍTICO ao tentar instalar o Chocolatey: $($_.Exception.Message)" 
    }
    return $false
}

function Handle-Hostname {
    $currentHost = $script:hostname
    $newHost = [Microsoft.VisualBasic.Interaction]::InputBox("Valide ou altere o nome da máquina:", "Definir Hostname", $currentHost)
    if ($newHost) { $newHost = $newHost.Trim() }
    if ($newHost -and $newHost -ne $currentHost) {
        if ($newHost -notmatch '^(?!\d+$)[A-Za-z0-9](?:[A-Za-z0-9-]{0,13}[A-Za-z0-9])?$') {
            Update-Status "Hostname inválido: use até 15 caracteres (letras, números e hífen), sem iniciar/terminar com hífen e não só números. Hostname mantido."
            return
        }
        Rename-Computer -NewName $newHost -Force
        $script:hostname = $newHost
        $script:rebootRequired = $true
        Update-Status "Hostname alterado para '$newHost'. Reinicialização necessária."
    } else { Update-Status "Hostname '$currentHost' mantido." }
}

function Activate-Windows {
    $activationStatus = (Get-CimInstance SoftwareLicensingProduct -Filter "Name like 'Windows%' and LicenseStatus=1").LicenseStatus
    if ($activationStatus -eq 1) {
        Update-Status "O Windows já está ativado."
        [System.Windows.Forms.MessageBox]::Show("O Windows já se encontra ativado.", "Ativação do Windows", "OK", "Information")
        return "SUCESSO"
    }
    $productKey = [Microsoft.VisualBasic.Interaction]::InputBox("O Windows não está ativado.`nPor favor, insira a chave do produto (Product Key):", "Ativação do Windows")
    if ([string]::IsNullOrWhiteSpace($productKey)) {
        Update-Status "Nenhuma chave de produto inserida. Ativação cancelada."
        return "CANCELADO"
    }
    $productKey = $productKey.Trim().ToUpper()
    if ($productKey -notmatch '^[A-Z0-9]{5}(-[A-Z0-9]{5}){4}$') {
        Update-Status "Chave de produto em formato inválido (esperado XXXXX-XXXXX-XXXXX-XXXXX-XXXXX). Ativação cancelada."
        return "CANCELADO"
    }
    $maskedKey = "XXXXX-XXXXX-XXXXX-XXXXX-" + $productKey.Substring($productKey.Length - 5)
    Update-Status "... Instalando a chave de produto: $maskedKey"
    Start-Process "cscript.exe" -ArgumentList "//B //Nologo `"$env:windir\System32\slmgr.vbs`" /ipk $productKey" -Wait
    Update-Status "... Tentando ativar o Windows online..."
    Start-Process "cscript.exe" -ArgumentList "//B //Nologo C:\Windows\System32\slmgr.vbs /ato" -Wait
    Update-Status "Processo de ativação finalizado. Verifique o status da ativação nas configurações do Windows."
}

function Install-Chocolatey {
    $chocoExe = "$env:ProgramData\chocolatey\bin\choco.exe"
    if (-not (Test-Path $chocoExe)) {
        Update-Status "--> Verificando conexão com a internet..."
        Test-NetConnectionSafe
        Update-Status "--> Definindo política de execução e protocolo de segurança..."
        Set-ExecutionPolicy Bypass -Scope Process -Force
        
        Update-Status "--> Baixando e executando o script de instalação do Chocolatey..."
        try {
            Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
            Update-Status "--> Atualizando variáveis de ambiente..."
            & "$env:ProgramData\chocolatey\bin\refreshenv.cmd"
            Update-Status "--> Instalação do Chocolatey parece ter sido bem-sucedida."
        } catch {
            Update-Status "ERRO CRÍTICO DURANTE A INSTALAÇÃO DO CHOCOLATEY."
            $errorDetails = "--- ERRO DETALHADO (Chocolatey Install) ---`n" + ($_ | Out-String) + "--- FIM DO ERRO ---`n"
            Update-Status $errorDetails
            throw "Falha na instalação do Chocolatey."
        }
    } else {
        Update-Status "--> Chocolatey já está instalado."
    }
}

function Install-VCRedist {
    Ensure-ChocolateyIsInstalled | Out-Null
    Update-Status "... Usando Chocolatey para instalar/atualizar os runtimes do Visual C++..."
    & "$env:ProgramData\chocolatey\bin\choco.exe" upgrade vcredist140 -y
}

function Install-DotNetFX {
    Ensure-ChocolateyIsInstalled | Out-Null
    Update-Status "... Usando Chocolatey para instalar/atualizar o .NET Framework..."
    & "$env:ProgramData\chocolatey\bin\choco.exe" upgrade dotnetfx -y
}

function Install-DotNetFX35 {
    Ensure-ChocolateyIsInstalled | Out-Null
    Update-Status "... Usando Chocolatey para instalar o .NET Framework 3.5..."
    & "$env:ProgramData\chocolatey\bin\choco.exe" install dotnet3.5 -y
}

function Install-DotNetFX48 {
    Ensure-ChocolateyIsInstalled | Out-Null
    Update-Status "... Usando Chocolatey para instalar o .NET Framework 4.8..."
    & "$env:ProgramData\chocolatey\bin\choco.exe" install dotnet-4.8 -y
}

function Install-DirectX {
    Ensure-ChocolateyIsInstalled | Out-Null
    Update-Status "... Usando Chocolatey para instalar o DirectX..."
    & "$env:ProgramData\chocolatey\bin\choco.exe" install directx -y
}

function Ensure-WingetIsInstalled {
    if (Get-Command winget.exe -ErrorAction SilentlyContinue) {
        Update-Status "Winget (Gerenciador de Pacotes do Windows) já está instalado."
        return $true
    }
    
    Update-Status "AVISO: Winget (Gerenciador de Pacotes do Windows) não foi encontrado."
    Update-Status "Tentando instalar o Winget e suas dependências..."
    
    Test-NetConnectionSafe
    
    $tempDir = Join-Path $env:TEMP "WingetInstall"
    New-Item -Path $tempDir -ItemType Directory -Force -ErrorAction SilentlyContinue | Out-Null
    $vclibsPath = Join-Path $tempDir "VCLibs.appx"
    $wingetPath = Join-Path $tempDir "Winget.msixbundle"

    try {
        # 1. Baixar e Instalar a Dependencia (VCLibs)
        Update-Status "... Baixando VCLibs (Dependência)..."
        Download-File-Robust -Url $script:config.VCLibsUrl -OutFile $vclibsPath
        Update-Status "... Instalando VCLibs..."
        Add-AppxPackage -Path $vclibsPath -ErrorAction Stop
        
        # 2. Baixar e Instalar o Winget
        Update-Status "... Baixando Winget (DesktopAppInstaller)..."
        Download-File-Robust -Url $script:config.WingetInstallerUrl -OutFile $wingetPath
        Update-Status "... Instalando Winget..."
        Add-AppxPackage -Path $wingetPath -ErrorAction Stop

        # 3. Verificacao Final
        Update-Status "... Verificando a instalação..."
        if (Get-Command winget.exe -ErrorAction SilentlyContinue) {
            Update-Status "Winget foi instalado com sucesso."
            return $true
        } else {
            throw "O Winget foi instalado, mas o comando 'winget.exe' ainda não foi encontrado. Tente reiniciar o script."
        }
    } catch {
        throw "ERRO CRÍTICO ao tentar instalar o Winget. As funções de Bloatware podem falhar. Erro: $($_.Exception.Message)"
    } finally {
        if (Test-Path $tempDir) {
            Remove-Item -Path $tempDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
    return $false
}
function Get-AZEdgeProfileSearch {
    # Buscador padrao EFETIVO de cada perfil do Edge (o Edge grava no arquivo Preferences do perfil)
    $ud = Join-Path $env:LOCALAPPDATA "Microsoft\Edge\User Data"
    $out = @()
    if (-not (Test-Path -LiteralPath $ud)) { return $out }
    foreach ($d in @(Get-ChildItem -LiteralPath $ud -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq 'Default' -or $_.Name -like 'Profile *' })) {
        $pf = Join-Path $d.FullName "Preferences"
        if (-not (Test-Path -LiteralPath $pf)) { continue }
        try {
            $t = (Get-Content -LiteralPath $pf -Raw -Encoding UTF8 | ConvertFrom-Json).default_search_provider_data.mirrored_template_url_data
            if ($t -and "$($t.short_name)") { $out += [pscustomobject]@{ Profile = $d.Name; Name = "$($t.short_name)"; Keyword = "$($t.keyword)" } }
        } catch { }
    }
    return $out
}

function Set-EdgeDefaultSearchGoogle {
    # Troca o buscador padrao do Edge (Bing) para o Google via POLITICA do Edge (a forma oficial para TI) e valida o resultado.
    $edgeExe = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe") | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
    if (-not $edgeExe) { throw "Microsoft Edge não encontrado neste computador." }

    $pol = "HKLM:\SOFTWARE\Policies\Microsoft\Edge"
    $want = [ordered]@{
        DefaultSearchProviderEnabled    = @{ Type = 'DWord';  Value = 1 }
        DefaultSearchProviderName       = @{ Type = 'String'; Value = 'Google' }
        DefaultSearchProviderKeyword    = @{ Type = 'String'; Value = 'google.com' }
        DefaultSearchProviderSearchURL  = @{ Type = 'String'; Value = 'https://www.google.com/search?q={searchTerms}' }
        DefaultSearchProviderSuggestURL = @{ Type = 'String'; Value = 'https://www.google.com/complete/search?output=chrome&q={searchTerms}' }
    }
    Update-Status "... Definindo o Google como buscador padrão do Edge (política do Edge no Registro)."
    try {
        if (-not (Test-Path -LiteralPath $pol)) { New-Item -Path $pol -Force -ErrorAction Stop | Out-Null }
        foreach ($k in $want.Keys) { Set-ItemProperty -Path $pol -Name $k -Value $want[$k].Value -Type $want[$k].Type -Force -ErrorAction Stop }
    } catch { throw "Não foi possível gravar a política do Edge (precisa de administrador). Detalhes: $($_.Exception.Message)" }

    # --- VALIDACAO 1: a politica foi gravada exatamente como esperado? ---
    $bad = @()
    $now = Get-ItemProperty -Path $pol -ErrorAction SilentlyContinue
    foreach ($k in $want.Keys) { if ("$($now.$k)" -ne "$($want[$k].Value)") { $bad += $k } }
    if ($bad.Count -gt 0) { throw "VALIDAÇÃO FALHOU: a política não ficou como esperado ($($bad -join ', '))." }
    Update-Status "   OK (1/2) Política gravada e conferida: buscador = Google ($($want.DefaultSearchProviderSearchURL.Value))."

    # --- VALIDACAO 2: o Edge ja esta usando o Google? (so o Edge reiniciado aplica a politica) ---
    $effective = {
        $prof = @(Get-AZEdgeProfileSearch)
        [pscustomobject]@{ Profiles = $prof; AllGoogle = ($prof.Count -gt 0 -and @($prof | Where-Object { $_.Name -notmatch 'Google' }).Count -eq 0) }
    }
    $st = & $effective
    $running = @(Get-Process -Name msedge -ErrorAction SilentlyContinue)
    if ($st.AllGoogle) {
        Update-Status "   OK (2/2) Validado: todos os perfis do Edge já usam o Google ($(($st.Profiles | ForEach-Object { $_.Profile }) -join ', '))."
        return
    }
    if ($running.Count -gt 0) {
        $msg = "A política foi gravada, mas o Edge aberto só passa a usar o Google depois de reiniciar.`n`nFechar o Edge agora e reabri-lo para aplicar e validar?`n(As abas abertas costumam ser restauradas; salve o que estiver fazendo no navegador.)"
        if (-not (Confirm-Action $msg "Edge: buscador Google")) {
            Update-Status "AVISO: política gravada, mas ainda NÃO validada no Edge: feche e abra o Edge e rode esta tarefa de novo para validar."
            return
        }
        Update-Status "... Fechando o Edge para aplicar a política..."
        Get-Process -Name msedge, msedgewebview2 -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -eq 'msedge' } | Stop-Process -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 2
    }
    Update-Status "... Abrindo o Edge para aplicar a política (aguarde até 45 s)..."
    $p = Start-Process -FilePath $edgeExe -ArgumentList "--restore-last-session" -PassThru
    $sw = [Diagnostics.Stopwatch]::StartNew(); $ok = $false
    while ($sw.Elapsed.TotalSeconds -lt 45) {
        Start-Sleep -Seconds 3
        $st = & $effective
        if ($st.AllGoogle) { $ok = $true; break }
    }
    if ($ok) {
        Update-Status "   OK (2/2) Validado: o Edge está usando o Google como buscador padrão ($(($st.Profiles | ForEach-Object { "$($_.Profile)=$($_.Name)" }) -join ', '))."
    } else {
        $seen = if ($st.Profiles.Count -gt 0) { ($st.Profiles | ForEach-Object { "$($_.Profile)=$($_.Name)" }) -join ', ' } else { 'sem dados nos perfis' }
        throw "VALIDAÇÃO FALHOU: a política está no Registro, mas o Edge ainda reporta: $seen. Abra edge://policy no Edge e confira se 'DefaultSearchProviderEnabled' aparece sem erro (GPO do domínio pode estar sobrescrevendo)."
    }
}

function Set-TargetReleaseVersion {
    # --- ETAPA 1: Definir Politicas de Registro (GPedit) ---
    $targetVersion = $script:config.TargetReleaseVersion
    if ([string]::IsNullOrWhiteSpace($targetVersion)) {
        throw "A versão de destino (TargetReleaseVersion) não está definida no bloco de configuração do script."
    }
    
    $regPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
    Update-Status "... Definindo a versão de destino do Windows para '$targetVersion' (Registro)."
    
    try {
        if (-not (Test-Path $regPath)) {
            Update-Status "... Criando chave de registro para políticas do Windows Update."
            New-Item -Path $regPath -Force | Out-Null
        }
        # Habilita a politica de "Target Release Version"
        Set-ItemProperty -Path $regPath -Name "TargetReleaseVersion" -Value 1 -Type DWord -Force
        # Define qual e a versao (ex: 25H2)
        Set-ItemProperty -Path $regPath -Name "TargetReleaseVersionInfo" -Value $targetVersion -Type String -Force
        # Opcional: Define o Produto como Windows 11 para garantir
        Set-ItemProperty -Path $regPath -Name "ProductVersion" -Value "Windows 11" -Type String -Force 
    } catch {
        throw "ERRO ao definir a política de versão de destino. Detalhes: $($_.Exception.Message)"
    }

    # --- ETAPA 2: Instalar Pacote de Habilitacao (KB5054156) ---
    # Link fornecido manualmente para o Enablement Package
    $kbUrl = "https://catalog.sf.dl.delivery.mp.microsoft.com/filestreamingservice/files/fa84cc49-18b2-4c26-b389-90c96e6ae0d2/public/windows11.0-kb5054156-x64_a0c1638cbcf4cf33dbe9a5bef69db374b4786974.msu"
    $kbFileName = "windows11.0-kb5054156-x64.msu"
    $kbPath = Join-Path $env:TEMP $kbFileName

    try {
        Update-Status "--> Iniciando instalação do KB5054156 (Pacote de Habilitação 25H2)..."
        
        Update-Status "... Baixando KB5054156..."
        Download-File-Robust -Url $kbUrl -OutFile $kbPath

        Update-Status "... Instalando KB5054156 via WUSA (Isso pode levar alguns minutos)..."
        
        # Executa o instalador autônomo do Windows Update (wusa.exe)
        # /quiet = sem interface | /norestart = nao reinicia sozinho
        $process = Start-Process -FilePath "wusa.exe" -ArgumentList "`"$kbPath`" /quiet /norestart" -Wait -PassThru

        # Verificacao dos codigos de saida do WUSA
        switch ($process.ExitCode) {
            0 { 
                Update-Status "--> SUCESSO: KB5054156 instalado." 
                $script:rebootRequired = $true
            }
            3010 { 
                Update-Status "--> SUCESSO: KB5054156 instalado (Reinicialização pendente)." 
                $script:rebootRequired = $true
            }
            2359302 { 
                Update-Status "AVISO: O KB5054156 já está instalado neste computador." 
            }
            default { 
                Update-Status "AVISO: A instalação do KB retornou o código $($process.ExitCode). Verifique se o sistema é compatível." 
            }
        }

    } catch {
        Update-Status "ERRO ao tentar instalar o KB5054156. O script continuara apenas com o ajuste de registro. Erro: $($_.Exception.Message)"
    } finally {
        # Limpeza do arquivo temporario
        if (Test-Path $kbPath) { Remove-Item -Path $kbPath -Force -ErrorAction SilentlyContinue }
    }
}

function Configure-System-ThemeAndTaskbar {
    Update-Status "... Aplicando tema escuro."
    Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "AppsUseLightTheme" 0 -Force
    Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "SystemUsesLightTheme" 0 -Force
    Update-Status "... Limpando ícones da Barra de Tarefas."
    $regPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Set-ItemProperty -Path $regPath -Name "SearchboxTaskbarMode" -Value 1 -Force
    Set-ItemProperty -Path $regPath -Name "ShowTaskViewButton" -Value 0 -Force
    Stop-Process-AndWait -processName "explorer"
}

function Configure-System-Wallpaper { 
    Update-Status "--> Verificando conexão com a internet..."
    Test-NetConnectionSafe
    
    $permanentWpPath = Join-Path ([Environment]::GetFolderPath('MyPictures')) "AZCorp Wallpapers"
    if (-not (Test-Path $permanentWpPath)) { New-Item -Path $permanentWpPath -ItemType Directory -Force | Out-Null }
    
    $tempThumbDir = Join-Path $env:TEMP "WallpaperThumbs_$(Get-Random)"
    New-Item -Path $tempThumbDir -ItemType Directory -Force | Out-Null
    
    try {
        $imageLinks = Get-Image-List-From-Url -Url $script:config.WallpapersUrl -Fallback @($script:config.WallpapersFallback)
        if ($imageLinks.Count -eq 0) { throw "Nenhum wallpaper foi encontrado." }
        
        $selectionForm = New-Object System.Windows.Forms.Form; $selectionForm.Text = "Selecione o Wallpaper (Clique na Imagem)"; $selectionForm.Size = New-Object System.Drawing.Size(640, 520); $selectionForm.StartPosition = "CenterParent"
        $flowLayoutPanel = New-Object System.Windows.Forms.FlowLayoutPanel; $flowLayoutPanel.Dock = "Fill"; $flowLayoutPanel.AutoScroll = $true
        $okButton = New-Object System.Windows.Forms.Button; $okButton.Text = "Aplicar Wallpaper Selecionado"; $okButton.Dock = "Bottom"
        $script:selectedWallpaperGroup = $null
        
        foreach ($imageFile in $imageLinks) { 
            if ([string]::IsNullOrWhiteSpace($imageFile)) { continue }
            $filename = $imageFile | Split-Path -Leaf
            $imageUrl = "$($script:config.WallpapersUrl.TrimEnd('/'))/$([System.Web.HttpUtility]::UrlPathEncode($filename))"
            $thumbPath = Join-Path $tempThumbDir $filename
            try {
                Download-File-Robust -Url $imageUrl -OutFile $thumbPath -RefererUrl $script:config.WallpapersUrl
                $imageBytes = [System.IO.File]::ReadAllBytes($thumbPath)
                $memoryStream = [System.IO.MemoryStream]::new($imageBytes)
                $groupBox = New-Object System.Windows.Forms.GroupBox; $groupBox.Size = New-Object System.Drawing.Size(180, 140); $groupBox.Tag = $filename; $groupBox.Text = ($filename -replace '\.(png|jpg|jpeg|bmp|gif|webp)$', '') -replace '[-_]', ' '
                $pictureBox = New-Object System.Windows.Forms.PictureBox; $pictureBox.Dock = "Fill"; $pictureBox.SizeMode = "Zoom"; $pictureBox.Image = [System.Drawing.Image]::FromStream($memoryStream)
                $onClick = {
                    param($sender, $e)
                    $clickedControl = $sender; $clickedGroup = if ($clickedControl -is [System.Windows.Forms.GroupBox]) { $clickedControl } else { $clickedControl.Parent }
                    if ($script:selectedWallpaperGroup) { $script:selectedWallpaperGroup.ForeColor = $script:themeColors.Foreground }
                    $clickedGroup.ForeColor = $script:themeColors.Accent; $script:selectedWallpaperGroup = $clickedGroup
                }
                $groupBox.Add_Click($onClick); $pictureBox.Add_Click($onClick)
                $groupBox.Controls.Add($pictureBox); $flowLayoutPanel.Controls.Add($groupBox) 
            } catch { Update-Status "AVISO: Falha ao carregar a miniatura para '$filename'. Pulando..." }
        }
        
        if ($flowLayoutPanel.Controls.Count -eq 0) { throw "Nenhuma imagem pode ser carregada para seleção." }
        $firstGroup = $flowLayoutPanel.Controls[0]; $firstGroup.ForeColor = $script:themeColors.Accent; $script:selectedWallpaperGroup = $firstGroup
        $okButton.Add_Click({ $selectionForm.DialogResult = [System.Windows.Forms.DialogResult]::OK; $selectionForm.Close() })
        $selectionForm.Controls.AddRange(@($flowLayoutPanel, $okButton)); $result = $selectionForm.ShowDialog(); $selectionForm.Dispose()
        
        if ($result -ne [System.Windows.Forms.DialogResult]::OK) { return "CANCELADO" }
        $selectedFilename = $script:selectedWallpaperGroup.Tag
        if (-not $selectedFilename) { return "CANCELADO" }
        
        Update-Status "--> Aplicando o wallpaper selecionado via processo isolado..."
        $finalImageUrl = "$($script:config.WallpapersUrl.TrimEnd('/'))/$([System.Web.HttpUtility]::UrlPathEncode($selectedFilename))"
        $downloadedImagePath = Join-Path $permanentWpPath $selectedFilename
        Download-File-Robust -Url $finalImageUrl -OutFile $downloadedImagePath -RefererUrl $script:config.WallpapersUrl
        $bmpPath = [System.IO.Path]::ChangeExtension($downloadedImagePath, ".bmp")
        $workerScriptPath = $null
        try {
            $image = [System.Drawing.Image]::FromFile($downloadedImagePath); $image.Save($bmpPath, [System.Drawing.Imaging.ImageFormat]::Bmp); $image.Dispose()

            # ESTE E O 'MINI-SCRIPT' MAIS COMPLETO E AGRESSIVO POSSIVEL
            $workerScriptContent = @'
            param([string]$ImagePath)
            
            try {
                $themesPath = "$env:APPDATA\Microsoft\Windows\Themes"
                $transcodedPath = Join-Path $themesPath "TranscodedWallpaper"
                $regPath = 'HKCU:\Control Panel\Desktop'
                $regName = 'Wallpaper'
                
                # 1. Ataque Duplo: Edita o registro E substitui o arquivo de cache do Windows
                Set-ItemProperty -Path $regPath -Name $regName -Value $ImagePath
                Set-ItemProperty -Path $regPath -Name WallpaperStyle -Value 2
                Set-ItemProperty -Path $regPath -Name TileWallpaper -Value 0
                Copy-Item -Path $ImagePath -Destination $transcodedPath -Force -ErrorAction SilentlyContinue
                
                # 2. Forca o Explorer a reiniciar
                Stop-Process -Name explorer -Force
                
                # 3. VERIFICACAO: Espera o Explorer voltar e confere se a mudanca 'pegou'
                Start-Sleep -Seconds 5 
                $currentWallpaper = Get-ItemProperty -Path $regPath -Name $regName -ErrorAction SilentlyContinue
                
                if ($currentWallpaper -and $currentWallpaper.Wallpaper -eq $ImagePath) {
                    exit 0 # Sucesso Verificado
                } else {
                    exit 1 # Falha na Verificacao
                }
            } catch {
                exit 1 # Qualquer outro erro tambem e falha
            }
'@
            $workerScriptPath = Join-Path $env:TEMP "set_wallpaper_worker.ps1"
            $workerScriptContent | Out-File -FilePath $workerScriptPath -Encoding utf8

            Update-Status "--> Disparando processo 'operario' com verificação..."
            $process = Start-Process powershell.exe -ArgumentList "-ExecutionPolicy Bypass -File `"$workerScriptPath`" -ImagePath `"$bmpPath`"" -WindowStyle Hidden -Wait -PassThru
            
            # LOG MELHORADO: O sucesso agora depende do resultado da verificacao
            if ($process.ExitCode -eq 0) {
                Update-Status "--> SUCESSO VERIFICADO: Wallpaper atualizado com sucesso no registro."
            } else {
                throw "FALHA NA Verificação: O script foi executado, mas a alteração no registro não foi confirmada. O ambiente Windows esta bloqueando a mudanca."
            }

        } finally {
            if (Test-Path $downloadedImagePath) { Remove-Item -Path $downloadedImagePath -Force -EA SilentlyContinue }
            # O arquivo BMP nao e mais apagado, pois esta em uso pelo sistema
            if ($workerScriptPath -and (Test-Path $workerScriptPath)) { Remove-Item -Path $workerScriptPath -Force -EA SilentlyContinue }
        }

    } finally {
        if (Test-Path $tempThumbDir) { Remove-Item -Path $tempThumbDir -Recurse -Force -EA SilentlyContinue }
    }
}

function Add-TeamsBackgroundImage {
    # O Teams (classico e novo) so lista fundos personalizados no formato <GUID>.png + <GUID>_thumb.png (miniatura 280x158).
    # Qualquer outro nome e ignorado, por isso a imagem e convertida/renomeada aqui.
    param([string]$SourcePath, [string[]]$DestDirs)
    $bytes = [System.IO.File]::ReadAllBytes($SourcePath)             # le para memoria: nao trava o arquivo de origem
    $ms = New-Object System.IO.MemoryStream(, $bytes)
    $src = [System.Drawing.Image]::FromStream($ms)
    try {
        # Imagem principal: mantem a proporcao e limita a 1920 de largura
        $w = $src.Width; $h = $src.Height
        if ($w -gt 1920) { $h = [int][math]::Round($h * 1920 / $w); $w = 1920 }
        $main = New-Object System.Drawing.Bitmap($w, $h)
        $g = [System.Drawing.Graphics]::FromImage($main)
        $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $g.DrawImage($src, 0, 0, $w, $h); $g.Dispose()

        # Miniatura 280x158: preenche (cover) com corte central
        $tw = 280; $th = 158
        $scale = [math]::Max($tw / $src.Width, $th / $src.Height)
        $dw = [int][math]::Ceiling($src.Width * $scale); $dh = [int][math]::Ceiling($src.Height * $scale)
        $thumb = New-Object System.Drawing.Bitmap($tw, $th)
        $g2 = [System.Drawing.Graphics]::FromImage($thumb)
        $g2.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $g2.DrawImage($src, [int](($tw - $dw) / 2), [int](($th - $dh) / 2), $dw, $dh); $g2.Dispose()

        $guid = [guid]::NewGuid().ToString()
        foreach ($dir in $DestDirs) {
            $main.Save((Join-Path $dir "$guid.png"), [System.Drawing.Imaging.ImageFormat]::Png)
            $thumb.Save((Join-Path $dir "${guid}_thumb.png"), [System.Drawing.Imaging.ImageFormat]::Png)
        }
        $main.Dispose(); $thumb.Dispose()
        return $guid
    } finally { $src.Dispose(); $ms.Dispose() }
}

# --- Protecao dos fundos que a pessoa ja tinha no Teams: backup antes, conferencia depois e restauracao ---
function Backup-AZTeamsBackgrounds($Targets) {
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $root = Join-Path $env:LOCALAPPDATA "AZTools\TeamsBackgroundsBackup"
    $dir = Join-Path $root $stamp
    $items = New-Object System.Collections.Generic.List[object]
    $idx = 0
    foreach ($tg in @($Targets)) {
        $idx++
        if (-not (Test-Path -LiteralPath $tg)) { continue }
        $existing = @(Get-ChildItem -LiteralPath $tg -File -Force -ErrorAction SilentlyContinue)
        if ($existing.Count -eq 0) { continue }
        $dest = Join-Path $dir "t$idx"
        New-Item -Path $dest -ItemType Directory -Force | Out-Null
        foreach ($f in $existing) {
            Copy-Item -LiteralPath $f.FullName -Destination $dest -Force
            $items.Add(@{ Target = $tg; Name = $f.Name; Backup = (Join-Path $dest $f.Name) })
        }
    }
    try { Get-ChildItem -LiteralPath $root -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -Skip 5 | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue } catch { }   # guarda os 5 backups mais recentes
    return @{ Dir = $dir; Items = $items.ToArray() }
}

function Get-AZMissingTeamsBackgrounds($Backup) {
    return @(@($Backup.Items) | Where-Object { -not (Test-Path -LiteralPath (Join-Path $_.Target $_.Name)) })
}

function Restore-AZTeamsBackgrounds($Missing) {
    $n = 0
    foreach ($m in @($Missing)) {
        try {
            if (-not (Test-Path -LiteralPath $m.Target)) { New-Item -Path $m.Target -ItemType Directory -Force | Out-Null }
            Copy-Item -LiteralPath $m.Backup -Destination (Join-Path $m.Target $m.Name) -Force
            $n++
        } catch { Update-Status "ERRO ao restaurar '$($m.Name)': $($_.Exception.Message)" }
    }
    return $n
}

function Start-AZTeamsApp {
    # Reabre o Teams pelo shell do usuario (explorer): o Teams NAO deve rodar elevado como o AZTools.
    param([bool]$New, [bool]$Classic)
    try {
        if ($New) {
            $id = $null
            try { $id = (Get-StartApps -ErrorAction Stop | Where-Object { $_.AppID -like 'MSTeams_*!*' } | Select-Object -First 1).AppID } catch { }
            if (-not $id) { $pkg = Get-AppxPackage -Name "MSTeams" -ErrorAction SilentlyContinue | Select-Object -First 1; if ($pkg) { $id = "$($pkg.PackageFamilyName)!MSTeams" } }
            if ($id) { Start-Process -FilePath "$env:SystemRoot\explorer.exe" -ArgumentList "shell:AppsFolder\$id"; Update-Status "--> Teams (novo) reaberto." }
            else { Update-Status "AVISO: não encontrei o atalho do Teams novo para reabrir; abra-o manualmente." }
        }
        if ($Classic) {
            $exe = Join-Path $env:LOCALAPPDATA "Microsoft\Teams\current\Teams.exe"
            if (Test-Path -LiteralPath $exe) { Start-Process -FilePath "$env:SystemRoot\explorer.exe" -ArgumentList "`"$exe`""; Update-Status "--> Teams (clássico) reaberto." }
            else { Update-Status "AVISO: Teams clássico não encontrado para reabrir; abra-o manualmente." }
        }
    } catch { Update-Status "AVISO: não foi possível reabrir o Teams automaticamente: $($_.Exception.Message). Abra-o manualmente." }
}

function Configure-Teams-Backgrounds {
    Show-LoadingOverlay -Message "Preparando..."
    $closedTeams = $false; $ranNew = $false; $ranClassic = $false; $reopened = $false
    # --- Pastas de destino (Teams novo e/ou classico) ---
    $targets = New-Object System.Collections.Generic.List[string]
    $newPkg = Get-AppxPackage -Name "MSTeams" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($newPkg) { $targets.Add((Join-Path $env:LOCALAPPDATA "Packages\$($newPkg.PackageFamilyName)\LocalCache\Microsoft\MSTeams\Backgrounds\Uploads")) }
    if (Test-Path (Join-Path $env:APPDATA "Microsoft\Teams")) { $targets.Add((Join-Path $env:APPDATA "Microsoft\Teams\Backgrounds\Uploads")) }
    if ($targets.Count -eq 0) { Hide-LoadingOverlay; throw "Microsoft Teams não encontrado neste usuário (nem o novo, nem o clássico). Abra o Teams ao menos uma vez e tente de novo." }

    # --- Galeria online (opcional: sem rede ou sem lista, ainda e possivel usar imagens proprias) ---
    $items = New-Object System.Collections.Generic.List[object]   # @{ Name; Path }
    $tempDir = Join-Path $env:TEMP "TeamsThumbs_$(Get-Random)"; New-Item -Path $tempDir -ItemType Directory -Force | Out-Null
    try {
        try {
            $imageLinks = @(Get-Image-List-From-Url -Url $script:config.TeamsBackgroundsUrl -Fallback @($script:config.TeamsBackgroundsFallback))
            $n = 0
            foreach ($imageFile in $imageLinks) {
                if ([string]::IsNullOrWhiteSpace($imageFile)) { continue }
                $n++
                try { $script:loadingOverlay.Controls[0].Controls["LoadingLabel"].Text = "Baixando galeria: imagem $n de $($imageLinks.Count)..." } catch {}
                [System.Windows.Forms.Application]::DoEvents()
                $leaf = ($imageFile | Split-Path -Leaf)
                $decoded = [System.Web.HttpUtility]::UrlDecode($leaf)
                $imageUrl = "$($script:config.TeamsBackgroundsUrl.TrimEnd('/'))/$([System.Web.HttpUtility]::UrlPathEncode($decoded))"
                $local = Join-Path $tempDir ($decoded -replace '[\\/:*?"<>|]', '_')
                try { Download-File-Robust -Url $imageUrl -OutFile $local -RefererUrl $script:config.TeamsBackgroundsUrl } catch { continue }
                $items.Add(@{ Name = (($decoded -replace '\.(png|jpg|jpeg|bmp|gif|webp)$', '') -replace '[-_]', ' '); Path = $local })
            }
        } catch { Update-Status "AVISO: galeria online indisponível ($($_.Exception.Message)). Você ainda pode adicionar imagens próprias." }

        # --- Dialogo de selecao ---
        $dlg = New-Object System.Windows.Forms.Form
        $dlg.Text = "Fundos do Microsoft Teams"; $dlg.Size = New-Object System.Drawing.Size(700, 560); $dlg.StartPosition = "CenterScreen"; $dlg.TopMost = $true
        $flow = New-Object System.Windows.Forms.FlowLayoutPanel; $flow.Dock = "Fill"; $flow.AutoScroll = $true
        $bar = New-Object System.Windows.Forms.Panel; $bar.Height = 36; $bar.Dock = "Bottom"
        $btnOk = New-Object System.Windows.Forms.Button; $btnOk.Text = "Instalar Selecionados"; $btnOk.Dock = "Fill"
        $btnAll = New-Object System.Windows.Forms.Button; $btnAll.Text = "Marcar Todos"; $btnAll.Dock = "Left"; $btnAll.Width = 120
        $btnAdd = New-Object System.Windows.Forms.Button; $btnAdd.Text = "Adicionar minhas imagens..."; $btnAdd.Dock = "Left"; $btnAdd.Width = 200
        $bar.Controls.AddRange(@($btnOk, $btnAdd, $btnAll))
        $dlg.Controls.AddRange(@($flow, $bar))
        $script:teamsChecks = New-Object System.Collections.ArrayList
        $script:teamsFlow = $flow; $script:teamsStreams = New-Object System.Collections.ArrayList

        $script:teamsAddItem = {
            param($name, $path, [bool]$checked)
            try {
                $bytes = [System.IO.File]::ReadAllBytes($path)
                $st = New-Object System.IO.MemoryStream(, $bytes); [void]$script:teamsStreams.Add($st)
                $img = [System.Drawing.Image]::FromStream($st)
            } catch { return }
            $gb = New-Object System.Windows.Forms.GroupBox; $gb.Size = New-Object System.Drawing.Size(200, 150)
            $pb = New-Object System.Windows.Forms.PictureBox; $pb.Dock = "Fill"; $pb.SizeMode = "Zoom"; $pb.Image = $img
            $cb = New-Object System.Windows.Forms.CheckBox; $cb.Text = $name; $cb.Dock = "Bottom"; $cb.Tag = $path; $cb.Checked = $checked
            $gb.Controls.AddRange(@($pb, $cb)); $script:teamsFlow.Controls.Add($gb); [void]$script:teamsChecks.Add($cb)
        }
        foreach ($it in $items) { & $script:teamsAddItem $it.Name $it.Path $false }

        $btnAll.Add_Click({ foreach ($c in $script:teamsChecks) { $c.Checked = $true } })
        $btnAdd.Add_Click({
            $ofd = New-Object System.Windows.Forms.OpenFileDialog
            $ofd.Title = "Escolha as imagens de fundo"; $ofd.Multiselect = $true
            $ofd.Filter = "Imagens (*.png;*.jpg;*.jpeg;*.bmp;*.gif)|*.png;*.jpg;*.jpeg;*.bmp;*.gif"
            if ($ofd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
                foreach ($p in $ofd.FileNames) { & $script:teamsAddItem ([System.IO.Path]::GetFileNameWithoutExtension($p)) $p $true }
            }
        })
        $btnOk.Add_Click({ $fm = $this.FindForm(); $fm.DialogResult = [System.Windows.Forms.DialogResult]::OK; $fm.Close() })
        Apply-DarkTheme -Control $dlg
        Hide-LoadingOverlay
        $res = $dlg.ShowDialog($form)
        $selected = @($script:teamsChecks | Where-Object { $_.Checked } | ForEach-Object { @{ Name = $_.Text; Path = "$($_.Tag)" } })
        $dlg.Dispose()
        foreach ($s in $script:teamsStreams) { try { $s.Dispose() } catch {} }
        if ($res -ne [System.Windows.Forms.DialogResult]::OK -or $selected.Count -eq 0) { return "CANCELADO" }

        # --- Backup dos fundos que a pessoa JA tem (nada e apagado; so adicionamos arquivos novos) ---
        $backup = Backup-AZTeamsBackgrounds $targets
        $preexisting = @($backup.Items).Count
        if ($preexisting -gt 0) { Update-Status "Backup dos $preexisting arquivo(s) de fundo já existentes em: $($backup.Dir)" }
        $restored = 0; $lostAfterRestart = 0

        # --- Fechar o Teams SO se estiver aberto (e obrigatorio para ele recarregar os fundos); sera reaberto no final ---
        $ranNew = [bool](Get-Process -Name ms-teams, msteams -ErrorAction SilentlyContinue)
        $ranClassic = [bool](Get-Process -Name Teams -ErrorAction SilentlyContinue)
        if ($ranNew -or $ranClassic) {
            Show-LoadingOverlay -Message "Fechando o Teams (ele será reaberto ao final)..."
            Update-Status "Fechando o Teams para aplicar os fundos; ele será reaberto automaticamente..."
            $closedTeams = $true
            Stop-Process-AndWait -processName "msteams"; Stop-Process-AndWait -processName "ms-teams"; Stop-Process-AndWait -processName "Teams"
            Hide-LoadingOverlay
        }

        # --- Instalacao ---
        foreach ($tg in $targets) { New-Item -Path $tg -ItemType Directory -Force | Out-Null }
        Show-LoadingOverlay -Message "Instalando fundos no Teams..."
        Update-Status "Instalando $($selected.Count) imagem(ns) de fundo em $($targets.Count) pasta(s) do Teams..."
        $okCount = 0; $failed = New-Object System.Collections.Generic.List[string]; $i = 0
        foreach ($s in $selected) {
            $i++
            try { $script:loadingOverlay.Controls[0].Controls["LoadingLabel"].Text = "Instalando $i de $($selected.Count): $($s.Name)" } catch {}
            [System.Windows.Forms.Application]::DoEvents()
            try {
                $guid = Add-TeamsBackgroundImage -SourcePath $s.Path -DestDirs $targets.ToArray()
                # Confirma que os 2 arquivos (imagem + miniatura) realmente existem em todos os destinos
                $allThere = $true
                foreach ($tg in $targets) { if (-not ((Test-Path (Join-Path $tg "$guid.png")) -and (Test-Path (Join-Path $tg "${guid}_thumb.png")))) { $allThere = $false } }
                if ($allThere) { $okCount++; Update-Status "--> '$($s.Name)' instalado e verificado." } else { $failed.Add($s.Name); Update-Status "ERRO: '$($s.Name)': arquivos não encontrados após a copia." }
            } catch { $failed.Add($s.Name); Update-Status "ERRO: falha ao instalar '$($s.Name)': $($_.Exception.Message.Trim())" }
        }
        Hide-LoadingOverlay
        # Conferencia 1: tudo que ja existia continua la depois da copia?
        $missNow = Get-AZMissingTeamsBackgrounds $backup
        if ($missNow.Count -gt 0) { $restored += Restore-AZTeamsBackgrounds $missNow; Update-Status "AVISO: $($missNow.Count) fundo(s) anterior(es) sumiram durante a copia; restaurados do backup." }
        if ($closedTeams) { Start-AZTeamsApp -New $ranNew -Classic $ranClassic; $closedTeams = $false; $reopened = $true }
        # Conferencia 2: o Teams ao reabrir pode reorganizar a pasta. Acompanha por ate 35 s e oferece restaurar o que sumir.
        if ($reopened -and $preexisting -gt 0) {
            Show-LoadingOverlay -Message "Verificando se o Teams manteve seus fundos anteriores..."
            $vsw = [System.Diagnostics.Stopwatch]::StartNew(); $miss = @()
            while ($vsw.Elapsed.TotalSeconds -lt 35) {
                [System.Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 500
                $miss = Get-AZMissingTeamsBackgrounds $backup
                if ($miss.Count -gt 0) { break }
            }
            Hide-LoadingOverlay
            if ($miss.Count -gt 0) {
                $lostAfterRestart = $miss.Count
                Update-Status "AVISO: o Teams removeu $($miss.Count) fundo(s) anterior(es) ao reabrir."
                if (Confirm-Action "O Teams removeu $($miss.Count) fundo(s) que a pessoa já tinha ao reabrir.`n`nRestaurar agora a partir do backup?`n($($backup.Dir))") {
                    Stop-Process-AndWait -processName "msteams"; Stop-Process-AndWait -processName "ms-teams"; Stop-Process-AndWait -processName "Teams"
                    $restored += Restore-AZTeamsBackgrounds $miss
                    Start-AZTeamsApp -New $ranNew -Classic $ranClassic
                    Update-Status "Fundos restaurados do backup: $restored."
                }
            }
        }
        $resumo = "Fundos do Teams: $okCount de $($selected.Count) instalado(s) e verificado(s) em:`n" + (($targets | ForEach-Object { "- $_" }) -join "`n")
        if ($failed.Count -gt 0) { $resumo += "`n`nFalharam: $($failed -join ', ')" }
        if ($preexisting -gt 0) {
            $kept = $preexisting - $lostAfterRestart + $restored
            $resumo += "`n`nFundos que a pessoa já tinha: $preexisting (todos mantidos; backup em $($backup.Dir))."
            if ($lostAfterRestart -gt 0) { $resumo += "`nO Teams removeu $lostAfterRestart ao reabrir; restaurados do backup: $restored." }
        }
        if ($reopened) { $resumo += "`n`nO Teams foi fechado e reaberto automaticamente." }
        if ($okCount -gt 0) { $resumo += "`n`nNo Teams: Efeitos de fundo > as imagens aparecem entre as personalizadas." }
        Update-Status ($resumo -replace "`n", " | ")
        [System.Windows.Forms.MessageBox]::Show($form, $resumo, "Fundos do Teams", "OK", $(if ($okCount -gt 0) { "Information" } else { "Error" })) | Out-Null
        if ($okCount -eq 0) { throw "Nenhuma imagem foi instalada." }
    } finally {
        Hide-LoadingOverlay
        Remove-Item -Path $tempDir -Recurse -Force -ErrorAction SilentlyContinue
        # Se fechamos o Teams e algo deu errado no meio, ele volta a abrir de qualquer forma
        if ($closedTeams) { Start-AZTeamsApp -New $ranNew -Classic $ranClassic }
    }
}

function Force-WindowsUpdates {
    Update-Status "Instalando/Verificando modulo 'PSWindowsUpdate'..."
    # A instalacao do modulo e rapida, pode ser feita diretamente.
    if (-not (Get-Module -ListAvailable -Name PSWindowsUpdate)) {
        try {
            # Tenta instalar o provedor NuGet se necessario
            if (-not (Get-PackageProvider -Name NuGet -ErrorAction SilentlyContinue)) {
                Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force -Confirm:$false
            }
            Install-Module PSWindowsUpdate -Force -Confirm:$false -Scope AllUsers -ErrorAction Stop
        } catch {
            throw "Falha ao instalar o modulo PSWindowsUpdate. Verifique a conexão e tente novamente. Erro: $($_.Exception.Message)"
        }
    }
    
    # A busca e instalacao das atualizacoes e demorada, entao e executada em um processo separado para capturar o progresso.
    Update-Status "Iniciando processo de busca e instalação de TODAS as atualizações do Windows. Isso pode levar muito tempo..."
    
    # Comando a ser executado no novo processo PowerShell
    $command = "Import-Module PSWindowsUpdate -Force; Get-WindowsUpdate -Install -AcceptAll -ForceDownload -Verbose"
    
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = "powershell.exe"
    $psi.Arguments = "-NoProfile -ExecutionPolicy Bypass -Command `"$command`""
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true

    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $psi
    $process.Start() | Out-Null

    # Loop para ler a saida em tempo real
    # Leitura assincrona linha a linha de stdout e stderr (sem deadlock e com progresso em tempo real).
    $outTask = $process.StandardOutput.ReadLineAsync()
    $errTask = $process.StandardError.ReadLineAsync()
    $outOpen = $true; $errOpen = $true
    while ($outOpen -or $errOpen) {
        $activity = $false
        if ($outOpen -and $outTask.IsCompleted) {
            $line = $outTask.Result
            if ($null -eq $line) { $outOpen = $false }
            else {
                if (-not [string]::IsNullOrWhiteSpace($line)) { Update-Status "Windows Update: $line" }
                $outTask = $process.StandardOutput.ReadLineAsync()
            }
            $activity = $true
        }
        if ($errOpen -and $errTask.IsCompleted) {
            $line = $errTask.Result
            if ($null -eq $line) { $errOpen = $false }
            else {
                if (-not [string]::IsNullOrWhiteSpace($line)) { Update-Status "Windows Update (ERRO): $line" }
                $errTask = $process.StandardError.ReadLineAsync()
            }
            $activity = $true
        }
        if (-not $activity) { [System.Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 200 }
    }
    $process.WaitForExit()

    if ($process.ExitCode -ne 0) {
        throw "O processo do Windows Update finalizou com erros."
    }

    Update-Status "Processo de atualização do Windows finalizado."
    $script:rebootRequired = $true
}

# --- Versao do Windows: diagnostico, remocao de travas e atualizacao forcada para a ultima versao ---
function Get-AZWindowsVersionInfo {
    $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
    $prod = "$($cv.ProductName)"; if ([int]$cv.CurrentBuild -ge 22000) { $prod = $prod -replace 'Windows 10', 'Windows 11' }   # o registro mantem "Windows 10" no Windows 11
    return [pscustomobject]@{ Product = $prod; Display = "$($cv.DisplayVersion)"; Build = "$($cv.CurrentBuild).$($cv.UBR)"; BuildNum = [int]$cv.CurrentBuild }
}

function Show-WindowsUpdateStatus {
    $v = Get-AZWindowsVersionInfo
    Update-Status "--> Windows: $($v.Product) $($v.Display) (build $($v.Build))"
    $pol = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
    $names = @('TargetReleaseVersion', 'TargetReleaseVersionInfo', 'ProductVersion', 'DeferFeatureUpdates', 'DeferFeatureUpdatesPeriodInDays', 'PauseFeatureUpdatesStartTime', 'PauseFeatureUpdatesEndTime', 'DisableOSUpgrade', 'WUServer', 'WUStatusServer')
    $found = 0
    if (Test-Path $pol) {
        $p = Get-ItemProperty -Path $pol -ErrorAction SilentlyContinue
        foreach ($n in $names) { if ($null -ne $p.$n -and "$($p.$n)" -ne '') { $found++; Update-Status "    TRAVA (política): $n = $($p.$n)" } }
    }
    $ux = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings' -ErrorAction SilentlyContinue
    foreach ($n in @('PauseFeatureUpdatesStartTime', 'PauseFeatureUpdatesEndTime', 'PauseUpdatesExpiryTime')) { if ($ux -and $null -ne $ux.$n -and "$($ux.$n)" -ne '') { $found++; Update-Status "    PAUSA (configurações): $n = $($ux.$n)" } }
    if ($found -eq 0) { Update-Status "--> Nenhuma trava de versão/adiamento/pausa encontrada no registro." }
    else { Update-Status "--> $found item(ns) podem impedir a atualização de versão. Use 'Liberar versão do Windows'." }
    if (Test-Path $pol) {
        $p2 = Get-ItemProperty -Path $pol -ErrorAction SilentlyContinue
        if ($p2.WUServer) { Update-Status "AVISO: este PC usa servidor WSUS ($($p2.WUServer)); as versões liberadas dependem do WSUS/TI." }
    }
    Update-Status "    Dica: se as travas voltarem após remover, uma GPO/Intune da empresa esta reaplicando."
}

function Remove-WindowsUpdateVersionLock {
    param([switch]$NoConfirm)
    if (-not $NoConfirm -and -not (Confirm-Action "Remover as travas de versão do Windows Update (versão de destino/25H2, adiamentos e pausa de atualizações de recurso)?`n`nIsso libera o PC para receber a versão mais recente.")) { return "CANCELADO" }
    $pol = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
    $names = @('TargetReleaseVersion', 'TargetReleaseVersionInfo', 'ProductVersion', 'DeferFeatureUpdates', 'DeferFeatureUpdatesPeriodInDays', 'PauseFeatureUpdatesStartTime', 'PauseFeatureUpdatesEndTime', 'DisableOSUpgrade')
    $removed = 0
    if (Test-Path $pol) {
        foreach ($n in $names) {
            if ($null -ne (Get-ItemProperty -Path $pol -Name $n -ErrorAction SilentlyContinue).$n) {
                Remove-ItemProperty -Path $pol -Name $n -Force -ErrorAction Stop
                $removed++; Update-Status "    removido: $n"
            }
        }
    }
    $uxPath = 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings'
    foreach ($n in @('PauseFeatureUpdatesStartTime', 'PauseFeatureUpdatesEndTime')) {
        if ((Test-Path $uxPath) -and $null -ne (Get-ItemProperty -Path $uxPath -Name $n -ErrorAction SilentlyContinue).$n) {
            Remove-ItemProperty -Path $uxPath -Name $n -Force -ErrorAction SilentlyContinue; $removed++; Update-Status "    removida pausa: $n"
        }
    }
    Update-Status "--> $removed trava(s) removida(s)."
    try { Restart-Service -Name wuauserv -Force -ErrorAction Stop } catch { Update-Status "AVISO: não foi possível reiniciar o serviço wuauserv: $($_.Exception.Message)" }
    # Confere se alguma politica reaplicou os valores
    $back = @(); if (Test-Path $pol) { $pp = Get-ItemProperty -Path $pol; foreach ($n in $names) { if ($null -ne $pp.$n) { $back += $n } } }
    if ($back.Count -gt 0) { Update-Status "AVISO: $($back -join ', ') voltou(aram): uma GPO/Intune esta aplicando a trava. Ajuste na origem (TI)." }
    $pp2 = Get-ItemProperty -Path $pol -ErrorAction SilentlyContinue; if ($pp2) { if ($pp2.WUServer) { Update-Status "AVISO: PC aponta para WSUS ($($pp2.WUServer)); a versão liberada depende do servidor." } }
}

function Install-LatestWindowsFeatureUpdate {
    $v = Get-AZWindowsVersionInfo
    if ($v.BuildNum -lt 22000) { throw "Esta opção e para Windows 11 (build atual: $($v.Build))." }
    if (-not (Confirm-Action "Atualizar para a ÚLTIMA versão do Windows 11 (versão atual: $($v.Display), build $($v.Build))?`n`nO AZTools vai remover travas de versão e usar o Assistente de Instalação oficial da Microsoft. Pode levar de 30 min a 2 h e o PC vai pedir para reiniciar.`n`nSalve seus trabalhos antes de continuar.")) { return "CANCELADO" }

    [void](Remove-WindowsUpdateVersionLock -NoConfirm)

    $freeGB = [math]::Round((Get-PSDrive -Name $env:SystemDrive.TrimEnd(':')).Free / 1GB, 1)
    if ($freeGB -lt 20) { throw "Espaço livre insuficiente em $($env:SystemDrive): $freeGB GB (mínimo recomendado: 20 GB). Libere espaço e tente novamente." }

    Test-NetConnectionSafe
    $dir = Join-Path $env:TEMP ("AZTools_W11UA_" + [guid]::NewGuid().ToString("N"))
    New-Item -Path $dir -ItemType Directory -Force | Out-Null
    $exe = Join-Path $dir "Windows11InstallationAssistant.exe"
    try {
        Update-Status "--> Baixando o Assistente de Instalação do Windows 11 (Microsoft)..."
        Download-File-Robust -Url "https://go.microsoft.com/fwlink/?linkid=2171764" -OutFile $exe
        if (-not (Test-Path $exe) -or (Get-Item $exe).Length -lt 1MB) { throw "Download do assistente incompleto." }
        $sig = Get-AuthenticodeSignature -FilePath $exe
        if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch 'O=Microsoft Corporation') {
            throw "Assinatura digital do assistente inválida (status: $($sig.Status)). Execução cancelada por segurança."
        }
        Update-Status "--> Assinatura digital da Microsoft verificada."
        # Executa fora do AZTools (o assistente tem o proprio processo e continua mesmo se a janela for fechada).
        # O arquivo fica na pasta temporaria enquanto o assistente roda; nao apagamos aqui.
        Start-Process -FilePath $exe -ArgumentList "/QuietInstall /SkipEULA /auto upgrade /NoRestartAutoReboot" | Out-Null
        $script:rebootRequired = $true
        Update-Status "--> Assistente iniciado em segundo plano. Ele baixa e prepara a última versão do Windows 11 e pede reinício ao terminar."
        Update-Status "    Acompanhe o progresso pelo Windows Update (Configurações > Windows Update) ou pela pasta $($env:SystemDrive)\`$WINDOWS.~BT."
        [System.Windows.Forms.MessageBox]::Show("Assistente de Instalação iniciado.`n`nEle roda em segundo plano (30 min a 2 h) e vai pedir reinício para concluir a atualização. Você pode continuar usando o PC.", "Atualização do Windows", "OK", "Information") | Out-Null
    } catch {
        Update-Status "ERRO no assistente: $($_.Exception.Message). Tentando pelo serviço do Windows Update (UsoClient)..."
        foreach ($c in 'StartScan', 'StartDownload', 'StartInstall') { try { & "$env:SystemRoot\System32\UsoClient.exe" $c } catch {} ; Start-Sleep -Seconds 2 }
        Update-Status "--> Busca/instalação solicitadas ao Windows Update. Verifique em Configurações > Windows Update."
        $script:rebootRequired = $true
    }
}

function Test-DirectoryIntegration {
    # Valida se a maquina e o usuario atual estao integrados ao Active Directory (local) e/ou ao Microsoft Entra ID (Azure AD)
    $cs = Get-CimInstance Win32_ComputerSystem
    $partOfDomain = [bool]$cs.PartOfDomain
    $domain = "$($cs.Domain)"

    # dsregcmd /status: fonte oficial do estado de ingresso no Entra ID
    $ds = @{}
    try {
        foreach ($line in @(& "$env:SystemRoot\System32\dsregcmd.exe" /status 2>$null)) {
            if ("$line" -match '^\s*([A-Za-z0-9 ]+?)\s*:\s*(.+?)\s*$') { if (-not $ds.ContainsKey($Matches[1])) { $ds[$Matches[1]] = $Matches[2] } }
        }
    } catch { Update-Status "AVISO: não foi possível executar dsregcmd: $($_.Exception.Message)" }
    $aadJoined = ($ds['AzureAdJoined'] -eq 'YES')
    $dsDomain  = ($ds['DomainJoined'] -eq 'YES')
    $workplace = ($ds['WorkplaceJoined'] -eq 'YES')
    $enterprise = ($ds['EnterpriseJoined'] -eq 'YES')

    if ($workplace -and -not $aadJoined) { Update-Status "    (WorkplaceJoined=YES: há uma conta de trabalho/escola registrada neste PC, sem ingresso completo)" }
    Update-Status "--> Máquina: $($env:COMPUTERNAME)"
    # --- Estado da maquina ---
    $mode = if ($partOfDomain -and $aadJoined) { "HÍBRIDO: ingressado no Active Directory local E no Entra ID (Hybrid Join)" }
            elseif ($partOfDomain)             { "ACTIVE DIRECTORY local (domain join) - domínio: $domain" }
            elseif ($aadJoined)                { "ENTRA ID (Azure AD Join, somente nuvem)" }
            elseif ($enterprise)               { "Enterprise Join (DRS local)" }
            elseif ($workplace)                { "Entra ID REGISTRADO (Workplace Join / dispositivo pessoal) - não é ingresso completo" }
            else                               { "NÃO INTEGRADA (grupo de trabalho: $domain)" }
    Update-Status "--> Integração da máquina: $mode"
    if ($partOfDomain) { Update-Status "    Domínio AD: $domain (dsregcmd DomainJoined=$($ds['DomainJoined']))" }
    if ($domain -match '^aadds\.' -or $domain -match '\.onmicrosoft\.com$') { Update-Status "    Observação: o nome do domínio sugere Microsoft Entra Domain Services (AD gerenciado pela Microsoft, sincronizado com o Entra ID)." }
    if (($aadJoined -or $workplace) -and ($ds['TenantName'] -or $ds['TenantId'])) {
        Update-Status "    Entra ID - Tenant: $($ds['TenantName']) | TenantId: $($ds['TenantId']) | DeviceId: $($ds['DeviceId'])"
        $prt = $ds['AzureAdPrt']
        if ($prt) { Update-Status "    Token SSO (PRT): $prt$(if ($prt -eq 'NO') { ' - o usuario atual nao tem SSO do Entra ID (entre novamente / verifique conectividade)' })" }
    }
    if ($ds['MdmUrl']) { Update-Status "    Gerenciamento de dispositivo (MDM/Intune): SIM ($($ds['MdmUrl']))" } else { Update-Status "    Gerenciamento de dispositivo (MDM/Intune): não detectado" }

    # --- Conectividade com o controlador de dominio (AD local) ---
    if ($partOfDomain) {
        try {
            $dc = @(& "$env:SystemRoot\System32\nltest.exe" "/dsgetdc:$domain" 2>$null) | Where-Object { $_ -match '^\s*DC:' } | Select-Object -First 1
            if ($dc) { Update-Status "    Controlador de domínio encontrado: $(($dc -replace '^\s*DC:\s*', '').Trim())" }
            else { Update-Status "AVISO: nenhum controlador de domínio respondeu (fora da rede da empresa/VPN desligada?)." }
        } catch { Update-Status "AVISO: nltest falhou: $($_.Exception.Message)" }
        try {
            if (Test-ComputerSecureChannel) { Update-Status "    Canal seguro com o domínio: OK" }
            else { Update-Status "AVISO: canal seguro com o domínio QUEBRADO (relação de confianca da máquina). Pode exigir Test-ComputerSecureChannel -Repair com credencial de domínio." }
        } catch { Update-Status "    Canal seguro: não verificado ($($_.Exception.Message))" }
    }

    # --- Usuario atual ---
    $id = [System.Security.Principal.WindowsIdentity]::GetCurrent()
    $sid = "$($id.User.Value)"
    $upn = ""
    try { $upn = (& "$env:SystemRoot\System32\whoami.exe" /upn 2>$null | Select-Object -First 1) } catch {}
    $userType = if ($sid -like 'S-1-12-1-*') { "ENTRA ID (conta da nuvem)" }
                elseif ($env:USERDOMAIN -and $env:USERDOMAIN -ne $env:COMPUTERNAME -and $partOfDomain) { "ACTIVE DIRECTORY (conta de domínio $($env:USERDOMAIN))" }
                elseif ($env:USERDOMAIN -eq 'AzureAD') { "ENTRA ID (conta da nuvem)" }
                else { "LOCAL (conta da própria máquina)" }
    Update-Status "--> Usuário atual: $($id.Name) | tipo: $userType$(if ($upn) { " | UPN: $upn" })"
    Update-Status "    SID: $sid"
    if ($ds['NgcSet']) { Update-Status "    Windows Hello for Business configurado: $($ds['NgcSet'])" }

    # --- Veredito ---
    if (-not $partOfDomain -and -not $aadJoined -and -not $workplace -and -not $enterprise) {
        Update-Status "=== RESULTADO: máquina e usuário NÃO estão integrados ao Active Directory nem ao Entra ID. ==="
    } elseif ($userType -like 'LOCAL*') {
        Update-Status "=== RESULTADO: máquina integrada ($mode), mas o usuário atual e LOCAL (não usa credencial corporativa). ==="
    } else {
        Update-Status "=== RESULTADO: máquina e usuário integrados ($userType). ==="
    }
}
# --- Saudacao: chama a pessoa pelo nome (AD, Entra ID ou conta local) ao abrir ---
# Coleta em runspace de fundo (AUTOSSUFICIENTE): consulta ao AD pode demorar fora da rede da empresa.
$script:userNameWork = {
    $user = $env:USERNAME; $dom = $env:USERDOMAIN; $comp = $env:COMPUTERNAME
    $sid = [System.Security.Principal.WindowsIdentity]::GetCurrent().User.Value
    $type = if ($sid -like 'S-1-12-1-*' -or $dom -eq 'AzureAD') { 'Entra' } elseif ($dom -and $dom -ne $comp) { 'AD' } else { 'Local' }
    $upn = ""; try { $upn = "$(& "$env:SystemRoot\System32\whoami.exe" /upn 2>$null | Select-Object -First 1)" } catch {}
    $display = ""; $given = ""
    if ($type -eq 'AD') {
        try {
            $s = New-Object System.DirectoryServices.DirectorySearcher
            $s.Filter = "(&(objectCategory=person)(sAMAccountName=$($user -replace '[\\*()\x00]', '')))"
            $s.ClientTimeout = [TimeSpan]::FromSeconds(4); $s.ServerPageTimeLimit = [TimeSpan]::FromSeconds(4)
            [void]$s.PropertiesToLoad.Add('displayname'); [void]$s.PropertiesToLoad.Add('givenname')
            $r = $s.FindOne()
            if ($r) { $display = "$($r.Properties['displayname'][0])"; $given = "$($r.Properties['givenname'][0])" }
        } catch { }
    } elseif ($type -eq 'Entra') {
        try {
            $k = "HKLM:\SOFTWARE\Microsoft\IdentityStore\Cache\$sid\IdentityCache\$sid"
            if (Test-Path $k) { $p = Get-ItemProperty $k; $display = "$($p.DisplayName)"; if (-not $upn) { $upn = "$($p.UserName)" } }
        } catch { }
    } else {
        try { $display = "$((Get-CimInstance Win32_UserAccount -Filter "Name='$user' AND Domain='$comp'" -ErrorAction Stop).FullName)" } catch { }
    }
    $ti = (Get-Culture).TextInfo
    $nameFromText = {
        param($txt)
        $txt = "$txt".Trim()
        if (-not $txt) { return "" }
        if ($txt -match ',') { $txt = ($txt -split ',', 2)[1].Trim() }          # "Sobrenome, Nome"
        $first = ($txt -split '[\s._\-]+' | Where-Object { $_ })[0]
        if ($first) { return $ti.ToTitleCase($first.ToLower()) } else { return "" }
    }
    $first = if ($given) { $ti.ToTitleCase($given.Split(' ')[0].ToLower()) } else { & $nameFromText $display }
    if (-not $first) { $first = & $nameFromText $(if ($upn) { ($upn -split '@')[0] } else { $user }) }
    if (-not $display) { $display = $first }
    return @{ Type = $type; Display = $display; First = $first; Upn = $upn }
}

function Set-AZGreeting($info, [bool]$Log = $true) {
    if (-not $info -or -not $info.First) { return }
    $script:userInfo = $info
    $hello = "Ol$([char]0xE1), $($info.First)"
    $titleLabel.Text = "$($form.Text)   |   $hello$(if ($script:azVersionTag) { "   |   $($script:azVersionTag)" })"
    $tipoTxt = switch ($info.Type) { 'AD' { 'conta Active Directory' } 'Entra' { 'conta Entra ID' } default { 'conta local' } }
    if ($Log) { Update-Status "$hello! ($tipoTxt$(if ($info.Upn) { ": $($info.Upn)" }))" }
}

function Show-AZGreeting {
    # 1) imediato, sem rede: nome derivado do login; 2) refinado em segundo plano com o nome real do AD/Entra
    $ti = (Get-Culture).TextInfo
    $quickFirst = ($env:USERNAME -split '[._\-\s]+' | Where-Object { $_ })[0]
    if ($quickFirst) { Set-AZGreeting @{ Type = 'Local'; Display = $quickFirst; First = $ti.ToTitleCase($quickFirst.ToLower()); Upn = "" } $false }
    Start-AZAsync -Work $script:userNameWork -OnDone {
        param($r)
        if ($r -and $r.Count -gt 0) { Set-AZGreeting $r[0] $true }
    } -OnError { param($m) Update-Status "AVISO: não foi possível obter o nome do usuário ($m)." }
}
function Create-SingleWebShortcut {
    param(
        [string]$ShortcutName
    )
    $sInfo = $script:config.WebShortcuts | Where-Object { $_.Name -eq $ShortcutName }
    if (-not $sInfo) { throw "Configuração para o atalho '$ShortcutName' não encontrada." }
    $edgePaths = @((Join-Path ${env:ProgramFiles} "Microsoft\Edge\Application\msedge.exe"), (Join-Path ${env:ProgramFiles(x86)} "Microsoft\Edge\Application\msedge.exe"))
    $edgePath = $edgePaths | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $edgePath) { throw "Microsoft Edge não encontrado." }
    $desktopPath = [System.Environment]::GetFolderPath('Desktop'); $iconCachePath = Join-Path $env:LOCALAPPDATA "AZCorp\Icons"
    if (-not (Test-Path $iconCachePath)) { New-Item -Path $iconCachePath -ItemType Directory -Force | Out-Null }
    $shell = New-Object -ComObject WScript.Shell; $sUrl = $sInfo.Url; $sPath = Join-Path $desktopPath "$($sInfo.Name).lnk"
    $s = $shell.CreateShortcut($sPath); $s.TargetPath = $edgePath; $s.Arguments = "--app=$sUrl"; $s.IconLocation = "$edgePath,0"; [void]$s.Save()
    $iconUrl = $null; $uri = [System.Uri]$sUrl; $webClient = New-Object System.Net.WebClient; $webClient.Headers.Add("User-Agent", "Mozilla/5.0")
    try {
        $rootFaviconUrl = "$($uri.Scheme)://$($uri.Host)/favicon.ico"; $webClient.DownloadData($rootFaviconUrl); $iconUrl = $rootFaviconUrl
    } catch {
        $ddgUrl = "https://icons.duckduckgo.com/ip3/$($uri.Host).ico"; try { $webClient.DownloadData($ddgUrl); $iconUrl = $ddgUrl } catch {}
    }
    if ($iconUrl) {
         $iconDestPath = Get-And-Convert-ShortcutIcon -IconUrl $iconUrl -ShortcutName $sInfo.Name -IconCachePath $iconCachePath
        if ($iconDestPath -is [string] -and (Test-Path $iconDestPath)) {
            $s = $shell.CreateShortcut($sPath); $s.IconLocation = $iconDestPath; [void]$s.Save()
        }
    }
}

function Install-App($appInfo) {
    Update-Status "--> Verificando instalação do Chocolatey..."
    Ensure-ChocolateyIsInstalled | Out-Null
    Update-Status "--> Verificando conexão com a internet..."
    Test-NetConnectionSafe
    Update-Status "--> Executando: choco install $($appInfo.ChocoPackage)..."
    & "$env:ProgramData\chocolatey\bin\choco.exe" install $appInfo.ChocoPackage -y
    # Antes a falha do choco passava como "sucesso": agora o codigo de saida e verificado (1641/3010 = ok, reinicio pendente)
    if ($LASTEXITCODE -in @(1641, 3010)) { $script:rebootRequired = $true }
    elseif ($LASTEXITCODE -ne 0) { throw "A instalação de '$($appInfo.ChocoPackage)' falhou (código $LASTEXITCODE)." }

    if ($appInfo.Executable -and (-not [string]::IsNullOrEmpty($appInfo.Executable))) {
        Update-Status "--> Aguardando 5 segundos antes de tentar iniciar o aplicativo..."
        Start-Sleep -Seconds 5
        $exePath = Find-ExecutablePath -ExecutableName $appInfo.Executable
if ($exePath) {
            try {
                # Garante que estamos pegando apenas o primeiro resultado
                $firstPath = $exePath | Select-Object -First 1
                Update-Status "--> Iniciando $($appInfo.Name) em: $firstPath"
                Start-Process -FilePath $firstPath
            } catch {
                throw "Falha ao tentar iniciar o executável '$exePath'. Erro: $($_.Exception.Message.Trim())"
            }
        } else {
            Update-Status "AVISO: Não foi possível encontrar o executável '$($appInfo.Executable)' para iniciar o aplicativo automaticamente."
        }
    }
}
function Install-Softphone {
    Test-NetConnectionSafe
    $softphone = $script:config.Softphone
    $installerPath = Join-Path $env:TEMP "softphone_installer.exe"
    
    Update-Status "--> Baixando instalador do Softphone..."
    Download-File-Robust -Url $softphone.InstallerUrl -OutFile $installerPath
    
    # [REMOVIDO] Bloco de Validacao de Hash
    
    Update-Status "--> Iniciando instalação silenciosa do Softphone..."
    
    # Inicia o processo e captura o objeto do processo (-PassThru)
    $process = Start-Process -FilePath $installerPath -ArgumentList "/S" -PassThru
    
    if ($process) {
        Update-Status "--> Processo de instalação iniciado (PID: $($process.Id)). Aguardando conclusão..."
        
        # Aguarda ate 2 minutos (120.000 ms) pelo termino. 
        $exited = $process.WaitForExit(120000) 
        
        if ($exited) {
            Update-Status "--> Instalação finalizada com sucesso."
        } else {
            Update-Status "AVISO: O instalador excedeu o tempo limite de espera (possivelmente abriu o app). Continuando fluxo..."
        }
    } else {
        # Fallback caso o processo execute rapido demais para ser capturado
        Start-Sleep -Seconds 10
    }

    if ($softphone.Executable) {
        Update-Status "--> Verificando instalação..."
        Start-Sleep -Seconds 2
        $exePath = Find-ExecutablePath -ExecutableName $softphone.Executable
        if ($exePath) {
            $firstPath = $exePath | Select-Object -First 1
            Update-Status "--> Softphone detectado em: $firstPath"
            
            # Opcional: Inicia o app se ele ainda nao estiver rodando
            if (-not (Get-Process -Name ($softphone.Executable -replace ".exe","") -ErrorAction SilentlyContinue)) {
                 Start-Process -FilePath $firstPath
            }
        } else {
            Update-Status "AVISO: Executável do Softphone não encontrado após a instalação."
        }
    }
    Update-Status "--> Tarefa de instalação do Softphone concluída."
}

function Install-OneDrive {
    if (Get-Process -Name "OneDrive" -ErrorAction SilentlyContinue) { return "CANCELADO" }
    Test-NetConnectionSafe; $installerPath = Join-Path $env:TEMP "OneDriveSetup.exe"; Download-File-Robust -Url $script:config.OneDriveUrl -OutFile $installerPath
    Start-Process -FilePath $installerPath -Wait; Start-Process "$env:LOCALAPPDATA\Microsoft\OneDrive\OneDrive.exe" -ErrorAction SilentlyContinue
}

function Validate-And-Repair-OneDrive {
    function Test-OD { (Get-Process -Name "OneDrive" -EA SilentlyContinue) -and (Get-ChildItem -Path $env:USERPROFILE -Directory -Filter "OneDrive*" -EA SilentlyContinue) }
    function Wait-OD($t) { $sw = [System.Diagnostics.Stopwatch]::StartNew(); while ($sw.Elapsed.TotalSeconds -lt $t) { if (Test-OD) { $sw.Stop(); return $true }; Start-Sleep -Seconds 10 }; $sw.Stop(); return $false }
    function Find-OD($t=30) { $paths = @("$env:LOCALAPPDATA\Microsoft\OneDrive", "$env:ProgramFiles\Microsoft OneDrive", "$env:ProgramFiles(x86)\Microsoft OneDrive"); $sw = [System.Diagnostics.Stopwatch]::StartNew(); while ($sw.Elapsed.TotalSeconds -lt $t) { $exe = Get-ChildItem -Path $paths -Filter "OneDrive.exe" -Recurse -EA SilentlyContinue | Select -First 1; if ($exe) { $sw.Stop(); return $exe.FullName }; Start-Sleep -Seconds 5 }; $sw.Stop(); return $null }
    function Clean-OD { try { "OneDrive", "WINWORD", "EXCEL", "POWERPNT", "explorer" | % { Stop-Process-AndWait -processName $_ }; Get-ScheduledTask | ? { $_.TaskPath -like "\OneDrive*" } | % { Unregister-ScheduledTask -TaskName $_.TaskName -Confirm:$false -EA SilentlyContinue }; $regPaths = "HKCU:\Software\Microsoft\OneDrive", "HKLM:\SOFTWARE\Microsoft\OneDrive", "HKLM:\SOFTWARE\Policies\Microsoft\Windows\OneDrive"; $regPaths | ? { Test-Path $_ } | % { Remove-Item $_ -Recurse -Force -EA SilentlyContinue }; $runKeys = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run", "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"; foreach ($k in $runKeys) { if (Test-Path $k) { $key = Get-Item -Path $k; ($key.GetValueNames()) | % { if (($key.GetValue($_)) -is [string] -and ($key.GetValue($_)) -like "*OneDrive*") { Remove-ItemProperty -Path $k -Name $_ -Force -EA SilentlyContinue } } } }; $filePaths = "$env:LOCALAPPDATA\Microsoft\OneDrive", "$env:PROGRAMDATA\Microsoft OneDrive", "$env:APPDATA\Microsoft\OneDrive", "$env:ProgramFiles\Microsoft OneDrive", "$env:ProgramFiles(x86)\Microsoft OneDrive"; $filePaths | ? { Test-Path $_ } | % { Remove-Item $_ -Recurse -Force -EA SilentlyContinue }; Get-ChildItem -Path $env:USERPROFILE -Directory -Filter "OneDrive*" -EA SilentlyContinue | % { $bak = "$($_.Name)_BAK_$(Get-Date -f 'yyyyMMddHHmmss')"; try { Move-Item $_.FullName -Destination (Join-Path $env:USERPROFILE $bak) -Force -EA Stop } catch {} } } finally { if (-not (Get-Process -Name "explorer" -EA SilentlyContinue)) { Start-Process "explorer.exe" } } }
    if (Test-OD) { if (-not (Confirm-Action "O OneDrive parece estar funcional. Deseja mesmo assim executar a limpeza completa e reinstalar?")) { return "CANCELADO" } }
    Clean-OD; Start-Sleep -s 5; Test-NetConnectionSafe; $installerPath = Join-Path $env:TEMP "OneDriveSetup.exe"; Download-File-Robust -Url $script:config.OneDriveUrl -OutFile $installerPath; Start-Process -FilePath $installerPath -Wait
	$exePath = Find-OD; if (-not $exePath) { throw "OneDrive.exe não foi encontrado." }; Start-Process "explorer.exe" -ArgumentList "`"$exePath`""    if (-not (Wait-OD -t 120)) { $err = "Falha na validação pos-instalação."; if (-not (Get-Process -Name "OneDrive" -EA SilentlyContinue)) { $err += " Processo não ativo." }; if (-not (Get-ChildItem -Path $env:USERPROFILE -Directory -Filter "OneDrive*" -EA SilentlyContinue)) { $err += " Pasta não criada." }; throw $err }
}

function Disable-Telemetry {
    Stop-Service DiagTrack -EA SilentlyContinue
    Set-Service DiagTrack -StartupType Disabled
    $p = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"
    if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
    Set-ItemProperty -Path $p -Name "AllowTelemetry" -Value 0 -Type DWord -Force
}
function Adjust-For-Performance {
    $p1 = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
    Set-ItemProperty -Path $p1 -Name "VisualFXSetting" -Value 2 -Type DWord -Force
    $p2 = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Set-ItemProperty -Path $p2 -Name "TaskbarAnimations" -Value 0 -Type DWord -Force
    Set-ItemProperty -Path $p2 -Name "ListviewAlphaSelect" -Value 0 -Type DWord -Force
}

function Clean-Prefetch {
    $p = "$env:windir\Prefetch"
    if (Test-Path $p) {
        if (Get-ChildItem -Path $p -File) { Remove-Item -Path "$p\*" -Force -Recurse -EA SilentlyContinue }
    }
}

function Empty-RecycleBin {
    Clear-RecycleBin -Force -EA SilentlyContinue
}
function Disk-Cleanup {
    $p = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches"
    Get-ChildItem -Path $p | % { Set-ItemProperty -Path $_.PSPath -Name "StateFlags0001" -Value 2 -Type DWord -Force -EA SilentlyContinue }
    Start-Process "cleanmgr.exe" -ArgumentList "/sagerun:1" -Wait
}
function Clean-TempFiles {
    $files = @((Join-Path $env:TEMP "wallpaper.png"), (Join-Path $env:TEMP "softphone.exe"), (Join-Path $env:TEMP "OneDriveSetup.exe"))
    $files | % { if (Test-Path $_) { Remove-Item -Path $_ -Force -EA SilentlyContinue } }
}
function Install-TrendMicroAgent {
    param([string]$SubscriptionType, [string]$ActivationUrl)
    Start-Process $ActivationUrl
    $msg = "A página de download do Trend Micro foi aberta.`n`n1. Baixe o instalador (.msi) para a pasta de 'Downloads'.`n2. Aguarde o download ser concluído.`n3. Clique em 'OK' para continuar."
    [System.Windows.Forms.MessageBox]::Show($msg, "Ação Manual Necessária", "OK", "Information")
    $dlPath = Get-DownloadsPath
    $installer = Get-ChildItem -Path $dlPath -Filter "*.msi" | Sort-Object LastWriteTime -Descending | Select -First 1
    if (-not $installer) { throw "Nenhum .msi foi encontrado." }
    if (-not (Confirm-Action "Executar:`n$($installer.FullName)`n`nDeseja continuar?")) { throw "Cancelado." }
    Start-Process msiexec.exe -ArgumentList "/i `"$($installer.FullName)`" /qn" -Wait
}
function Get-InstalledApps { $apps = @{}; $paths = @("HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall", "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall", "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall"); foreach ($p in $paths) { Get-ChildItem -Path $p -EA SilentlyContinue | % { $name = $_.GetValue("DisplayName"); if ($name -and -not $apps.ContainsKey($name) -and $_.GetValue("SystemComponent") -ne 1) { $apps[$name] = $_ } } }; return $apps.Keys | Sort-Object }

function Get-DirectorySize-Formatted {
    param($InputObject)
    $totalSize = 0
    
    # Calculo iterativo (pilha) em vez de recursao de funcoes PowerShell: bem mais rapido em arvores grandes
    # e nao segue junctions/symlinks (evita ciclos infinitos e contagem duplicada).
    function Get-Size-Recursive($targetPath) {
        $sizeSum = [long]0
        $stack = New-Object System.Collections.Generic.Stack[string]
        $stack.Push($targetPath)
        while ($stack.Count -gt 0) {
            $current = $stack.Pop()
            try {
                $dirInfo = New-Object System.IO.DirectoryInfo($current)
                foreach ($file in $dirInfo.EnumerateFiles()) { $sizeSum += $file.Length }
                foreach ($dir in $dirInfo.EnumerateDirectories()) {
                    if (-not ($dir.Attributes -band [System.IO.FileAttributes]::ReparsePoint)) { $stack.Push($dir.FullName) }
                }
            } catch { }   # pasta bloqueada: ignora e segue
        }
        return $sizeSum
    }

    if ($InputObject -is [string] -or $InputObject -is [System.Management.Automation.PathInfo]) {
        $Path = [string]$InputObject
        
        # Suporte a wildcards no caminho raiz (ex: User Data\*\Cache)
        $resolvedPaths = $null
        try {
            $resolvedPaths = Resolve-Path $Path -ErrorAction SilentlyContinue
        } catch {}

        if ($resolvedPaths) {
            foreach ($rPath in $resolvedPaths) {
                if (Test-Path -LiteralPath $rPath.Path -PathType Container) {
                    $totalSize += Get-Size-Recursive -targetPath $rPath.Path
                } 
		elseif (Test-Path -LiteralPath $rPath.Path -PathType Leaf) {
                # CORREcaO: Adicionado '-ErrorAction Stop' para forcar o erro a cair no catch
                try { 
                    $totalSize += (Get-Item -LiteralPath $rPath.Path -ErrorAction Stop).Length 
                } catch {
                    # Arquivo sumiu ou esta bloqueado? Ignora e segue a vida.
                }
            }
        }
}
    }
    else { 
        $totalSize = $InputObject 
    }
	$sizeInBytes = [long]$totalSize
    if ($sizeInBytes -ge 1GB) { return @{ Bytes = $sizeInBytes; Formatted = "{0:N2} GB" -f ($sizeInBytes / 1GB) } }
    elseif ($sizeInBytes -ge 1MB) { return @{ Bytes = $sizeInBytes; Formatted = "{0:N2} MB" -f ($sizeInBytes / 1MB) } }
    elseif ($sizeInBytes -ge 1KB) { return @{ Bytes = $sizeInBytes; Formatted = "{0:N2} KB" -f ($sizeInBytes / 1KB) } }
    else { return @{ Bytes = $sizeInBytes; Formatted = "$sizeInBytes B" } }
}

function Select-SafeItemsOnly {
    param($TreeView)
    
    # Lista de termos que DEVEMOS LIMPAR na limpeza simples
    $safeKeywords = @("Cache", "Temp", "Temporary", "Lixeira", "Recycle", "Dump", "Relatorios", "Logs", "Download", "Shader", "GPU")
    
# Lista de termos que DEVEMOS EVITAR na limpeza simples (Protecao)
	$unsafeKeywords = @(
        "Cookies", "History", "Histórico", "Session", "Sessão", "Password", "Senha",
        "Backup", "Notepad\+\+", "LibreOffice", "Saved", "Salvo",
        "IconCache", "Miniaturas", "Explorer", "Fontes",
        "Form Data", "Login Data", "Web Data", "Local State", "Preferences"
    )
    $TreeView.BeginUpdate()
    
    # Funcao recursiva para percorrer os nos
    function Process-Nodes($nodes) {
        foreach ($node in $nodes) {
            $text = $node.Text
            $parentText = if ($node.Parent) { $node.Parent.Text } else { "" }
            
            # Verifica se e um no filho (item real)
            if ($node.Nodes.Count -eq 0) {
                $isSafe = $false
                
                # 1. Verifica se tem palavra-chave segura
                foreach ($safe in $safeKeywords) {
                    if ($text -match "(?i)$safe") { $isSafe = $true; break }
                }
                
                # 2. Verifica se tem palavra-chave PERIGOSA (Anula a seguranca)
                foreach ($unsafe in $unsafeKeywords) {
                    if ($text -match "(?i)$unsafe" -or $parentText -match "(?i)$unsafe") { 
                        $isSafe = $false; break 
                    }
                }
                
                # Regra especifica para Notepad++ Backup (Reforco)
                if ($parentText -match "Notepad\+\+" -and $text -match "Backup") { $isSafe = $false }

                $node.Checked = $isSafe
            }
            else {
                # Se for pasta pai, processa os filhos
                Process-Nodes $node.Nodes
                # Pai fica marcado apenas se todos os filhos estiverem
                if ($node.Nodes | Where-Object { $_.Checked }) { $node.Expand() }
            }
        }
    }

    Process-Nodes $TreeView.Nodes
    $TreeView.EndUpdate()
}
function Clean-SelectedFiles {
    # Desativa botoes
    $filesPanel.AnalyzeButton.Enabled = $false
    $filesPanel.SimpleCleanButton.Enabled = $false
    $filesPanel.DeepCleanButton.Enabled = $false
    $filesPanel.CleanNowButton.Enabled = $false

    $treeView = $filesPanel.Control

    function Get-CheckedChildNodes($nodeCollection) {
        foreach ($node in $nodeCollection) {
            if ($node.Nodes.Count -gt 0) { Get-CheckedChildNodes($node.Nodes) }
            elseif ($node.Checked) { $node }
        }
    }
    # Coleta apenas os objetos necessarios para o Job (Caminhos e Tipos)
    # Nao podemos passar TreeNodes para o Job, entao criamos uma lista de objetos simples
    $rawNodes = @(Get-CheckedChildNodes($treeView.Nodes))
    $cleanList = [System.Collections.ArrayList]::new()

    foreach ($node in $rawNodes) {
        if ($node.Tag -is [System.Collections.IDictionary]) {
            $details = $node.Tag
            $paths = if ($details.VerifiedPaths) { $details.VerifiedPaths } else { $details.Path }
            if ($paths) {
                $cleanList.Add(@{
                    Type = $details.Type
                    Paths = $paths
                    PreAction = if ($details.PreAction) { $details.PreAction.ToString() } else { $null }
                    PostAction = if ($details.PostAction) { $details.PostAction.ToString() } else { $null }
                    Action = if ($details.Action) { $details.Action.ToString() } else { $null }
                }) | Out-Null
            }
        }
    }

    if ($cleanList.Count -eq 0) { 
        Update-Status "Nenhum item selecionado."
        $filesPanel.AnalyzeButton.Enabled = $true; $filesPanel.SimpleCleanButton.Enabled = $true; $filesPanel.DeepCleanButton.Enabled = $true; $filesPanel.CleanNowButton.Enabled = $true
        return 
    }

    if (-not (Confirm-Action "Para apagar esses arquivos travados, o script fechara:`n- Navegadores`n- OneDrive e Office`n- Windows Explorer`n`nDeseja continuar?")) { 
        $filesPanel.AnalyzeButton.Enabled = $true; $filesPanel.SimpleCleanButton.Enabled = $true; $filesPanel.DeepCleanButton.Enabled = $true; $filesPanel.CleanNowButton.Enabled = $true
        return 
    }

    # ==============================================================================
    # PREPARACAO: Fechar Apps (Interface Principal)
    # ==============================================================================
    $appsToRestart = [System.Collections.Generic.HashSet[string]]::new()
    $criticalProcesses = @("OneDrive", "msedge", "chrome", "opera", "brave", "firefox", "Teams", "msteams", "Discord", "Spotify")
    
    foreach ($procName in $criticalProcesses) {
        $p = Get-Process -Name $procName -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($p -and $p.Path) { $appsToRestart.Add($p.Path) | Out-Null }
    }

    Update-Status "Finalizando processos e Explorer para liberar arquivos..."
    $edgeBlockers = @("msedge", "msedgewebview2", "MicrosoftEdgeSH", "SearchHost")
    foreach ($proc in $edgeBlockers) { Stop-Process -Name $proc -Force -ErrorAction SilentlyContinue }
    Stop-Service "FontCache" -Force -ErrorAction SilentlyContinue
    Stop-Process -Name "explorer" -Force -ErrorAction SilentlyContinue
    
    [System.Windows.Forms.Application]::DoEvents()
    Start-Sleep -Seconds 2

    # ==============================================================================
    # EXECUCAO ASSINCRONA (JOB) PARA NAO TRAVAR A TELA
    # ==============================================================================
    Update-Status ">> Iniciando Limpeza em Segundo Plano..."
    
    $jobBlock = {
        param($ItemsToClean)
        
        function Log($msg) { Write-Output "LOG:$msg" }

        # Apaga arquivo a arquivo (sem Remove-Item -Recurse nem cmd): nunca segue atalhos/junctions, pula o que esta em uso,
        # informa o andamento a cada 3 s e guarda o MOTIVO de cada falha.
        $script:st = @{ Files = 0; Bytes = 0L; Fail = 0; Reasons = @{}; Sample = New-Object System.Collections.ArrayList; Last = [Diagnostics.Stopwatch]::StartNew() }
        function Add-Fail($path, $ex) {
            $e = if ($ex.InnerException) { $ex.InnerException } else { $ex }
            $why = if ($e -is [UnauthorizedAccessException]) { 'sem permissão' } elseif ($e -is [IO.IOException] -and $e.Message -match 'being used|sendo usado|outro processo|another process') { 'em uso por outro programa' } else { $e.Message.Trim() }
            $script:st.Fail++
            $script:st.Reasons[$why] = 1 + [int]$script:st.Reasons[$why]
            if ($script:st.Sample.Count -lt 8) { [void]$script:st.Sample.Add("$path -> $why") }
        }
        function Remove-OneFile($f) {
            try {
                $fi = New-Object IO.FileInfo($f)
                $len = $fi.Length
                if ($fi.IsReadOnly) { $fi.IsReadOnly = $false }
                $fi.Delete()
                $script:st.Files++; $script:st.Bytes += $len
            } catch { Add-Fail $f $_.Exception }
        }
        function Remove-AZTree($root) {
            $stack = New-Object System.Collections.Generic.Stack[string]; $stack.Push($root)
            $dirs = New-Object System.Collections.Generic.List[string]
            while ($stack.Count -gt 0) {
                $d = $stack.Pop()
                if ($script:st.Last.Elapsed.TotalSeconds -ge 3) {
                    Log ("     ... {0} arquivo(s) apagados ({1:N0} MB), {2} ignorado(s); em: {3}" -f $script:st.Files, ($script:st.Bytes / 1MB), $script:st.Fail, $d)
                    $script:st.Last.Restart()
                }
                try { $entries = @((New-Object IO.DirectoryInfo($d)).GetFileSystemInfos()) } catch { Add-Fail $d $_.Exception; continue }
                foreach ($en in $entries) {
                    $isDir = [bool]($en.Attributes -band [IO.FileAttributes]::Directory)
                    if ($isDir) {
                        if ($en.Attributes -band [IO.FileAttributes]::ReparsePoint) { try { [IO.Directory]::Delete($en.FullName, $false) } catch { Add-Fail $en.FullName $_.Exception } }
                        else { $stack.Push($en.FullName); $dirs.Add($en.FullName) }
                    } else {
                        Remove-OneFile $en.FullName
                        if ($script:st.Last.Elapsed.TotalSeconds -ge 3) {
                            Log ("     ... {0} arquivo(s) apagados ({1:N0} MB), {2} ignorado(s); em: {3}" -f $script:st.Files, ($script:st.Bytes / 1MB), $script:st.Fail, $d)
                            $script:st.Last.Restart()
                        }
                    }
                }
            }
            for ($i = $dirs.Count - 1; $i -ge 0; $i--) { try { [IO.Directory]::Delete($dirs[$i], $false) } catch { } }   # pasta com item em uso fica
        }

        foreach ($item in $ItemsToClean) {
            try {
                # Pre-Action
                if ($item.PreAction) { Invoke-Expression $item.PreAction }

                # File Removal
                if ($item.Paths) {
                    foreach ($p in $item.Paths) {
                        $targetPath = $ExecutionContext.InvokeCommand.ExpandString($p)
                        if (-not (Test-Path $targetPath)) { continue }

                        Log " ... Apagando: $targetPath"
                        $before = @{ F = $script:st.Files; B = $script:st.Bytes; X = $script:st.Fail }

                        if ($item.Type -eq "FolderContent" -and (Test-Path -LiteralPath $targetPath -PathType Container)) {
                            # Apaga somente o CONTEUDO: a pasta (e suas ACLs originais) e preservada.
                            Remove-AZTree $targetPath
                        } else {
                            # File/Action: o caminho pode conter curingas (ex.: Minidump\*), entao -Path e intencional.
                            foreach ($m in @(Get-Item -Path $targetPath -Force -ErrorAction SilentlyContinue)) {
                                if ($m.PSIsContainer) {
                                    if (-not ($m.Attributes -band [IO.FileAttributes]::ReparsePoint)) { Remove-AZTree $m.FullName }
                                    try { [IO.Directory]::Delete($m.FullName, $false) } catch { }
                                } else { Remove-OneFile $m.FullName }
                            }
                        }
                        Log ("     {0} arquivo(s) apagado(s), {1:N1} MB, {2} ignorado(s)." -f ($script:st.Files - $before.F), (($script:st.Bytes - $before.B) / 1MB), ($script:st.Fail - $before.X))
                    }
                }

                # Actions e Post-Actions
                if ($item.Action) { Invoke-Expression $item.Action }
                if ($item.PostAction) { Invoke-Expression $item.PostAction }

            } catch {
                Log "ERRO ao processar item: $($_.Exception.Message)"
            }
        }

        Log ("RESUMO: {0} arquivo(s) apagado(s), {1:N0} MB liberados, {2} não apagado(s)." -f $script:st.Files, ($script:st.Bytes / 1MB), $script:st.Fail)
        if ($script:st.Fail -gt 0) {
            Log ("   Motivos: " + (($script:st.Reasons.GetEnumerator() | Sort-Object Value -Descending | ForEach-Object { "$($_.Value)x $($_.Key)" }) -join ' | '))
            foreach ($s in $script:st.Sample) { Log "   ex.: $s" }
        }
    }

    $cleanupJob = Start-Job -ScriptBlock $jobBlock -ArgumentList (,$cleanList)
    
    # Loop de espera ativo que mantem a interface responsiva
    $silence = [Diagnostics.Stopwatch]::StartNew(); $nextWarn = 30; $lastLine = "iniciando"
    while ($cleanupJob.State -eq 'Running') {
        $results = Receive-Job -Job $cleanupJob
        if ($results) {
            foreach ($line in $results) {
                if ($line -like "LOG:*") { Update-Status $line.Substring(4); $lastLine = $line.Substring(4).Trim() }
            }
            $silence.Restart(); $nextWarn = 30
        } elseif ($silence.Elapsed.TotalSeconds -ge $nextWarn) {
            # sem novidade: diz onde parou (um arquivo/servico pode estar travando) e desiste depois de 10 min
            Update-Status "AVISO: sem resposta há $([int]$silence.Elapsed.TotalSeconds) s. Último passo: $lastLine"
            $nextWarn += 30
            if ($silence.Elapsed.TotalMinutes -ge 10) { Update-Status "ERRO: limpeza interrompida após 10 min sem resposta em: $lastLine"; Stop-Job -Job $cleanupJob; Start-Service wuauserv, DoSvc -ErrorAction SilentlyContinue; break }
        }
        [System.Windows.Forms.Application]::DoEvents()
        Start-Sleep -Milliseconds 200
    }
    
    # Pega o restante dos logs
    Receive-Job -Job $cleanupJob | ForEach-Object { if ($_ -like "LOG:*") { Update-Status $_.Substring(4) } }
    Remove-Job $cleanupJob -Force

    # ==============================================================================
    # RESTAURACAO
    # ==============================================================================
    Update-Status "--> Etapa Final 1/3: Restaurando Explorer..."
    Gerenciar-Explorer -Acao "Restaurar"
    Start-Sleep -Seconds 3

    Update-Status "--> Etapa Final 2/3: Reabrindo aplicativos..."
    if ($appsToRestart.Count -gt 0) {
        foreach ($appPath in $appsToRestart) {
            $appName = $appPath | Split-Path -Leaf
            if ($appName -match "setup|update|helper") { continue }
            if ($appName -eq "OneDrive.exe") {
                Start-Process "explorer.exe" -ArgumentList "`"$appPath`"" -ErrorAction SilentlyContinue
            } else {
                Start-Process -FilePath $appPath -ErrorAction SilentlyContinue
            }
        }
    }

    Update-Status "--> Etapa Final 3/3: Re-calculando espaço..."
    Analyze-CleanableFiles
    Update-Status "--> Limpeza concluída com sucesso."
}

function Analyze-CleanableFiles {
    $filesPanel.AnalyzeButton.Enabled = $false
    
    # --- CORREcaO: Referência aos novos botoes ---
    $filesPanel.SimpleCleanButton.Enabled = $false
    $filesPanel.DeepCleanButton.Enabled = $false
    # ---------------------------------------------
    
    $filesPanel.Control.Nodes.Clear()

    Run-Task "Análise Profunda de Arquivos" {
        
        $filesPanel.Control.BeginUpdate()
        $foundItems = [System.Collections.Generic.List[object]]::new()
        
        try {
            # --- ETAPA 1: Itens do Sistema (Otimizado) ---
            $systemCleanOptions = [ordered]@{
                "Esvaziar Lixeira" = @{ Type = "Action"; Action = [scriptblock]{ Clear-RecycleBin -Force -ErrorAction SilentlyContinue }; GetSize = [scriptblock]{ try { return ((New-Object -ComObject Shell.Application).NameSpace(0x0a).Items() | Measure-Object -Property Size -Sum -ErrorAction Stop).Sum } catch { return 0 } } }
                
                "Arquivos Temporários do Sistema" = @{ Type = "FolderContent"; Path = @("$env:TEMP", "$env:windir\Temp") }
                
                "OneDrive (Arquivos de cache)" = @{ 
                    Type = "FolderContent"; 
                    Path = @("$env:LOCALAPPDATA\Microsoft\OneDrive\cache\qmlcache", "$env:LOCALAPPDATA\Microsoft\OneDrive\logs");
                    Processes = @("OneDrive") 
                }
                
                "Windows Update (Downloads Antigos)" = @{ Type = "FolderContent"; Path = @("$env:windir\SoftwareDistribution\Download"); PreAction = { Stop-Service wuauserv -Force -EA SilentlyContinue }; PostAction = { Start-Service wuauserv -EA SilentlyContinue } }
                
                "Relatorios de Erro (WER)" = @{ Type = "FolderContent"; Path = @("$env:ProgramData\Microsoft\Windows\WER\ReportArchive", "$env:ProgramData\Microsoft\Windows\WER\ReportQueue", "$env:LOCALAPPDATA\Microsoft\Windows\WER\ReportArchive", "$env:LOCALAPPDATA\Microsoft\Windows\WER\ReportQueue") }
                
                "Despejos de Memória (Memory Dumps)" = @{ Type = "File"; Path = @("$env:windir\Minidump\*", "$env:windir\MEMORY.DMP") }
                
                "Cache do DirectX Shader" = @{ Type = "FolderContent"; Path = @("$env:LOCALAPPDATA\D3DSCache") }
                
                "Cache de Fontes do Windows" = @{ Type = "File"; Path = @("$env:LOCALAPPDATA\Microsoft\Windows\Fonts\*.dat"); PreAction = { Stop-Service FontCache -Force -EA SilentlyContinue }; PostAction = { Start-Service FontCache -EA SilentlyContinue } }
                
                "Cache de Miniaturas (IconCache)" = @{ Type = "File"; Path = @("$env:LOCALAPPDATA\IconCache.db"); PreAction = { Stop-Process -Name explorer -Force -EA SilentlyContinue }; PostAction = { Start-Process explorer } }
                
                "Cache DNS" = @{ Type = "Action"; Action = [scriptblock]{ ipconfig /flushdns }; GetSize = { return 0 } }
                
                "Cache de Otimização de Entrega" = @{ Type = "FolderContent"; Path = @("$env:windir\SoftwareDistribution\DeliveryOptimization"); PreAction = { Stop-Service DoSvc -Force -EA SilentlyContinue }; PostAction = { Start-Service DoSvc -EA SilentlyContinue } }
                
                # --- OTIMIZACAO AQUI: Uso de .NET puro em vez de wevtutil.exe ---
                "Registros de Eventos (Logs)" = @{ 
                    Type = "Action"; 
                    Action = [scriptblock]{ 
                        try {
                            $session = [System.Diagnostics.Eventing.Reader.EventLogSession]::GlobalSession
                            # O log de Seguranca e preservado (trilha de auditoria corporativa).
                            $session.GetLogNames() | Where-Object { $_ -ne "Security" } | ForEach-Object {
                                try { $session.ClearLog($_) } catch {}
                            }
                        } catch {}
                    }; 
                    GetSize = { try { return (Get-ChildItem -Path "$env:windir\System32\winevt\Logs" -Filter "*.evtx" -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum } catch { return 0 } } 
                }
                # ----------------------------------------------------------------
                
                "Dados do Prefetch" = @{ Type = "FolderContent"; Path = @("$env:windir\Prefetch") }
                
                "Cache do Chocolatey" = @{ Type = "FolderContent"; Path = @("$env:ProgramData\chocolatey\temp", "$env:ProgramData\chocolatey\downloads") }
            }

            # --- LOGICA DE PROGRESSO ---
            $db = $script:config.CacheDatabase
            $totalChecks = $systemCleanOptions.Count + $db.Count
            $checksDone = 0

            # Analise de Sistema
            foreach ($option in $systemCleanOptions.GetEnumerator()) {
                $checksDone++
                $percent = [int](($checksDone / $totalChecks) * 100)
                Update-Status "[$percent%] Analisando (Sistema): $($option.Name)..."

                $optionName = $option.Name; $optionDetails = $option.Value; $totalSize = 0
                
                $sysProcesses = if ($optionDetails.ContainsKey("Processes")) { $optionDetails.Processes } else { $null }

                if ($optionDetails.ContainsKey("GetSize")) { $totalSize = try { & $optionDetails.GetSize } catch { 0 } }
                elseif ($optionDetails.Path) {
                    foreach ($pathPattern in $optionDetails.Path) {
                        $resolvedPaths = try { $ExecutionContext.InvokeCommand.ExpandString($pathPattern) | ForEach-Object { Resolve-Path -Path $_ -ErrorAction SilentlyContinue } } catch { $null }
                        foreach ($path in $resolvedPaths) { 
                            if (Test-Path -LiteralPath $path) { 
                                $pathSize = Get-DirectorySize-Formatted $path
                                if ($pathSize.Bytes -gt 0) { $totalSize += $pathSize.Bytes }
                            } 
                        }
                    }
                }
                if ($totalSize -gt 0 -or $optionDetails.Type -eq "Action") {
                    $optionDetails.Size = $totalSize
                    $foundItems.Add([pscustomobject]@{ Group = "Sistema e Windows"; ItemName = $optionName; Details = $optionDetails; Processes = $sysProcesses })
                }
            }

            # --- ETAPA 2: Analise de Apps ---
            foreach ($appEntry in $db.GetEnumerator()) {
                $appName = $appEntry.Name
                $appData = $appEntry.Value
                $checksDone++
                $percent = [int](($checksDone / $totalChecks) * 100)
                Update-Status "[$percent%] Verificando vestigios: $appName..."

                $appProcesses = if ($appData.ContainsKey("Processes")) { $appData.Processes } else { @() }
                
                foreach ($cacheType in $appData.GetEnumerator()) {
                    if ($cacheType.Name -eq "Processes") { continue }
                    $details = $cacheType.Value; $totalCacheSize = 0
                    
                    $validPaths = [System.Collections.Generic.List[string]]::new()
                    if ($details.Path) {
                        foreach ($rawPath in $details.Path) {
                            try {
                                $expandedPath = $ExecutionContext.InvokeCommand.ExpandString($rawPath)
                                if (Test-Path $expandedPath) {
                                    $pathSize = Get-DirectorySize-Formatted $expandedPath
                                    if ($pathSize.Bytes -gt 0) {
                                        $totalCacheSize += $pathSize.Bytes
                                        $validPaths.Add($expandedPath) | Out-Null
                                    }
                                }
                            } catch {}
                        }
                    }

                    if ($totalCacheSize -gt 0) {
                        $details.Size = $totalCacheSize
                        $details.VerifiedPaths = $validPaths 
                        $foundItems.Add([pscustomobject]@{ Group = $appName; ItemName = $cacheType.Name; Details = $details; Processes = $appProcesses })
                    }
                }
            }

            # --- ETAPA 3: Popular a interface ---
            if ($foundItems.Count -eq 0) {
                Update-Status "Nenhum arquivo para limpeza foi encontrado."
} else {
                # --- [LOGICA DE ORDENACAO E EXIBICAO] ---
                # 1. Agrupa os itens brutos
                $groupedRaw = $foundItems | Group-Object -Property Group
				# 2. Calcula o tamanho total de CADA grupo antecipadamente
                # CORRECAO: Usamos ForEach-Object para extrair o valor antes de somar,
                # pois o Measure-Object nao le propriedades aninhadas (Details.Size) diretamente.
                $processedGroups = $groupedRaw | Select-Object *, @{
                    Name = 'GroupTotalSize';
                    Expression = { 
                        ($_.Group | ForEach-Object { 
                            if ($_.Details -and $_.Details.ContainsKey('Size')) { [long]$_.Details.Size } else { 0 } 
                        } | Measure-Object -Sum).Sum 
                    }
                }
                # 3. Aplica a Ordenacao Baseada no Filtro
                $sortMode = $filesPanel.SortBox.SelectedItem
                
                # Se nada estiver selecionado ou for o padrao, usa Tamanho
                if ([string]::IsNullOrWhiteSpace($sortMode) -or $sortMode -like "*Tamanho*") {
                    # MODO TAMANHO (Maior > Menor)
                    $groupedItems = $processedGroups | Sort-Object GroupTotalSize -Descending

                    # Ordena tambem os FILHOS (Maior > Menor)
                    foreach ($g in $groupedItems) {
                        $g.Group = $g.Group | Sort-Object -Property { $_.Details.Size } -Descending
                    }
                } else {
                    # MODO NOME (A-Z)
                    $groupedItems = $processedGroups | Sort-Object Name
                    
                    # Ordena os FILHOS (A-Z)
                    foreach ($g in $groupedItems) {
                        $g.Group = $g.Group | Sort-Object ItemName
                    }
                }
                
                # 4. Construcao da Arvore Visual
                foreach ($group in $groupedItems) {
                    # Formata o tamanho total do grupo para exibicao no Pai
                    $parentFormattedSize = (Get-DirectorySize-Formatted $group.GroupTotalSize).Formatted
                    
                    # Cria o no Pai com Nome + Tamanho
                    $parentNode = New-Object System.Windows.Forms.TreeNode("$($group.Name) ($parentFormattedSize)")
                    
                    # Preserva a tag de processos (Kill Switch) se existir no primeiro item
                    if ($group.Group[0].Processes) { $parentNode.Tag = $group.Group[0].Processes }
                    
                    foreach ($item in $group.Group) {
                        $childFormattedSize = (Get-DirectorySize-Formatted $item.Details.Size).Formatted
                        $childNode = New-Object System.Windows.Forms.TreeNode("$($item.ItemName) ($childFormattedSize)")
                        $childNode.Tag = $item.Details
                        
                        # Garante que os processos passem para o filho se necessario
                        if ($item.Processes) { 
                            if ($item.Details -is [System.Collections.IDictionary]) {
                                $item.Details['Processes'] = $item.Processes
                            }
                        }
                        
                        $parentNode.Nodes.Add($childNode) | Out-Null
                    }
                    $filesPanel.Control.Nodes.Add($parentNode) | Out-Null
                }
                
                Update-Status "$($filesPanel.Control.Nodes.Count) categorias com arquivos para limpeza encontradas."

				$filesPanel.SimpleCleanButton.Enabled = $true
                $filesPanel.DeepCleanButton.Enabled = $true
                $filesPanel.CleanNowButton.Enabled = $true  # Habilita o botao de acao                
				
                $filesPanel.Control.ExpandAll()
                # Marca tudo como padrao
                $filesPanel.Control.Nodes | ForEach-Object { $_.Checked = $true; $_.Nodes | ForEach-Object { $_.Checked = $true } }
                
                # Garante que o topo da lista esteja visivel
                if ($filesPanel.Control.Nodes.Count -gt 0) { $filesPanel.Control.Nodes[0].EnsureVisible() }
            }
        }
        catch { Update-Status "ERRO CRÍTICO durante a análise de arquivos: $($_.Exception.Message)" }
        finally { $filesPanel.Control.EndUpdate() }
    }
    $filesPanel.AnalyzeButton.Enabled = $true
}

function Run-SFC-Scan {
    Update-Status "Verificação SFC: Preparando para iniciar o processo..."
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = "sfc.exe"
    $psi.Arguments = "/scannow"
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8 # Garante a codificacao correta

    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $psi

    # Cria blocos de acao para lidar com a saida em tempo real
    $outputAction = {
        if (-not [string]::IsNullOrWhiteSpace($EventArgs.Data)) {
            $line = $EventArgs.Data
            if ($line -match '(\d+) percent complete') {
                $percent = $matches[1]
                Update-Status "Verificação SFC... $percent% concluída."
            } else {
                Update-Status "SFC: $line"
            }
        }
    }
    $errorAction = { if (-not [string]::IsNullOrWhiteSpace($EventArgs.Data)) { Update-Status "SFC (ERRO): $($EventArgs.Data)" } }

    # Registra os eventos para capturar a saida
    $outputEvent = Register-ObjectEvent -InputObject $process -EventName "OutputDataReceived" -Action $outputAction
    $errorEvent = Register-ObjectEvent -InputObject $process -EventName "ErrorDataReceived" -Action $errorAction

    try {
        $process.Start() | Out-Null
        $process.BeginOutputReadLine()
        $process.BeginErrorReadLine()
        $process.WaitForExit()
    } finally {
        # Limpa os eventos registrados
        Unregister-Event -SubscriptionId $outputEvent.Id
        Unregister-Event -SubscriptionId $errorEvent.Id
    }

    if ($process.ExitCode -ne 0) {
        Update-Status "SFC encontrou problemas ou não pode ser executado. Verifique o log acima para detalhes."
        throw "SFC.exe finalizou com código de erro: $($process.ExitCode)"
    } else {
        Update-Status "Verificação SFC concluída sem erros de integridade."
    }
}
function Run-DISM-Repair {
    Test-NetConnectionSafe
    Update-Status "Reparo DISM: Preparando para iniciar o processo..."
    
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = "dism.exe"
    $psi.Arguments = "/Online /Cleanup-Image /RestoreHealth"
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8

    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $psi

    $outputAction = {
        if (-not [string]::IsNullOrWhiteSpace($EventArgs.Data)) {
            $line = $EventArgs.Data
            if ($line -match '(\d{1,3}\.\d+)%') {
                $percent = $matches[1]
                Update-Status "Reparo DISM... $percent% concluído."
            } 
            elseif ($line -like '*[=]*' -or $line -like '*%*') {
                Update-Status "DISM: $line"
            }
        }
    }
    $errorAction = { if (-not [string]::IsNullOrWhiteSpace($EventArgs.Data)) { Update-Status "DISM (ERRO): $($EventArgs.Data)" } }

    $outputEvent = Register-ObjectEvent -InputObject $process -EventName "OutputDataReceived" -Action $outputAction
    $errorEvent = Register-ObjectEvent -InputObject $process -EventName "ErrorDataReceived" -Action $errorAction

    try {
        $process.Start() | Out-Null
        $process.BeginOutputReadLine()
        $process.BeginErrorReadLine()
        $process.WaitForExit()
    } finally {
        Unregister-Event -SubscriptionId $outputEvent.Id
        Unregister-Event -SubscriptionId $errorEvent.Id
    }

    if ($process.ExitCode -ne 0) {
        Update-Status "DISM falhou ou encontrou erros. Verifique o log acima para detalhes."
        throw "DISM.exe finalizou com código de erro: $($process.ExitCode)"
    } else {
        Update-Status "Reparo DISM concluído com sucesso."
    }
}
function Run-Chkdsk {
    if (-not (Confirm-Action "Agendar verificação de disco na próxima reinicialização?")) { return "CANCELADO" }
    chkdsk C: /f /r
    fsutil dirty set C:
    $script:rebootRequired = $true
}
function Flush-DNS-Cache {
    ipconfig /flushdns
}
function Reset-Winsock {
    netsh winsock reset
    $script:rebootRequired = $true
}
