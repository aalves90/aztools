# --- Chocolatey: consultas de versao (usadas pela UI e por tarefas em segundo plano) ---
function Invoke-NativeCapture {
    # Executa um programa externo capturando a saida, SEM travar a interface e com TIMEOUT
    # (um 'choco' preso por rede ruim nao congela mais o AZTools). Retorna {ExitCode, Lines}.
    param([string]$FilePath, [string[]]$Arguments = @(), [int]$TimeoutSec = 180, [hashtable]$Environment = @{})
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $FilePath
    $psi.Arguments = (($Arguments | ForEach-Object { if ("$_" -eq '' -or "$_" -match '[\s"]') { '"' + ("$_" -replace '"', '\"') + '"' } else { "$_" } }) -join ' ')
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.CreateNoWindow = $true
    $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
    foreach ($ek in $Environment.Keys) { $psi.EnvironmentVariables["$ek"] = "$($Environment[$ek])" }
    $p = [System.Diagnostics.Process]::Start($psi)
    $outTask = $p.StandardOutput.ReadToEndAsync()
    $errTask = $p.StandardError.ReadToEndAsync()
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    while (-not $p.HasExited) {
        if ($sw.Elapsed.TotalSeconds -gt $TimeoutSec) {
            try { $p.Kill() } catch {}
            throw "Tempo limite excedido ($TimeoutSec s) executando '$([System.IO.Path]::GetFileName($FilePath)) $($Arguments -join ' ')'."
        }
        try { [System.Windows.Forms.Application]::DoEvents() } catch {}   # em job nao ha formulario: ignora
        Start-Sleep -Milliseconds 100
    }
    $p.WaitForExit()
    return [pscustomobject]@{ ExitCode = $p.ExitCode; Lines = @($outTask.Result -split "\r?\n" | Where-Object { $_ -ne '' }); ErrLines = @($errTask.Result -split "\r?\n" | Where-Object { $_ -ne '' }) }
}

function Get-ChocoOutdatedList {
    # Retorna objetos {Name, Current, Available} dos pacotes com versao nova disponivel.
    $chocoExe = "$env:ProgramData\chocolatey\bin\choco.exe"
    if (-not (Test-Path $chocoExe)) { return @() }
    $list = New-Object System.Collections.Generic.List[object]
    try {
        $r = Invoke-NativeCapture -FilePath $chocoExe -Arguments @('outdated', '-r', '--ignore-pinned') -TimeoutSec 240
        foreach ($line in $r.Lines) {
            $parts = "$line".Split('|')
            if ($parts.Count -ge 3 -and $parts[0] -and $parts[1] -match '^\d') {
                $list.Add([pscustomobject]@{ Name = $parts[0]; Current = $parts[1]; Available = $parts[2] })
            }
        }
    } catch { Update-Status "AVISO: falha ao consultar 'choco outdated': $($_.Exception.Message)" }
    return $list.ToArray()
}

function Get-ChocoInstalledMap {
    # Retorna hashtable pacote -> versao instalada (somente pacotes do Chocolatey).
    $map = @{}
    $chocoExe = "$env:ProgramData\chocolatey\bin\choco.exe"
    if (-not (Test-Path $chocoExe)) { return $map }
    try {
        $r = Invoke-NativeCapture -FilePath $chocoExe -Arguments @('list', '--local-only', '-r') -TimeoutSec 120
        foreach ($line in $r.Lines) {
            $p = "$line".Split('|')
            if ($p.Count -ge 2 -and $p[0]) { $map[$p[0].ToLower()] = $p[1] }
        }
    } catch { Update-Status "AVISO: falha ao listar pacotes do Chocolatey: $($_.Exception.Message)" }
    return $map
}

function Search-ChocoPackages {
    # Busca pacotes no repositorio do Chocolatey (usada no dialogo "Adicionar Software")
    param([string]$Term)
    $chocoExe = "$env:ProgramData\chocolatey\bin\choco.exe"
    if (-not (Test-Path $chocoExe)) { throw "Chocolatey não está instalado." }
    if ($Term -notmatch '^[\w\.\- ]{2,60}$') { throw "Termo de busca inválido." }
    $r = Invoke-NativeCapture -FilePath $chocoExe -Arguments @('search', $Term, '-r', '--limit-output', '--page-size', '25') -TimeoutSec 60
    foreach ($line in $r.Lines) {
        $p = "$line".Split('|')
        if ($p.Count -ge 2 -and $p[0] -and $p[1] -match '^\d') { [pscustomobject]@{ Id = $p[0]; Version = $p[1] } }
    }
}

function Report-ChocoUpdates {
    Update-Status "--> Consultando novas versões no Chocolatey (pode levar alguns segundos)..."
    if (-not (Test-Path "$env:ProgramData\chocolatey\bin\choco.exe")) { throw "Chocolatey não está instalado." }
    $outdated = @(Get-ChocoOutdatedList)
    if ($outdated.Count -eq 0) {
        Update-Status "--> Todos os aplicativos gerenciados pelo Chocolatey estão atualizados."
        return
    }
    Update-Status "--> $($outdated.Count) aplicativo(s) com nova versão disponível:"
    foreach ($o in $outdated) { Update-Status "    - $($o.Name): $($o.Current) -> $($o.Available)" }
}

function Update-AllChocoApps {
    Ensure-ChocolateyIsInstalled | Out-Null
    $chocoExe = "$env:ProgramData\chocolatey\bin\choco.exe"
    Update-Status "--> Executando: choco upgrade all (pode demorar)..."
    & $chocoExe upgrade all -y -r --ignore-pinned | ForEach-Object { if ($_) { Update-Status "    $_" } }
    # 0 = ok; 1641/3010 = ok com reinicializacao pendente
    if ($LASTEXITCODE -in @(1641, 3010)) { $script:rebootRequired = $true }
    elseif ($LASTEXITCODE -ne 0) { throw "choco upgrade all terminou com código $LASTEXITCODE." }
    Update-Status "--> Atualização de todos os aplicativos concluída."
}

function Set-ChocoScanResult($installedMap, $outdated) {
    # Aplica o resultado do 'choco list/outdated' na interface (thread da interface)
    $script:chocoInstalledMap = if ($installedMap) { $installedMap } else { @{} }
    $script:chocoOutdatedMap = @{}
    $outdated = @($outdated)
    $warn = Get-AZSemanticColor 'Warn'
    $chocoUpdatesListView.BeginUpdate()
    try {
        $chocoUpdatesListView.Items.Clear()
        $rows = New-Object System.Collections.Generic.List[System.Windows.Forms.ListViewItem]
        $i = 1
        foreach ($o in $outdated) {
            $script:chocoOutdatedMap[$o.Name.ToLower()] = $o.Available
            $item = New-Object System.Windows.Forms.ListViewItem($i.ToString())
            [void]$item.SubItems.Add($o.Name); [void]$item.SubItems.Add($o.Current); [void]$item.SubItems.Add($o.Available)
            $item.ForeColor = $warn
            $item.Checked = $true
            $rows.Add($item)
            $i++
        }
        $chocoUpdatesListView.Items.AddRange($rows.ToArray())
    } finally { $chocoUpdatesListView.EndUpdate() }
    $chocoUpdatesListView.AutoResizeColumns(1)
    if ($outdated.Count -gt 0) {
        $chocoUpdatesGroup.Text = "Aplicativos Gerenciados (Chocolatey) - $($outdated.Count) com nova versão"
        Update-Status "--> $($outdated.Count) aplicativo(s) com nova versão disponível (marcados para atualizar)."
        $updateAllChocoButton.Enabled = $true
    } else {
        $chocoUpdatesGroup.Text = "Aplicativos Gerenciados (Chocolatey) - tudo atualizado"
        Update-Status "--> Todos os aplicativos gerenciados pelo Chocolatey estão atualizados."
    }
}

function Scan-OutdatedChocoApps {
    # Versao sincrona (usada por tarefas); botao e carregamento da aba usam a versao assincrona.
    $scanChocoButton.Enabled = $false
    $updateChocoButton.Enabled = $false
    $updateAllChocoButton.Enabled = $false
    Show-LoadingOverlay -Message "Verificando Atualizações Chocolatey..."
    try {
        $chocoUpdatesListView.Items.Clear()
        Run-Task "Verificar Desatualizados (Choco)" {
            if (-not (Test-Path "$env:ProgramData\chocolatey\bin\choco.exe")) {
                $chocoUpdatesGroup.Text = "Aplicativos Gerenciados (Chocolatey) - Chocolatey não instalado"
                Update-Status "AVISO: Chocolatey não está instalado. Instale-o na aba 'Sistema e Manutenção'."
                return
            }
            Set-ChocoScanResult (Get-ChocoInstalledMap) @(Get-ChocoOutdatedList)
        }
    }
    catch { Update-Status "ERRO ao verificar atualizações do Chocolatey: $($_.Exception.Message)" }
    finally {
        Hide-LoadingOverlay
        $scanChocoButton.Enabled = $true
        $updateChocoButton.Enabled = ($chocoUpdatesListView.CheckedItems.Count -gt 0)
    }
}

# Consulta ao Chocolatey em runspace de fundo (AUTOSSUFICIENTE). Retorna um unico hashtable.
$script:chocoScanWork = {
    $chocoExe = "$env:ProgramData\chocolatey\bin\choco.exe"
    if (-not (Test-Path $chocoExe)) { return @{ Missing = $true } }
    $run = {
        param($exe, $argLine, $timeoutMs)
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = $exe; $psi.Arguments = $argLine
        $psi.UseShellExecute = $false; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true; $psi.CreateNoWindow = $true
        $p = [System.Diagnostics.Process]::Start($psi)
        $o = $p.StandardOutput.ReadToEndAsync(); $e = $p.StandardError.ReadToEndAsync()
        if (-not $p.WaitForExit($timeoutMs)) { try { $p.Kill() } catch {}; throw "Tempo limite excedido: choco $argLine" }
        $p.WaitForExit()
        @($o.Result -split "\r?\n" | Where-Object { $_ -ne '' })
    }
    $installed = @{}
    foreach ($line in (& $run $chocoExe 'list --local-only -r' 120000)) {
        $p = "$line".Split('|'); if ($p.Count -ge 2 -and $p[0]) { $installed[$p[0].ToLower()] = $p[1] }
    }
    $out = New-Object System.Collections.Generic.List[object]
    foreach ($line in (& $run $chocoExe 'outdated -r --ignore-pinned' 240000)) {
        $p = "$line".Split('|')
        if ($p.Count -ge 3 -and $p[0] -and $p[1] -match '^\d') { $out.Add([pscustomobject]@{ Name = $p[0]; Current = $p[1]; Available = $p[2] }) }
    }
    return @{ Missing = $false; Installed = $installed; Outdated = $out.ToArray() }
}

function Scan-OutdatedChocoAppsAsync {
    param([scriptblock]$OnDone, [scriptblock]$OnError)
    $scanChocoButton.Enabled = $false; $updateChocoButton.Enabled = $false; $updateAllChocoButton.Enabled = $false
    $chocoUpdatesGroup.Text = "Aplicativos Gerenciados (Chocolatey) - verificando em segundo plano..."
    Update-Status "--> Consultando o Chocolatey em segundo plano (a janela continua livre)..."
    $script:chocoDoneCb = $OnDone; $script:chocoErrCb = $OnError
    Start-AZAsync -Work $script:chocoScanWork -OnDone {
        param($r)
        $scanChocoButton.Enabled = $true
        $res = if ($r -and $r.Count -gt 0) { $r[0] } else { $null }
        if (-not $res -or $res.Missing) {
            $chocoUpdatesGroup.Text = "Aplicativos Gerenciados (Chocolatey) - Chocolatey não instalado"
            Update-Status "AVISO: Chocolatey não está instalado. Instale-o na aba 'Sistema e Manutenção'."
        } else {
            Set-ChocoScanResult $res.Installed $res.Outdated
            Set-AZCache 'choco' @{ Installed = $res.Installed; Outdated = @(@($res.Outdated) | ForEach-Object { @{ Name = "$($_.Name)"; Current = "$($_.Current)"; Available = "$($_.Available)" } }) }
        }
        $updateChocoButton.Enabled = ($chocoUpdatesListView.CheckedItems.Count -gt 0)
        if ($script:chocoDoneCb) { & $script:chocoDoneCb }
    } -OnError {
        param($m)
        $scanChocoButton.Enabled = $true
        $chocoUpdatesGroup.Text = "Aplicativos Gerenciados (Chocolatey) - falha na consulta"
        Update-Status "ERRO ao consultar o Chocolatey: $m"
        if ($script:chocoErrCb) { & $script:chocoErrCb }
    }
}

# --- Funcoes de suporte (Sistema e Manutencao) ---
function Show-SystemSummary {
    $os   = Get-CimInstance Win32_OperatingSystem
    $cs   = Get-CimInstance Win32_ComputerSystem
    $bios = Get-CimInstance Win32_BIOS
    $up   = (Get-Date) - $os.LastBootUpTime
    Update-Status "--> Máquina: $($env:COMPUTERNAME) | Fabricante/Modelo: $($cs.Manufacturer) $($cs.Model) | Serial: $($bios.SerialNumber)"
    Update-Status "--> Windows: $($os.Caption) (build $($os.BuildNumber)) | Usuário: $($env:USERNAME)"
    Update-Status "--> RAM: $([math]::Round($cs.TotalPhysicalMemory/1GB,1)) GB | Uptime: $([int]$up.TotalDays)d $($up.Hours)h $($up.Minutes)m"
    Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
        Update-Status "--> Disco $($_.DeviceID) livre $([math]::Round($_.FreeSpace/1GB,1)) GB de $([math]::Round($_.Size/1GB,1)) GB"
    }
    if ($up.TotalDays -ge 14) { Update-Status "AVISO: a máquina esta ligada há mais de 14 dias; recomenda-se reiniciar." }
}

function Export-SoftwareInventory {
    $paths = @("HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*", "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*", "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*")
    $apps = Get-ItemProperty -Path $paths -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName -and $_.SystemComponent -ne 1 } |
        Select-Object @{n='Nome';e={$_.DisplayName}}, @{n='Versão';e={$_.DisplayVersion}}, @{n='Fabricante';e={$_.Publisher}} |
        Sort-Object Nome -Unique
    $desktop = [Environment]::GetFolderPath('Desktop')
    $file = Join-Path $desktop ("Inventário-Softwares-{0}-{1}.csv" -f $env:COMPUTERNAME, (Get-Date -Format 'yyyyMMdd'))
    $apps | Export-Csv -Path $file -NoTypeInformation -Encoding UTF8 -Delimiter ';'
    Update-Status "--> Inventário com $(@($apps).Count) aplicativos salvo em: $file"
}

function Clear-PrintQueue {
    if (-not (Confirm-Action "Isso vai parar o serviço de impressão e APAGAR todos os documentos na fila de impressão. Deseja continuar?")) { return "CANCELADO" }
    Stop-Service -Name Spooler -Force -ErrorAction Stop
    $spool = Join-Path $env:windir "System32\spool\PRINTERS"
    Get-ChildItem -LiteralPath $spool -File -Force -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
    Start-Service -Name Spooler -ErrorAction Stop
    Update-Status "--> Fila de impressão limpa e serviço Spooler reiniciado."
}

function Reset-StoreCache {
    Update-Status "--> Limpando cache da Microsoft Store (wsreset)..."
    Start-Process -FilePath "wsreset.exe" -WindowStyle Hidden -Wait
    Start-Sleep -Seconds 3
    Get-Process -Name "WinStore.App" -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Update-Status "--> Cache da Microsoft Store redefinido."
}

function Update-RegisteredAppsList {
    # Versao sincrona (usada por botoes/tarefas); o carregamento da aba usa a versao assincrona.
    $data = @(& $script:installedAppsWork)
    Set-InstalledAppsData $data
}

# Coleta (registro + Microsoft Store). AUTOSSUFICIENTE: tambem roda em runspace de fundo.
# Desempenho: o manifesto de cada app da Store e lido direto do AppxManifest.xml (XmlReader) em vez de
# Get-AppxPackageManifest (cmdlet, ~50-100 ms por pacote).
$script:installedAppsWork = {
    $apps = @{}
    $list = New-Object System.Collections.Generic.List[object]
    $paths = @("HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall", "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall", "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall")
    foreach ($p in $paths) {
        Get-ChildItem -Path $p -ErrorAction SilentlyContinue | ForEach-Object {
            $key = $_; $name = $key.GetValue("DisplayName"); $uninstallString = $key.GetValue("UninstallString")
            if ((-not [string]::IsNullOrWhiteSpace($name)) -and (-not [string]::IsNullOrWhiteSpace($uninstallString)) -and ($key.GetValue("SystemComponent") -ne 1)) {
                if (-not $apps.ContainsKey($name)) {
                    $apps[$name] = $true
                    $list.Add([pscustomobject]@{ Name = $name; Version = $key.GetValue("DisplayVersion"); Publisher = $key.GetValue("Publisher"); UninstallString = $uninstallString; Origin = "Windows" })
                }
            }
        }
    }
    try {
        Get-AppxPackage -PackageTypeFilter Main -ErrorAction SilentlyContinue | Where-Object { $_.SignatureKind -ne "System" -and -not $_.IsFramework -and -not $_.NonRemovable } | ForEach-Object {
            $app = $_
            $displayName = $null
            try {
                $mf = Join-Path $app.InstallLocation 'AppxManifest.xml'
                if ($app.InstallLocation -and (Test-Path -LiteralPath $mf)) {
                    $xr = [System.Xml.XmlReader]::Create($mf)
                    try { while ($xr.Read()) { if ($xr.NodeType -eq [System.Xml.XmlNodeType]::Element -and $xr.LocalName -eq 'DisplayName') { $displayName = $xr.ReadElementContentAsString(); break } } }
                    finally { $xr.Close() }
                }
            } catch { $displayName = $null }
            if ([string]::IsNullOrWhiteSpace($displayName) -or $displayName -like 'ms-resource:*') { $displayName = $app.Name }
            if ((-not [string]::IsNullOrWhiteSpace($displayName)) -and (-not $apps.ContainsKey($displayName))) {
                $apps[$displayName] = $true
                $list.Add([pscustomobject]@{ Name = $displayName; Version = "$($app.Version)"; Publisher = $app.Publisher; UninstallString = "winget uninstall $($app.PackageFamilyName)"; Origin = "Microsoft Store" })
            }
        }
    } catch { }
    $list.ToArray()
}

function Set-InstalledAppsData($data) {
    # Aplica o resultado da coleta: cache de nomes + ListView (thread da interface)
    $script:cachedInstalledApps = [ordered]@{}
    foreach ($a in @($data)) { if ($a -and $a.Name -and -not $script:cachedInstalledApps.Contains($a.Name)) { $script:cachedInstalledApps[$a.Name] = $a } }
    $sortedApps = @($script:cachedInstalledApps.Values | Sort-Object Name)
    $regUpdatesListView.BeginUpdate()
    try {
        $regUpdatesListView.Items.Clear()
        $rows = New-Object System.Collections.Generic.List[System.Windows.Forms.ListViewItem]
        $i = 1
        foreach ($app in $sortedApps) {
            $item = New-Object System.Windows.Forms.ListViewItem($app.Origin)
            [void]$item.SubItems.Add($i.ToString()); [void]$item.SubItems.Add($app.Name)
            [void]$item.SubItems.Add($(if ($app.Version) { "$($app.Version)" } else { "N/D" }))
            [void]$item.SubItems.Add($(if ($app.Publisher) { "$($app.Publisher)" } else { "N/D" }))
            $item.Tag = $app.UninstallString
            $rows.Add($item)
            $i++
        }
        $regUpdatesListView.Items.AddRange($rows.ToArray())   # uma unica insercao em lote
    } finally { $regUpdatesListView.EndUpdate() }
    $regUpdatesListView.AutoResizeColumns(1)
}

function Update-RegisteredAppsListAsync {
    param([scriptblock]$OnDone, [scriptblock]$OnError)
    Update-Status "... Lendo aplicativos instalados em segundo plano (Registro e Microsoft Store)..."
    $script:installedAppsDoneCb = $OnDone
    Start-AZAsync -Work $script:installedAppsWork -OnDone {
        param($r)
        Set-InstalledAppsData @($r)
        Set-AZCache 'installedApps' @($script:cachedInstalledApps.Values | ForEach-Object { @{ Name = $_.Name; Version = "$($_.Version)"; Publisher = "$($_.Publisher)"; UninstallString = "$($_.UninstallString)"; Origin = "$($_.Origin)" } })
        Update-Status "... Aplicativos instalados carregados: $($script:cachedInstalledApps.Count)."
        if ($script:installedAppsDoneCb) { & $script:installedAppsDoneCb }
    } -OnError {
        param($m)
        Update-Status "AVISO: não foi possível listar os aplicativos instalados: $m"
        if ($script:installedAppsErrCb) { & $script:installedAppsErrCb }
    }
    $script:installedAppsErrCb = $OnError
}

function Update-SelectedChocoApps {
    $scanChocoButton.Enabled = $false
    $updateChocoButton.Enabled = $false
    $selectedItems = $chocoUpdatesListView.CheckedItems
    if ($selectedItems.Count -eq 0) {
        Update-Status "Nenhum aplicativo selecionado para atualizar."
        $scanChocoButton.Enabled = $true
        return
    }
    try {
        Ensure-ChocolateyIsInstalled | Out-Null
    } catch {
        Update-Status "ERRO: Chocolatey não está instalado ou falhou ao instalar. A atualização foi cancelada."
        $scanChocoButton.Enabled = $true
        $updateChocoButton.Enabled = $true
        return
    }
    $chocoExePath = "'$env:ProgramData\chocolatey\bin\choco.exe'"
$customTasksToRun = [System.Collections.ArrayList]::new()
$selectedItems | ForEach-Object {
    $appName = $_.SubItems[1].Text
    $actionBlock = [scriptblock]::Create("& $chocoExePath upgrade $appName -y -r")
    # --- CORRECAO APLICADA AQUI ---
    $customTasksToRun.Add(@{ Name = "Atualizando $appName (Choco)"; Definition = $actionBlock }) | Out-Null
}
    Start-Execution -CustomTasks $customTasksToRun
}
function Scan-RegistryApps {
    # Em segundo plano (antes rodava na thread da janela e a congelava por alguns segundos)
    $scanRegButton.Enabled = $false; $searchForUpdateButton.Enabled = $false; $uninstallRegButton.Enabled = $false
    $script:regScanEnable = { $scanRegButton.Enabled = $true; $searchForUpdateButton.Enabled = ($regUpdatesListView.SelectedItems.Count -gt 0); $uninstallRegButton.Enabled = ($regUpdatesListView.CheckedItems.Count -gt 0) }
    Update-RegisteredAppsListAsync -OnDone { & $script:regScanEnable; Populate-AppsTreeView } -OnError { & $script:regScanEnable }
}

function Uninstall-SelectedApps { 
    $uninstallRegButton.Enabled = $false
    $toUninstall = $regUpdatesListView.CheckedItems
    if ($toUninstall.Count -eq 0) { $uninstallRegButton.Enabled = $true; return }
    if (-not (Confirm-Action "Desinstalar $($toUninstall.Count) app(s)?")) { $uninstallRegButton.Enabled = $true; return }

    # Pausa o timer (Correto)
    $script:shutdownTargetTime = (Get-Date).AddMinutes(15)   # o tick ja zera o relogio enquanto ha execucao ativa; parar o timer aqui o deixava morto para sempre

    # --- INICIO DA CORRECAO ---
    
    # 1. Criar lista de tarefas para o Start-Execution
    $customTasksToRun = [System.Collections.ArrayList]::new()

    foreach ($item in $toUninstall) { 
        $appName = $item.SubItems[2].Text
        $unStr = $item.Tag

        # 2. Criar o scriptblock para cada desinstalacao.
        
		$actionBlock = [scriptblock]::Create(@"
            if ([string]::IsNullOrWhiteSpace('$unStr')) { throw "String de desinstalacao nao encontrada." }

            `$cmd = ""; `$args = "";
            `$uninstallString = '$unStr'.Trim('"')

            if (`$uninstallString -match '^(?i)choco uninstall') {
                `$cmd = "`$env:ProgramData\chocolatey\bin\choco.exe"
                `$packageName = `$uninstallString.Split(' ')[-1]
                `$args = "uninstall `$packageName -y"
                
                Update-Status "... Executando (Choco): `"`$cmd`" `$args"
                Start-Process -FilePath `$cmd -ArgumentList `$args -Wait -WindowStyle Hidden -ErrorAction Stop

            } 
            elseif (`$uninstallString -match '^(?i)winget uninstall') {
                `$cmd = "winget.exe"
                `$args = `$uninstallString.Replace('winget ', '') + ' --silent --disable-interactivity --accept-source-agreements'

                Update-Status "... Executando (Winget): `"`$cmd`" `$args"
                Start-Process -FilePath `$cmd -ArgumentList `$args -Wait -WindowStyle Hidden -ErrorAction Stop
            }
            else {
                if (`$uninstallString -match '^(?i)MsiExec.exe') {
                    `$cmd = "msiexec.exe"
                    `$args = `$uninstallString.Substring(11).Trim()
                } 
                elseif (`$uninstallString -match '^"([^"]+\.exe)"') {
                    `$cmd = `$matches[1]
                    `$args = `$uninstallString.Substring(`$matches[0].Length).Trim()
                }
                elseif (`$uninstallString -match '^([^"]+\.exe)') {
                    `$cmd = `$matches[1]
                    `$args = `$uninstallString.Substring(`$cmd.Length).Trim()
                }
                else {
                    throw "Nao foi possivel interpretar a string de desinstalacao: `$uninstallString"
                }
                
                `$silentArgs = ""
                if (`$cmd -match 'msiexec' -and `$args -notmatch '(/qn|/quiet)') {
                    `$args = `$args.Replace("/I", "/X").Trim()
                    `$silentArgs = "/qn /norestart"
                } elseif (`$cmd -notmatch 'msiexec' -and `$args -notmatch '(/S|/silent|/quiet)') {
                    `$silentArgs = "/S"
                }
                
                `$finalArgs = "`$args `$silentArgs".Trim()
                Update-Status "... Executando: `"`$cmd`" `$finalArgs"
                Start-Process -FilePath `$cmd -ArgumentList `$finalArgs -Wait -ErrorAction Stop
            }
"@) # Fim do scriptblock

        # 3. Adicionar a tarefa a lista
        $customTasksToRun.Add(@{ Name = "Desinstalar $appName"; Definition = $actionBlock }) | Out-Null
    }

    # 4. Chamar o Start-Execution, que cuidara do job em segundo plano,
   Start-Execution -CustomTasks $customTasksToRun
}
function Refresh-AppLists {
    Update-Status "Execução finalizada. Atualizando listas de aplicativos..."
    Run-Task "Atualizando lista de apps desatualizados (Choco)" { Scan-OutdatedChocoApps }
    Run-Task "Atualizando lista de todos os apps (Registro)" { Scan-RegistryApps }
    Run-Task "Atualizando status na arvore de softwares" { Populate-AppsTreeView }
    Update-Status "Listas de aplicativos atualizadas."
}

# Descricoes (pt-BR) dos Recursos Opcionais do Windows: nome exato primeiro, depois padroes (IIS-*, WCF-*...)
$script:azFeatureInfoExact = @{
    'Microsoft-Windows-Subsystem-Linux' = 'WSL: roda distribuições Linux (Ubuntu, Debian...) direto no Windows, sem máquina virtual completa.'
    'VirtualMachinePlatform' = 'Plataforma de máquina virtual: necessária para o WSL 2, o Windows Sandbox e o Android/WSA.'
    'HypervisorPlatform' = 'Permite que programas de terceiros (VirtualBox, VMware, emulador Android) usem a virtualização do Windows.'
    'Microsoft-Hyper-V-All' = 'Hyper-V completo: cria e executa máquinas virtuais (ferramentas de gerência + serviços).'
    'Microsoft-Hyper-V' = 'Serviços e plataforma do Hyper-V para executar máquinas virtuais.'
    'Microsoft-Hyper-V-Tools-All' = 'Ferramentas de gerência do Hyper-V (Gerenciador do Hyper-V e módulo PowerShell).'
    'Microsoft-Hyper-V-Management-Clients' = 'Console Gerenciador do Hyper-V para administrar máquinas virtuais.'
    'Microsoft-Hyper-V-Management-PowerShell' = 'Módulo PowerShell do Hyper-V (cmdlets para automatizar VMs).'
    'Microsoft-Hyper-V-Hypervisor' = 'O hipervisor do Hyper-V (camada que isola e executa as máquinas virtuais).'
    'Microsoft-Hyper-V-Services' = 'Serviços do Hyper-V (gerência de VMs e integração com o host).'
    'Containers-DisposableClientVM' = 'Windows Sandbox: ambiente descartável e isolado para testar programas suspeitos sem risco ao PC.'
    'Containers' = 'Suporte a contêineres do Windows (Docker).'
    'NetFx3' = '.NET Framework 3.5 (inclui 2.0 e 3.0): exigido por programas antigos.'
    'NetFx4-AdvSrvs' = '.NET Framework 4.x avançado (serviços ASP.NET e WCF).'
    'NetFx4Extended-ASPNET45' = 'Extensões do ASP.NET 4.x para sites e serviços web.'
    'TelnetClient' = 'Cliente Telnet (linha de comando) para testar portas e acessar equipamentos antigos. Inseguro: sem criptografia.'
    'TFTP' = 'Cliente TFTP: transfere arquivos para roteadores/equipamentos de rede (sem autenticação).'
    'SimpleTCP' = 'Serviços TCP/IP simples (echo, chargen, daytime); só para testes de rede. Mantenha desligado.'
    'SMB1Protocol' = 'SMB 1.0/CIFS: protocolo antigo de compartilhamento de arquivos. INSEGURO (usado por ransomware); mantenha desligado.'
    'SMB1Protocol-Client' = 'Cliente SMB 1.0: acessa servidores/NAS muito antigos. Inseguro; mantenha desligado.'
    'SMB1Protocol-Server' = 'Servidor SMB 1.0: compartilha arquivos pelo protocolo antigo. Inseguro; mantenha desligado.'
    'SMB1Protocol-Deprecation' = 'Aviso de descontinuação do SMB 1.0 (componente de apoio).'
    'SmbDirect' = 'SMB Direct: transferência de arquivos de alto desempenho via RDMA (servidores).'
    'MicrosoftWindowsPowerShellV2' = 'PowerShell 2.0 (legado). Sem recursos de segurança modernos; invasores o usam para fugir de proteção. Desligue se não precisar.'
    'MicrosoftWindowsPowerShellV2Root' = 'PowerShell 2.0 (legado). Desligue se nenhum sistema antigo depender dele.'
    'MediaPlayback' = 'Recursos de mídia: Windows Media Player e reprodução de áudio/vídeo.'
    'WindowsMediaPlayer' = 'Windows Media Player (player clássico de áudio e vídeo).'
    'Client-ProjFS' = 'Windows Projected File System: usado por ferramentas como o VFS for Git para projetar arquivos sob demanda.'
    'Client-DeviceLockdown' = 'Bloqueio de dispositivo (Assigned Access / quiosque): restringe o PC a poucos apps.'
    'Client-EmbeddedShellLauncher' = 'Shell Launcher: troca o Explorer por outro aplicativo como interface (quiosques).'
    'Client-KeyboardFilter' = 'Filtro de teclado: bloqueia combinações como Ctrl+Alt+Del em quiosques.'
    'Client-UnifiedWriteFilter' = 'Unified Write Filter: protege o disco contra gravações (volta ao estado original ao reiniciar).'
    'DirectPlay' = 'DirectPlay: componente antigo de jogos multiplayer; só para jogos muito velhos.'
    'LegacyComponents' = 'Componentes legados (ex.: DirectPlay) para programas e jogos antigos.'
    'Printing-PrintToPDFServices-Features' = 'Microsoft Print to PDF: impressora virtual que salva documentos em PDF.'
    'Printing-XPSServices-Features' = 'Microsoft XPS Document Writer: impressora virtual que salva em XPS.'
    'Printing-Foundation-Features' = 'Base dos serviços de impressão (fila de impressão, impressão de rede).'
    'Printing-Foundation-InternetPrinting-Client' = 'Impressão pela Internet (IPP): imprime em impressoras via URL/HTTP.'
    'Printing-Foundation-LPDPrintService' = 'Serviço de impressão LPD (compartilha impressoras com sistemas Unix/Linux antigos).'
    'Printing-Foundation-LPRPortMonitor' = 'Monitor de porta LPR: imprime em servidores de impressão Unix/Linux.'
    'WorkFolders-Client' = 'Pastas de Trabalho: sincroniza arquivos corporativos com o servidor da empresa.'
    'SearchEngine-Client-Package' = 'Pesquisa do Windows (indexador de arquivos e e-mails).'
    'Internet-Explorer-Optional-amd64' = 'Internet Explorer 11 (descontinuado); só para sites internos legados.'
    'MSRDC-Infrastructure' = 'Compressão Diferencial Remota (RDC): transfere só as partes alteradas dos arquivos.'
    'Microsoft-RemoteDifferentialCompression' = 'Compressão Diferencial Remota (RDC) para sincronização eficiente.'
    'Windows-Identity-Foundation' = 'Windows Identity Foundation: autenticação baseada em declarações para aplicativos .NET antigos.'
    'DataCenterBridging' = 'Data Center Bridging: priorização de tráfego de rede em servidores/armazenamento.'
    'HostGuardian' = 'Serviço Host Guardian Hyper-V: máquinas virtuais protegidas (Shielded VMs).'
    'Windows-Defender-ApplicationGuard' = 'Application Guard: abre sites não confiáveis do Edge em um contêiner isolado.'
    'Windows-Defender-Default-Definitions' = 'Definições padrão do Microsoft Defender (assinaturas iniciais de vírus).'
    'AppServerClient' = 'Cliente do servidor de aplicativos (suporte a aplicativos .NET distribuídos).'
    'NFS-Administration' = 'Ferramentas de administração do NFS (compartilhamento de arquivos Unix/Linux).'
    'ServicesForNFS-ClientOnly' = 'Serviços para NFS: acessa pastas compartilhadas por servidores Unix/Linux.'
    'ClientForNFS-Infrastructure' = 'Cliente para NFS: monta pastas de servidores Unix/Linux.'
    'TIFFIFilter' = 'Filtro de indexação TIFF: pesquisa texto dentro de imagens TIFF (OCR).'
    'MultiPoint-Connector' = 'Conector do Windows MultiPoint (vários usuários no mesmo PC, uso educacional).'
    'Recall' = 'Recall: histórico de capturas de tela pesquisável por IA (Copilot+ PCs). Questões de privacidade.'
    'IIS-WebServerRole' = 'Servidor Web (IIS): hospeda sites e aplicações ASP.NET neste computador.'
    'IIS-WebServer' = 'Serviços principais do servidor web IIS (HTTP).'
    'IIS-ManagementConsole' = 'Console de gerência do IIS (Gerenciador do IIS).'
    'IIS-FTPServer' = 'Servidor FTP do IIS: recebe e envia arquivos por FTP.'
    'IIS-FTPSvc' = 'Serviço FTP do IIS.'
    'IIS-FTPExtensibility' = 'Extensibilidade do servidor FTP do IIS.'
    'WAS-WindowsActivationService' = 'Serviço de Ativação do Windows (WAS): inicia aplicações sob demanda para o IIS/WCF.'
    'WAS-ProcessModel' = 'Modelo de processo do WAS (pools de aplicativos).'
    'WAS-NetFxEnvironment' = 'Ambiente .NET do WAS.'
    'WAS-ConfigurationAPI' = 'API de configuração do WAS.'
    'WCF-HTTP-Activation' = 'WCF: ativação de serviços por HTTP (.NET 3.5).'
    'WCF-HTTP-Activation45' = 'WCF: ativação de serviços por HTTP (.NET 4.x).'
    'WCF-TCP-Activation45' = 'WCF: ativação de serviços por TCP (.NET 4.x).'
    'WCF-Pipe-Activation45' = 'WCF: ativação de serviços por pipes nomeados (.NET 4.x).'
    'WCF-MSMQ-Activation45' = 'WCF: ativação de serviços por fila MSMQ (.NET 4.x).'
    'WCF-TCP-PortSharing45' = 'WCF: compartilhamento de porta TCP entre serviços.'
    'WCF-Services45' = 'Serviços WCF (Windows Communication Foundation) do .NET 4.x.'
    'WCF-Services' = 'Serviços WCF (Windows Communication Foundation).'
    'MSMQ-Container' = 'MSMQ: fila de mensagens para aplicações corporativas (pacote completo).'
    'MSMQ-Server' = 'Servidor MSMQ: guarda e entrega mensagens entre aplicações.'
    'MSMQ-Multicast' = 'Suporte a multicast do MSMQ.'
    'MSMQ-HTTP' = 'Suporte a HTTP do MSMQ.'
    'MSMQ-ADIntegration' = 'Integração do MSMQ com o Active Directory.'
    'MSMQ-Triggers' = 'Gatilhos do MSMQ: executa ações ao chegar mensagens.'
    'MSMQ-DCOMProxy' = 'Proxy DCOM do MSMQ.'
    'MSMQ-RoutingServer' = 'Servidor de roteamento do MSMQ.'
    'Microsoft-Windows-NetFx3-OC-Package' = '.NET Framework 3.5 (pacote opcional).'
    'Microsoft-Windows-NetFx4-US-OC-Package' = '.NET Framework 4.x (pacote opcional).'
    'Microsoft-Windows-Client-EmbeddedExp-Package' = 'Experiência embarcada do Windows (recursos para dispositivos dedicados).'
    'Microsoft-Windows-Printing-PrintToPDFServices-Package' = 'Microsoft Print to PDF (pacote).'
    'Microsoft-Windows-MediaFeaturePack' = 'Media Feature Pack: codecs e Media Player (edições N do Windows).'
}
$script:azFeatureInfoPatterns = @(
    ,@('^IIS-.*(Security|Auth|Filter|Restrict|IPSecurity)', 'Segurança do IIS: autenticação, filtros e restrições de acesso do servidor web.')
    ,@('^IIS-.*(Compress|Perf|Cach)', 'Desempenho do IIS: compressão e cache de conteúdo web.')
    ,@('^IIS-.*(ASP|Net|ISAPI|CGI|WebSockets|ServerSideInclude)', 'Suporte do IIS a tecnologias de aplicação (ASP, ASP.NET, CGI, ISAPI, WebSockets).')
    ,@('^IIS-.*(Log|Monitor|Tracing|Request)', 'Registro e monitoramento de requisições do IIS.')
    ,@('^IIS-', 'Componente do servidor web IIS (parte da hospedagem de sites no Windows).')
    ,@('^WCF-', 'Componente do WCF (Windows Communication Foundation) para serviços .NET.')
    ,@('^MSMQ-', 'Componente do MSMQ (fila de mensagens para aplicações corporativas).')
    ,@('^WAS-', 'Componente do Serviço de Ativação do Windows (usado pelo IIS/WCF).')
    ,@('^Microsoft-Hyper-V', 'Componente do Hyper-V (virtualização de máquinas).')
    ,@('^Printing-', 'Componente de impressão do Windows.')
    ,@('^SMB1', 'Componente do protocolo SMB 1.0 (antigo e inseguro).')
    ,@('^NFS|NFS-', 'Componente de compartilhamento NFS (Unix/Linux).')
    ,@('^Client-', 'Recurso do Windows para dispositivos dedicados/quiosque.')
    ,@('^Microsoft-Windows-.*Package$', 'Pacote opcional do Windows (componente de apoio).')
)
function Get-AZFeatureInfo([string]$Name) {
    if ($script:azFeatureInfoExact.ContainsKey($Name)) { return $script:azFeatureInfoExact[$Name] }
    foreach ($p in $script:azFeatureInfoPatterns) { if ($Name -match $p[0]) { return $p[1] } }
    return 'Recurso opcional do Windows (sem descrição cadastrada). Pesquise o nome técnico antes de alterar.'
}

function New-AZFeatureItem($feature) {
    $item = New-Object System.Windows.Forms.ListViewItem($feature.FeatureName)
    [void]$item.SubItems.Add($feature.State)
    [void]$item.SubItems.Add((Get-AZFeatureInfo $feature.FeatureName))
    $item.Tag = $feature.FeatureName
    $item.ForeColor = if ($feature.State -eq 'Enabled') { Get-AZSemanticColor 'Ok' } else { Get-AZSemanticColor 'Bad' }
    return $item
}

function Check-WindowsFeaturesStatus {
    # --- ETAPA 0: Preparar a UI ---
    $analyzeButton = $null
    foreach($control in $featuresMainPanelGroup.Controls) {
        if ($control -is [System.Windows.Forms.Panel]) {
            foreach($button in $control.Controls) {
                if ($button.Text -eq "Analisar Recursos") { $analyzeButton = $button; break }
            }
        }
        if ($analyzeButton) { break }
    }
    if ($analyzeButton) { $analyzeButton.Enabled = $false }

    $windowsFeaturesListView.Items.Clear()
    $loadingItem = New-Object System.Windows.Forms.ListViewItem("Analisando, por favor aguarde...")
    $loadingItem.ForeColor = (Get-AZSemanticColor 'Info')
    $windowsFeaturesListView.Items.Add($loadingItem)
    Update-Status "Iniciando análise dos Recursos do Windows em segundo plano (pode levar de 20 s a 1 min; a janela continua livre)..."
    $script:featuresAnalyzeButton = $analyzeButton
    $form.Cursor = [System.Windows.Forms.Cursors]::AppStarting

    Start-AZAsync -Work {
        Get-WindowsOptionalFeature -Online -ErrorAction Stop | ForEach-Object { @{ FeatureName = "$($_.FeatureName)"; State = "$($_.State)" } }
    } -OnDone {
        param($r)
        $form.Cursor = [System.Windows.Forms.Cursors]::Default
        if ($script:featuresAnalyzeButton) { $script:featuresAnalyzeButton.Enabled = $true }
        $results = @($r | Where-Object { $_ } | ForEach-Object { [pscustomobject]@{ FeatureName = "$($_.FeatureName)"; State = "$($_.State)" } })
        $windowsFeaturesListView.BeginUpdate()
        try {
            $windowsFeaturesListView.Items.Clear()
            if ($results.Count -gt 0) {
                $script:cachedWindowsFeatures = $results
                $rows = New-Object System.Collections.Generic.List[System.Windows.Forms.ListViewItem]
                foreach ($feature in $results) { $rows.Add((New-AZFeatureItem $feature)) }

                $windowsFeaturesListView.Items.AddRange($rows.ToArray())
                Update-Status "Lista de Recursos do Windows carregada: $($results.Count) recursos."
            } else { Update-Status "AVISO: Nenhum recurso opcional foi encontrado após a análise." }
        } finally { $windowsFeaturesListView.EndUpdate() }
        $windowsFeaturesListView.AutoResizeColumns(1); $windowsFeaturesListView.Columns[2].Width = [math]::Max($windowsFeaturesListView.Columns[2].Width, 520)
    } -OnError {
        param($m)
        $form.Cursor = [System.Windows.Forms.Cursors]::Default
        if ($script:featuresAnalyzeButton) { $script:featuresAnalyzeButton.Enabled = $true }
        Update-Status "ERRO CRÍTICO ao analisar Recursos do Windows: $m"
        $windowsFeaturesListView.Items.Clear()
        $errorItem = New-Object System.Windows.Forms.ListViewItem("Falha ao carregar recursos. Verifique o log.")
        $errorItem.ForeColor = (Get-AZSemanticColor 'Bad')
        [void]$windowsFeaturesListView.Items.Add($errorItem)
    }
}
function Analyze-Bloatware {
    $panel = $bloatwarePanel
    $panel.AnalyzeButton.Enabled = $false
    $panel.CleanButton.Enabled = $false
    $panel.Control.Items.Clear()
    
    Run-Task "Verificar Apps Nativos (Local)" {
       
        $all = $script:config.BloatwareApps
        $panel.Control.BeginUpdate()
        $i = 1
        foreach ($e in $all.GetEnumerator()) {
            $tech = $e.Name
            $friendly = $e.Value.FriendlyName
            $wid = $e.Value.WingetId
            
            # Verificacao nativa rapida (sem internet/winget)
            $app = Get-AppxPackage -AllUsers -Name $tech -EA SilentlyContinue | Select -First 1
            
            $item = New-Object System.Windows.Forms.ListViewItem($i.ToString())
            $item.SubItems.Add($friendly) | Out-Null
            
            if ($app) {
                # Se o app existe, marcamos como instalado e pronto para remover
                $item.SubItems.Add("Instalado") | Out-Null
                $item.ForeColor = (Get-AZSemanticColor 'Ok')
                $item.Tag = @{ A = "Remove"; P = $app.PackageFullName }
            } else {
                $item.SubItems.Add("Não Encontrado") | Out-Null
                $item.ForeColor = (Get-AZSemanticColor 'Muted')
                
                # Se tiver ID do Winget, preparamos para instalar, mas o Winget so sera validado
                # se o usuario clicar em "Aplicar Acoes".
                if (-not [string]::IsNullOrWhiteSpace($wid)) {
                    $item.Tag = @{ A = "Install"; W = $wid }
                } else {
                    $item.Tag = @{ A = "None" }
                }
            }
            $panel.Control.Items.Add($item) | Out-Null
            $i++
        }
        $panel.Control.EndUpdate()
        $panel.Control.AutoResizeColumns(1)
        $panel.CleanButton.Enabled = $true
    }
    
    $panel.AnalyzeButton.Enabled = $true
}

function Apply-BloatwareActions {
    $panel = $bloatwarePanel
    $panel.CleanButton.Enabled = $false
    $items = $panel.Control.CheckedItems
    
    if ($items.Count -eq 0) {
        $panel.AnalyzeButton.Enabled = $true
        return
    }
    
    if (-not (Confirm-Action "Aplicar ações em $($items.Count) apps?")) {
        $panel.AnalyzeButton.Enabled = $true
        $panel.CleanButton.Enabled = $true
        return
    }
    
    Run-Task "Aplicar Ações nos Apps Nativos" {
	# --- INICIO DA VALIDACAO DE DEPENDENCIA ---
        # Garante que o winget esta disponivel antes de tentar usa-lo
        $wingetAvailable = $false
        try {
            $wingetAvailable = Ensure-WingetIsInstalled
        } catch {
             # Se a instalacao falhar, apenas registra o erro mas nao para o Run-Task
             # Isso permite que a funcao 'Remove' (que nao usa winget) ainda funcione.
            Update-Status "ERRO: Falha ao instalar o Winget. Ações de 'Install' ou 'Upgrade' podem falhar. Erro: $($_.Exception.Message)"
        }
		
        foreach ($item in $items) {
            $info = $item.Tag
            $name = $item.SubItems[1].Text
            $action = $info.A
            try {
                switch ($action) {
                    "Remove" {
                        Remove-AppxPackage -Package $info.P -AllUsers -EA Stop
                    }
                    "Install" {
                        $args = "install --id $($info.W) -e --silent --force --disable-interactivity --accept-package-agreements --accept-source-agreements"
                        Start-Process winget.exe -ArgumentList $args -Wait -PassThru -WindowStyle Hidden
                    }
                    "Upgrade" {
                        $args = "upgrade --id $($info.W) -e --silent --force --disable-interactivity --accept-package-agreements --accept-source-agreements --include-unknown"
                        Start-Process winget.exe -ArgumentList $args -Wait -PassThru -WindowStyle Hidden
                    }
                }
            } catch {}
            Start-Sleep -Seconds 2
        }
    }
    
    Analyze-Bloatware
    $panel.AnalyzeButton.Enabled = $true
}

# As tres operacoes de registro (analisar / backup / limpar) rodam em SEGUNDO PLANO (outro runspace):
# a janela continua livre para navegar e executar outras coisas enquanto elas trabalham.
$script:regBusy = $false
$script:regQueue = New-Object 'System.Collections.Concurrent.ConcurrentQueue[string]'
$script:regQueueTimer = New-Object System.Windows.Forms.Timer; $script:regQueueTimer.Interval = 300
$script:regQueueTimer.Add_Tick({ $m = $null; while ($script:regQueue.TryDequeue([ref]$m)) { Update-Status $m } })

function Set-AZRegBusy([bool]$Busy) {
    $script:regBusy = $Busy
    if ($Busy) { $script:regQueueTimer.Start() }
    else { $script:regQueueTimer.Stop(); $m = $null; while ($script:regQueue.TryDequeue([ref]$m)) { Update-Status $m } }
}

$script:regAnalyzeWork = {
    function Update-Status($m) { }
    $res = [System.Collections.Generic.List[object]]::new()
    $protectedCount = 0
            # --- 1. Desinstaladores Orfaos ---
            $uninst = @(
                "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall",
                "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall",
                "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall"
            )
            foreach ($p in $uninst) {
                Get-ChildItem -Path $p -ErrorAction SilentlyContinue | ForEach-Object {
                    $loc = $_.GetValue("InstallLocation")
                    if ($loc -and -not (Test-Path -LiteralPath $loc -ErrorAction SilentlyContinue)) {
                        $res.Add(@{
                            Type        = "Desinstalador Órfão"
                            Path        = $_.PSPath
                            DisplayPath = $_.Name
                            Location    = "Pasta: $loc"
                            Tag         = $_.PSPath
                        })
                    }
                }
            }

            # --- 2. Inicializacao Invalida ---
            $run = @(
                "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run",
                "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"
            )
            foreach ($p in $run) {
                $key = Get-Item -Path $p -ErrorAction SilentlyContinue
                if ($key) {
                    foreach ($val in $key.GetValueNames()) {
                        $cmd = $key.GetValue($val)
                        if ($cmd -is [string]) {
                            $cmdStr   = $cmd.Trim()
                            $exePath  = $null
                            if ($cmdStr.StartsWith('"')) {
                                $endQuote = $cmdStr.IndexOf('"',1)
                                $exePath  = if ($endQuote -gt 0) { $cmdStr.Substring(1,$endQuote-1) } else { $cmdStr.Trim('"') }
                            } elseif ($cmdStr -match '\.exe') {
                                $exeIndex = $cmdStr.ToLower().IndexOf('.exe')
                                $exePath  = $cmdStr.Substring(0,$exeIndex+4)
                            } else {
                                $firstSpace = $cmdStr.IndexOf(' ')
                                $exePath = if ($firstSpace -gt 0) { $cmdStr.Substring(0,$firstSpace) } else { $cmdStr }
                            }
                            
                            $pathIsValid = $true
                            if (-not [string]::IsNullOrWhiteSpace($exePath)) {
                                if ($exePath -like "*\*") {
                                    $pathIsValid = Test-Path -LiteralPath $exePath -ErrorAction SilentlyContinue
                                }
                            }

                            if (-not $pathIsValid) {
                                $res.Add(@{
                                    Type        = "Inicialização Inválida"
                                    Path        = $key.PSPath
                                    DisplayPath = $key.Name
                                    Location    = "Valor: $val"
                                    Tag         = @{ Path = $key.PSPath; ValueName = $val }
                                })
                            }
                        }
                    }
                }
            }

            # --- 3. Referencias de Instaladores (Installer\Folders) ---
            $installerFoldersPaths = @("HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Installer\Folders")
            foreach ($regPath in $installerFoldersPaths) {
                if (Test-Path $regPath) {
                    $key = Get-Item $regPath
                    foreach ($folderPath in $key.GetValueNames()) {
                        if (-not [string]::IsNullOrWhiteSpace($folderPath) -and $folderPath.Contains("\")) {
                            if (-not (Test-Path -LiteralPath $folderPath -ErrorAction SilentlyContinue)) {
                                $res.Add(@{
                                    Type        = "Pasta de Instalador Inválida"
                                    Path        = $key.PSPath
                                    DisplayPath = "Installer Reference"
                                    Location    = $folderPath
                                    Tag         = @{ Path = $key.PSPath; ValueName = $folderPath }
                                })
                            }
                        }
                    }
                }
            }

            # --- 4. DLLs Compartilhadas Inexistentes (SharedDLLs) ---
            $sharedDllsPaths = @(
                "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\SharedDLLs",
                "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\SharedDLLs"
            )
            foreach ($regPath in $sharedDllsPaths) {
                if (Test-Path $regPath) {
                    $key = Get-Item $regPath
                    foreach ($dllPath in $key.GetValueNames()) {
                        if (-not [string]::IsNullOrWhiteSpace($dllPath) -and $dllPath.Contains("\")) {
                            if (-not (Test-Path -LiteralPath $dllPath -ErrorAction SilentlyContinue)) {
                                $res.Add(@{
                                    Type        = "DLL Compartilhada Faltando"
                                    Path        = $key.PSPath
                                    DisplayPath = "SharedDLL"
                                    Location    = $dllPath
                                    Tag         = @{ Path = $key.PSPath; ValueName = $dllPath }
                                })
                            }
                        }
                    }
                }
            }

            # --- 5. Arquivos de Ajuda Invalidos ---
            $helpPaths = @("HKLM:\SOFTWARE\Microsoft\Windows\Help")
            foreach ($regPath in $helpPaths) {
                if (Test-Path $regPath) {
                    $key = Get-Item $regPath
                    foreach ($helpFile in $key.GetValueNames()) {
                        $pathToFile = $key.GetValue($helpFile)
                        if ($pathToFile -is [string] -and $pathToFile.Contains("\")) {
                            if (-not (Test-Path -LiteralPath $pathToFile -ErrorAction SilentlyContinue)) {
                                $res.Add(@{
                                    Type        = "Arquivo de Ajuda Inválido"
                                    Path        = $key.PSPath
                                    DisplayPath = "Help File"
                                    Location    = $pathToFile
                                    Tag         = @{ Path = $key.PSPath; ValueName = $helpFile }
                                })
                            }
                        }
                    }
                }
            }

            # --- 6. Cache MUI Obsoleto ---
            $mui = "HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\MuiCache"
            if (Test-Path $mui) {
                $key = Get-Item -Path $mui
                foreach ($val in $key.GetValueNames()) {
                    if ($val -like "*:\*") {
                        $exe = $val.Split(',')[0]
                        if ($exe.Contains(".exe")) {
                            $exeIndex = $exe.ToLower().IndexOf(".exe")
                            $exe = $exe.Substring(0,$exeIndex+4)
                        }
                        
                        $exeClean = $exe.Trim('"')
                        if ($exeClean -match "^[a-zA-Z]:\\" -and -not (Test-Path -LiteralPath $exeClean -ErrorAction SilentlyContinue)) {
                            $res.Add(@{
                                Type        = "Cache MUI Obsoleto"
                                Path        = $key.PSPath
                                DisplayPath = $key.Name
                                Location    = "Executável: $exe"
                                Tag         = @{ Path = $key.PSPath; ValueName = $val }
                            })
                        }
                    }
                }
            }

            # --- 7. Caminhos de Aplicativos Invalidos (App Paths) ---
            $appPathsKey = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths"
            if (Test-Path $appPathsKey) {
                Get-ChildItem -Path $appPathsKey -ErrorAction SilentlyContinue | ForEach-Object {
                    $defaultVal = $_.GetValue($null)
                    if ($defaultVal -and ($defaultVal -match "\.exe") -and -not (Test-Path -LiteralPath ($defaultVal -replace '"','') -ErrorAction SilentlyContinue)) {
                        $res.Add(@{
                            Type        = "App Path Inválido"
                            Path        = $_.PSPath
                            DisplayPath = $_.PSChildName
                            Location    = $defaultVal
                            Tag         = $_.PSPath
                        })
                    }
                }
            }

            # --- 8. Regras de Firewall Obsoletas ---
            $firewallKey = "HKLM:\SYSTEM\CurrentControlSet\Services\SharedAccess\Parameters\FirewallPolicy\FirewallRules"
            if (Test-Path $firewallKey) {
                $fwRules = Get-Item -Path $firewallKey
                foreach ($ruleName in $fwRules.GetValueNames()) {
                    $ruleValue = $fwRules.GetValue($ruleName)
                    if ($ruleValue -match "App=([^|]+)") {
                        $appPath = $matches[1]
                        $expandedPath = $ExecutionContext.InvokeCommand.ExpandString($appPath)
                        if ($expandedPath -notlike "*\Windows\System32\*" -and $expandedPath -like "*\*" -and -not (Test-Path -LiteralPath $expandedPath -ErrorAction SilentlyContinue)) {
                            $res.Add(@{
                                Type        = "Regra Firewall Obsoleta"
                                Path        = $fwRules.PSPath
                                DisplayPath = "Firewall Rule"
                                Location    = $appPath
                                Tag         = @{ Path = $fwRules.PSPath; ValueName = $ruleName }
                            })
                        }
                    }
                }
            }

            # --- 9. Extensoes de Arquivo Nao Usadas (User FileExts) ---
            $fileExtsKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts"
            if (Test-Path $fileExtsKey) {
                Get-ChildItem -Path $fileExtsKey -ErrorAction SilentlyContinue | ForEach-Object {
                    $ext = $_.PSChildName
                    $hasUserChoice = Test-Path "$($_.PSPath)\UserChoice"
                    $hasOpenWith   = Test-Path "$($_.PSPath)\OpenWithList"
                    if (-not $hasUserChoice) {
                        $mruList = $null
                        if ($hasOpenWith) {
                            $mruList = (Get-ItemProperty -Path "$($_.PSPath)\OpenWithList" -Name "MRUList" -ErrorAction SilentlyContinue).MRUList
                        }
                        if (-not $mruList) {
                            $res.Add(@{
                                Type        = "Extensão não usada"
                                Path        = $_.PSPath
                                DisplayPath = $ext
                                Location    = "HKCU\...\FileExts"
                                Tag         = $_.PSPath
                            })
                        }
                    }
                }
            }

# --- 10. Erros ActiveX/COM (CLSID) - FINAL (COM CONTADOR DE PROTEGIDOS) ---
            $root = [Microsoft.Win32.Registry]::ClassesRoot
            $clsidKey = $root.OpenSubKey("CLSID")
            if ($clsidKey) {
                $subKeyNames = $clsidKey.GetSubKeyNames()
                
                # Identificador de seguranca para Administradores
                $adminSid = New-Object System.Security.Principal.SecurityIdentifier([System.Security.Principal.WellKnownSidType]::BuiltinAdministratorsSid, $null)
                $protectedCount = 0

                foreach ($name in $subKeyNames) {
                    $subKey = $null
                    try {
                        # Abre apenas para LEITURA
                        $subKey = $clsidKey.OpenSubKey($name) 
                        
                        if ($subKey) {
                            $shouldSkip = $false

                            # --- FILTRO DE SEGURANCA ---
                            try {
                                $acl = $subKey.GetAccessControl()
                                $ownerSid = $acl.GetOwner([System.Security.Principal.SecurityIdentifier]).Value
                                
                                # 1. Checagem de Dono (Owner)
                                if ($ownerSid -match "^S-1-5-80-" -or 
                                    $ownerSid -match "^S-1-5-18$" -or 
                                    $ownerSid -match "^S-1-5-19$" -or 
                                    $ownerSid -match "^S-1-5-20$") {
                                    $shouldSkip = $true
                                }

                                # 2. Checagem de Permissoes Explicitas
                                if (-not $shouldSkip) {
                                    $hasDeleteRight = $false
                                    $rules = $acl.GetAccessRules($true, $true, [System.Security.Principal.SecurityIdentifier])
                                    foreach ($rule in $rules) {
                                        if ($rule.IdentityReference.Value -eq $adminSid.Value -or 
                                            $rule.IdentityReference.Value -eq [System.Security.Principal.WindowsIdentity]::GetCurrent().User.Value) {
                                            if (($rule.FileSystemRights -band [System.Security.AccessControl.RegistryRights]::Delete) -eq [System.Security.AccessControl.RegistryRights]::Delete -or 
                                                ($rule.FileSystemRights -band [System.Security.AccessControl.RegistryRights]::FullControl) -eq [System.Security.AccessControl.RegistryRights]::FullControl) {
                                                if ($rule.AccessControlType -eq "Allow") { $hasDeleteRight = $true }
                                            }
                                        }
                                    }
                                    if (-not $hasDeleteRight) { $shouldSkip = $true }
                                }
                            } catch {
                                $shouldSkip = $true
                            }

                            if ($shouldSkip) { 
                                $protectedCount++
                                $subKey.Close()
                                continue 
                            }
                            # ---------------------------

                            # Logica Original: Verifica existencia do arquivo
                            foreach ($serverType in @("InProcServer32","LocalServer32")) {
                                $serverKey = $null
                                try {
                                    $serverKey = $subKey.OpenSubKey($serverType)
                                    if ($serverKey) {
                                        $path = $serverKey.GetValue("")
                                        if (-not [string]::IsNullOrWhiteSpace($path)) {
                                            $cleanPath = $path.Replace('"','').Split('/')[0].Trim()
                                            if ($cleanPath.Length -gt 3 -and $cleanPath[1] -eq ':' -and -not [System.IO.File]::Exists($cleanPath)) {
                                                $res.Add(@{
                                                    Type        = "Erros ActiveX/COM"
                                                    Path        = "HKCR\CLSID\$name"
                                                    DisplayPath = "CLSID Inválido"
                                                    Location    = $path
                                                    Tag         = "HKCR:\CLSID\$name"
                                                })
                                            }
                                        }
                                        $serverKey.Close()
                                    }
                                } catch {
                                    if ($serverKey) { $serverKey.Close() }
                                }
                            }
                            $subKey.Close()
                        }
                    } catch {
                        if ($subKey) { $subKey.Close() }
                    }
                }
                $clsidKey.Close()
                
                # Feedback visual no log para o usuario saber que o filtro esta ativo
                if ($protectedCount -gt 0) {
                    Update-Status " ... Info: $protectedCount chaves de sistema protegidas foram ignoradas por segurança."
                }
            }
    @{ Issues = @($res.ToArray()); Protected = $protectedCount }
}

function Analyze-RegistryIssues {
    if ($script:regBusy) { Update-Status "AVISO: já existe uma operação de registro em andamento (segundo plano). Aguarde terminar."; return }
    Set-AZRegBusy $true
    $analyzeRegButton.Enabled = $false
    $backupRegButton.Enabled  = $false
    $cleanRegButton.Enabled   = $false
    $regCleanerListView.Items.Clear()
    $regCleanerSummaryLabel.Text = "Analisando o registro em segundo plano..."
    Update-Status "Registro: análise iniciada em segundo plano (varre milhares de chaves; você pode continuar usando o programa)."
    $script:regSw = [Diagnostics.Stopwatch]::StartNew()
    Start-AZAsync -Work $script:regAnalyzeWork -OnDone {
        param($r)
        try {
            $out = @($r | Where-Object { $_ -is [hashtable] -and $_.ContainsKey('Issues') }) | Select-Object -Last 1
            $regCleanerListView.BeginUpdate()
            try {
                $i = 1
                foreach ($issue in @($out.Issues)) {
                    $item = New-Object System.Windows.Forms.ListViewItem($i.ToString())
                    $item.SubItems.Add($issue.Type)        | Out-Null
                    $item.SubItems.Add($issue.DisplayPath) | Out-Null
                    $item.SubItems.Add($issue.Location)    | Out-Null
                    $item.Tag = $issue.Tag
                    $item.Checked = $true
                    $regCleanerListView.Items.Add($item) | Out-Null
                    $i++
                }
            } finally { $regCleanerListView.EndUpdate(); $regCleanerListView.AutoResizeColumns(1) }
            if ($out.Protected -gt 0) { Update-Status " ... Info: $($out.Protected) chaves de sistema protegidas foram ignoradas por segurança." }
            Update-Status "Registro: análise concluída em $([int]$script:regSw.Elapsed.TotalSeconds) s — $($regCleanerListView.Items.Count) item(ns) encontrado(s)."
        } catch { Update-Status "ERRO ao mostrar o resultado da análise do registro: $($_.Exception.Message)" }
        Set-AZRegBusy $false
        $has = ($regCleanerListView.Items.Count -gt 0)
        $backupRegButton.Enabled = $has; $cleanRegButton.Enabled = $has; $analyzeRegButton.Enabled = $true
        $regCleanerSummaryLabel.Text = "Total de itens selecionados: $($regCleanerListView.CheckedItems.Count)"
    } -OnError {
        param($m)
        Update-Status "ERRO na análise do registro: $m"
        Set-AZRegBusy $false
        $analyzeRegButton.Enabled = $true
        $regCleanerSummaryLabel.Text = "Falha na análise do registro."
    }
}
$script:regBackupWork = {
    param($file, $keys)
    "Windows Registry Editor Version 5.00`r`n" | Out-File -FilePath $file -Encoding Unicode
    $n = 0
    foreach ($key in $keys) {
        $keyPath = $key.Replace("HKEY_CURRENT_USER", "HKCU").Replace("HKEY_LOCAL_MACHINE", "HKLM").Replace("Microsoft.PowerShell.Core\Registry::", "")
        $tmp = Join-Path $env:TEMP ("reg_temp_{0}.reg" -f [guid]::NewGuid().ToString('N'))
        Start-Process reg -ArgumentList "export `"$keyPath`" `"$tmp`" /y" -Wait -NoNewWindow
        if (Test-Path -LiteralPath $tmp) {
            Get-Content $tmp | Select-Object -Skip 2 | Add-Content -Path $file -Encoding Unicode
            Remove-Item $tmp -Force -ErrorAction SilentlyContinue
            $n++
        }
    }
    @{ Exported = $n; Total = @($keys).Count; File = $file }
}

function Backup-SelectedRegistryIssues {
    if ($script:regBusy) { Update-Status "AVISO: já existe uma operação de registro em andamento (segundo plano). Aguarde terminar."; return }
    $items = $regCleanerListView.CheckedItems
    if ($items.Count -eq 0) { return }

    $dlg = New-Object System.Windows.Forms.SaveFileDialog
    $dlg.Filter = "Arquivo de Registro (*.reg)|*.reg"
    $dlg.FileName = "AZTools_RegBackup_$(Get-Date -f 'yyyy-MM-dd_HHmmss').reg"
    if ($dlg.ShowDialog() -ne "OK") { return }

    $file = $dlg.FileName
    $keys = @($items | ForEach-Object { if ($_.Tag -is [string]) { $_.Tag } elseif ($_.Tag -is [hashtable]) { $_.Tag.Path } } | Select-Object -Unique)
    Set-AZRegBusy $true
    $analyzeRegButton.Enabled = $false; $backupRegButton.Enabled = $false; $cleanRegButton.Enabled = $false
    Update-Status "Registro: backup de $($keys.Count) chave(s) iniciado em segundo plano..."
    Start-AZAsync -Work $script:regBackupWork -ArgumentList @($file, $keys) -OnDone {
        param($r)
        $o = @($r | Where-Object { $_ -is [hashtable] -and $_.ContainsKey('Exported') }) | Select-Object -Last 1
        Update-Status "Registro: backup concluído ($($o.Exported) de $($o.Total) chave(s)) em '$($o.File)'."
        Set-AZRegBusy $false
        $analyzeRegButton.Enabled = $true; $backupRegButton.Enabled = $true; $cleanRegButton.Enabled = $true
    } -OnError {
        param($m)
        Update-Status "ERRO no backup do registro: $m"
        Set-AZRegBusy $false
        $analyzeRegButton.Enabled = $true; $backupRegButton.Enabled = $true; $cleanRegButton.Enabled = $true
    }
}
function Set-RegistryKeyFullControl {
    param ([string]$RegPath)
    try {
        # 1. Ativa privilegios
        [TokenPrivileges]::EnablePrivilege("SeTakeOwnershipPrivilege") | Out-Null
        [TokenPrivileges]::EnablePrivilege("SeRestorePrivilege") | Out-Null
        
        # 2. Logica de resolucao de caminho fisico (HKCR -> HKLM)
        # Remove prefixos estranhos do PSProvider
        $cleanPath = $RegPath -replace "Microsoft.PowerShell.Core\\Registry::", ""
        
        # Se for HKCR (Classes Root), 99% das vezes a permissao bloqueada esta no HKLM
        if ($cleanPath -match "^HKCR:|^HKEY_CLASSES_ROOT") {
            $subPath = $cleanPath -replace "^HKCR:\\|^HKCR:|^HKEY_CLASSES_ROOT\\", ""
            $hklmPath = "HKEY_LOCAL_MACHINE\SOFTWARE\Classes\$subPath"
            
            # Se existir no HKLM, mudamos o alvo para la, pois e la que o ACL vive
            if (Test-Path "Registry::$hklmPath") {
                $cleanPath = $hklmPath
            }
        }
        
        # Normaliza para padrao .NET
        $cleanPath = $cleanPath -replace "HKLM:", "HKEY_LOCAL_MACHINE"
        $cleanPath = $cleanPath -replace "HKCU:", "HKEY_CURRENT_USER"
        $cleanPath = $cleanPath -replace "HKCR:", "HKEY_CLASSES_ROOT"
        
        $psPath = "Registry::$cleanPath"

        # 3. Executa a troca de dono no caminho FISICO real
        $adminSid = New-Object System.Security.Principal.SecurityIdentifier([System.Security.Principal.WellKnownSidType]::BuiltinAdministratorsSid, $null)
        $adminAccount = $adminSid.Translate([System.Security.Principal.NTAccount])
        
        $acl = Get-Acl -Path $psPath -ErrorAction Stop
        $acl.SetOwner($adminSid)
        $rule = New-Object System.Security.AccessControl.RegistryAccessRule($adminAccount, "FullControl", "ContainerInherit, ObjectInherit", "None", "Allow")
        $acl.SetAccessRule($rule)
        
        Set-Acl -Path $psPath -AclObject $acl -ErrorAction Stop
        
        # Retorna o caminho fisico corrigido para que o comando de deletar use o mesmo
        return $cleanPath
    } catch {
        Update-Status "Falha de permissão em $RegPath : $($_.Exception.Message)"
        return $null
    }
}

$script:regCleanWork = {
    param($q, $entries)
    function Update-Status($m) { [void]$q.Enqueue([string]$m) }
    function Set-RegistryKeyFullControl {
        param ([string]$RegPath)
        try {
            # 1. Ativa privilegios
            [TokenPrivileges]::EnablePrivilege("SeTakeOwnershipPrivilege") | Out-Null
            [TokenPrivileges]::EnablePrivilege("SeRestorePrivilege") | Out-Null
            
            # 2. Logica de resolucao de caminho fisico (HKCR -> HKLM)
            # Remove prefixos estranhos do PSProvider
            $cleanPath = $RegPath -replace "Microsoft.PowerShell.Core\\Registry::", ""
            
            # Se for HKCR (Classes Root), 99% das vezes a permissao bloqueada esta no HKLM
            if ($cleanPath -match "^HKCR:|^HKEY_CLASSES_ROOT") {
                $subPath = $cleanPath -replace "^HKCR:\\|^HKCR:|^HKEY_CLASSES_ROOT\\", ""
                $hklmPath = "HKEY_LOCAL_MACHINE\SOFTWARE\Classes\$subPath"
                
                # Se existir no HKLM, mudamos o alvo para la, pois e la que o ACL vive
                if (Test-Path "Registry::$hklmPath") {
                    $cleanPath = $hklmPath
                }
            }
            
            # Normaliza para padrao .NET
            $cleanPath = $cleanPath -replace "HKLM:", "HKEY_LOCAL_MACHINE"
            $cleanPath = $cleanPath -replace "HKCU:", "HKEY_CURRENT_USER"
            $cleanPath = $cleanPath -replace "HKCR:", "HKEY_CLASSES_ROOT"
            
            $psPath = "Registry::$cleanPath"
    
            # 3. Executa a troca de dono no caminho FISICO real
            $adminSid = New-Object System.Security.Principal.SecurityIdentifier([System.Security.Principal.WellKnownSidType]::BuiltinAdministratorsSid, $null)
            $adminAccount = $adminSid.Translate([System.Security.Principal.NTAccount])
            
            $acl = Get-Acl -Path $psPath -ErrorAction Stop
            $acl.SetOwner($adminSid)
            $rule = New-Object System.Security.AccessControl.RegistryAccessRule($adminAccount, "FullControl", "ContainerInherit, ObjectInherit", "None", "Allow")
            $acl.SetAccessRule($rule)
            
            Set-Acl -Path $psPath -AclObject $acl -ErrorAction Stop
            
            # Retorna o caminho fisico corrigido para que o comando de deletar use o mesmo
            return $cleanPath
        } catch {
            Update-Status "Falha de permissão em $RegPath : $($_.Exception.Message)"
            return $null
        }
    }
    $cleaned = 0
    $failed = 0
        [TokenPrivileges]::EnablePrivilege("SeTakeOwnershipPrivilege") | Out-Null
        [TokenPrivileges]::EnablePrivilege("SeRestorePrivilege") | Out-Null

        $cleaned = 0
        $failed = 0

        # reg.exe sem prompt/travamento: stdin fechado, aspas/barras escapadas e timeout.
        # (valor terminado em '\' fazia o cmd.exe engolir o /f e o reg.exe ficava esperando "Yes/No" para sempre)
        function Invoke-RegDelete([string]$KeyPath, [string]$ValueName, [bool]$IsValue) {
            $qa = { param($s) '"' + ($s -replace '(\\+)$', '$1$1') + '"' }
            $argLine = 'delete ' + (& $qa $KeyPath)
            if ($IsValue) { $argLine += ' /v ' + (& $qa $ValueName) }
            $argLine += ' /f'
            $psi = New-Object System.Diagnostics.ProcessStartInfo
            $psi.FileName = Join-Path $env:SystemRoot 'System32\reg.exe'
            $psi.Arguments = $argLine
            $psi.UseShellExecute = $false
            $psi.CreateNoWindow = $true
            $psi.RedirectStandardInput = $true
            $psi.RedirectStandardOutput = $true
            $psi.RedirectStandardError = $true
            $p = [System.Diagnostics.Process]::Start($psi)
            try { $p.StandardInput.Close() } catch {}
            $so = $p.StandardOutput.ReadToEndAsync()
            $se = $p.StandardError.ReadToEndAsync()
            if (-not $p.WaitForExit(20000)) {
                try { $p.Kill() } catch {}
                return @{ Code = -1; Text = 'tempo esgotado (20s) no reg.exe' }
            }
            $p.WaitForExit()
            return @{ Code = $p.ExitCode; Text = ((@($so.Result, $se.Result) -join ' ').Trim()) }
        }

        # Ordena pelo tamanho do texto para tentar apagar subchaves antes das chaves pai (embora reg delete /f resolva isso)
        foreach ($item in $entries) {
            $tagData = $item.Tag
            $pathDisplay = if ($tagData -is [hashtable]) { $tagData.ValueName } else { $tagData }
            
            # --- CORREcÃO 1: Normalizacão dos Caminhos ---
            # $rawPath: Caminho original (pode conter Microsoft.PowerShell.Core\Registry::...)
            $rawPath = if ($tagData -is [hashtable]) { $tagData.Path } else { $tagData }
            
            # $cleanRegPath: Remove o prefixo do provedor do PowerShell para uso com ferramentas externas
            $cleanRegPath = $rawPath -replace "Microsoft.PowerShell.Core\\Registry::", ""

            # $regExePath: Formato OBRIGATÓRIO para o comando 'reg delete' (HKEY_...)
            # O cmd/reg.exe não entende HKCU: ou HKLM: com dois pontos
            $regExePath = $cleanRegPath -replace "^HKLM:\\", "HKEY_LOCAL_MACHINE\" `
                                        -replace "^HKCU:\\", "HKEY_CURRENT_USER\" `
                                        -replace "^HKCR:\\", "HKEY_CLASSES_ROOT\" `
                                        -replace "^HKLM:", "HKEY_LOCAL_MACHINE" `
                                        -replace "^HKCU:", "HKEY_CURRENT_USER" `
                                        -replace "^HKCR:", "HKEY_CLASSES_ROOT"

            Update-Status "Analisando: $pathDisplay"
            

            # --- CORREcÃO CRÍTICA: REMOcÃO DA VALIDAcÃO 'TEST-PATH' ---
            # A validacão prévia foi removida pois falha com chaves HKCR/CLSID virtuais,
            # impedindo a limpeza de itens que realmente existem.
            # Agora tentamos limpar direto.

            # ============================================================
            # VALIDACAO 2: Para CLSID, testa permissao antes de tentar
            # (BLOCO ORIGINAL MANTIDO CONFORME SOLICITADO)
            # ============================================================
            if ($rawPath -like "*CLSID*") {
                $canDelete = $false
                try {
                    $regKeyPath = $rawPath -replace "^HKCR:\\", "" `
                                           -replace "^HKLM:\\SOFTWARE\\Classes\\", "" `
                                           -replace "^HKCU:\\SOFTWARE\\Classes\\", "" `
                                           -replace "^Microsoft.PowerShell.Core\\Registry::HKEY_CLASSES_ROOT\\", ""

                    $testKey = $null
                    try {
                        $testKey = [Microsoft.Win32.Registry]::ClassesRoot.OpenSubKey(
                            $regKeyPath,
                            [Microsoft.Win32.RegistryKeyPermissionCheck]::ReadWriteSubTree,
                            [System.Security.AccessControl.RegistryRights]::ReadPermissions
                        )

                        if ($testKey) {
                            try {
                                $acl = $testKey.GetAccessControl([System.Security.AccessControl.AccessControlSections]::Access)
                                $currentUser = [System.Security.Principal.WindowsIdentity]::GetCurrent().User
                                $adminsSid = New-Object System.Security.Principal.SecurityIdentifier("S-1-5-32-544")

                                foreach ($rule in $acl.Access) {
                                    if ($rule.AccessControlType -eq [System.Security.AccessControl.AccessControlType]::Allow) {
                                        $identity = $rule.IdentityReference
                                        if ($identity -eq $currentUser -or $identity -eq $adminsSid) {
                                            $rights = $rule.RegistryRights
                                            if (($rights -band [System.Security.AccessControl.RegistryRights]::Delete) -or
                                                ($rights -band [System.Security.AccessControl.RegistryRights]::FullControl)) {
                                                $canDelete = $true
                                                break
                                            }
                                        }
                                    }
                                }
                            } catch { $canDelete = $false }
                            $testKey.Close()
                        }
                    } catch { $canDelete = $false }
                } catch { $canDelete = $false }

                if (-not $canDelete) {
                    Update-Status "   -> FALHA: Chave protegida pelo sistema (sem permissão Delete)"
                    $failed++
                    continue
                }
            }

            # ============================================================
            # Tenta liberar a chave e obtem o caminho fisico corrigido
            # ============================================================
            # Passamos o path original, a funcão Set-RegistryKeyFullControl lida com a traducão
            $physicalPath = Set-RegistryKeyFullControl -RegPath $rawPath

            # Se a funcão retornar nulo (falha) ou vazio, usamos nossa versão normalizada $regExePath
            if ([string]::IsNullOrWhiteSpace($physicalPath)) {
                $physicalPath = $regExePath
            } else {
                # Garante que o retorno da funcão de permissão também esteja limpo para o REG.EXE
                $physicalPath = $physicalPath -replace "Microsoft.PowerShell.Core\\Registry::", ""
            }

            # ============================================================
            # EXECUcÃO DA LIMPEZA (Com Fallback)
            # ============================================================
            try {
                $cmdSuccess = $false
                
                # TENTATIVA 1: Usando CMD / REG.EXE (Método Original)
                # Adicionada flag /f (force) explicitamente caso não estivesse
                if ($tagData -is [hashtable]) {
                    # Caso de VALORES
                    $valName = $tagData.ValueName
                    $rr = Invoke-RegDelete $physicalPath $valName $true
                    $res = $rr.Text
                    if ($rr.Code -eq 0) { $cmdSuccess = $true }
                } else {
                    # Caso de CHAVES
                    $rr = Invoke-RegDelete $physicalPath '' $false
                    $res = $rr.Text
                    if ($rr.Code -eq 0) { $cmdSuccess = $true }
                }

                if ($cmdSuccess) {
                    Update-Status "   -> SUCESSO: Removido."
                    $cleaned++
                } else {
                    # TENTATIVA 2: Fallback para PowerShell Nativo (Caso o caminho do REG.EXE esteja errado ou CMD falhe)
                    # Isso resolve casos onde caracteres especiais confundem o cmd.exe
                    try {
                        if ($tagData -is [hashtable]) {
                            Remove-ItemProperty -Path $rawPath -Name $tagData.ValueName -Force -ErrorAction Stop
                        } else {
                            Remove-Item -Path $rawPath -Recurse -Force -ErrorAction Stop
                        }
                        Update-Status "   -> SUCESSO (Via PowerShell): Removido."
                        $cleaned++
                    } catch {
                        # Se ambos falharem, reporta o erro original do CMD para debug
                        $errInfo = if ($res) { $res.Trim() } else { $_.Exception.Message }
                        Update-Status "   -> FALHA: $errInfo"
                        $failed++
                    }
                }

            } catch {
                Update-Status "   -> ERRO CRÍTICO: $($_.Exception.Message)"
                $failed++
            }
        }

        Update-Status "===================================================="
        Update-Status "Limpeza concluída!"
        Update-Status "Removidos com sucesso: $cleaned"
        if ($failed -gt 0) {
            Update-Status "Falhas (protegidos ou inacessíveis): $failed"
        }
        Update-Status "===================================================="
    @{ Cleaned = $cleaned; Failed = $failed }
}

function Clean-SelectedRegistryIssues {
    if ($script:regBusy) { Update-Status "AVISO: já existe uma operação de registro em andamento (segundo plano). Aguarde terminar."; return }
    $items = $regCleanerListView.CheckedItems
    if ($items.Count -eq 0) { return }

    if (-not (Confirm-Action "Executar Limpeza profunda?`n`nIsso usara privilegios de Posse (Ownership) para apagar os itens protegidos.`n`nA limpeza roda em segundo plano: você pode continuar usando o programa.")) { return }

    # entradas (ordenadas pelo tamanho do caminho: subchaves antes das chaves pai)
    $entries = @(foreach ($item in ($items | Sort-Object { $_.SubItems[2].Text.Length } -Descending)) { [pscustomobject]@{ Tag = $item.Tag } })
    Set-AZRegBusy $true
    $analyzeRegButton.Enabled = $false; $backupRegButton.Enabled = $false; $cleanRegButton.Enabled = $false
    Update-Status "Registro: limpeza de $($entries.Count) item(ns) iniciada em segundo plano..."
    Start-AZAsync -Work $script:regCleanWork -ArgumentList @($script:regQueue, $entries) -OnDone {
        param($r)
        Set-AZRegBusy $false
        $o = @($r | Where-Object { $_ -is [hashtable] -and $_.ContainsKey('Cleaned') }) | Select-Object -Last 1
        Update-Status "Registro: limpeza concluída — removidos: $($o.Cleaned); falhas: $($o.Failed). Reanalisando..."
        Analyze-RegistryIssues
    } -OnError {
        param($m)
        Update-Status "ERRO na limpeza do registro: $m"
        Set-AZRegBusy $false
        $analyzeRegButton.Enabled = $true; $backupRegButton.Enabled = $true; $cleanRegButton.Enabled = $true
    }
}

# ---------- icones dos programas na arvore (real quando instalado; senao um glifo semelhante ao tipo) ----------
$script:azAppIconBase = @{}    # chave -> Bitmap 16x16
$script:azAppIconOrder = New-Object System.Collections.ArrayList   # ordem = indice 2.. no ImageList
$script:azUninstallIndex = $null

function Get-AZUninstallIndex {
    if ($null -ne $script:azUninstallIndex) { return $script:azUninstallIndex }
    $list = New-Object System.Collections.ArrayList
    foreach ($p in @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*')) {
        try {
            foreach ($k in @(Get-ItemProperty -Path $p -ErrorAction SilentlyContinue)) {
                if ($k.DisplayName) { [void]$list.Add([pscustomobject]@{ Name = "$($k.DisplayName)"; Icon = "$($k.DisplayIcon)"; Loc = "$($k.InstallLocation)" }) }
            }
        } catch { }
    }
    $script:azUninstallIndex = $list
    return $list
}

function Get-AZAppExeIcon([string]$Name) {
    # procura o programa instalado e extrai o icone do executavel (retorna Bitmap 16x16 ou $null)
    try {
        $rx = New-Object System.Text.RegularExpressions.Regex(("(?<!\w)" + [regex]::Escape($Name) + "(?!\w)"), [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
        foreach ($e in (Get-AZUninstallIndex)) {
            if (-not $rx.IsMatch($e.Name)) { continue }
            $path = $null
            if ($e.Icon) {
                $p = ($e.Icon -split ',')[0].Trim().Trim('"')
                $p = [Environment]::ExpandEnvironmentVariables($p)
                if ($p -and (Test-Path -LiteralPath $p -PathType Leaf -ErrorAction SilentlyContinue)) { $path = $p }
            }
            if (-not $path -and $e.Loc -and (Test-Path -LiteralPath $e.Loc -PathType Container -ErrorAction SilentlyContinue)) {
                $exe = Get-ChildItem -LiteralPath $e.Loc -Filter *.exe -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -notmatch 'unins|setup|update|crash|helper' } | Select-Object -First 1
                if ($exe) { $path = $exe.FullName }
            }
            if (-not $path) { continue }
            $ic = [System.Drawing.Icon]::ExtractAssociatedIcon($path)
            if (-not $ic) { continue }
            $bmp = New-Object System.Drawing.Bitmap(16, 16, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
            $g = [System.Drawing.Graphics]::FromImage($bmp); $g.InterpolationMode = 'HighQualityBicubic'; $g.SmoothingMode = 'AntiAlias'
            $g.DrawImage($ic.ToBitmap(), 0, 0, 16, 16); $g.Dispose(); $ic.Dispose()
            return $bmp
        }
    } catch { }
    return $null
}

function Get-AZAppGlyph([string]$Name, [bool]$IsShortcut) {
    # glifo (Segoe MDL2 Assets) semelhante ao tipo da solucao
    if ($IsShortcut) { return 0xE71B }
    switch -Regex ($Name) {
        'chrome|firefox|edge|brave|opera|vivaldi|browser|navegador' { return 0xE774 }
        'teams|zoom|slack|skype|whatsapp|telegram|discord|webex|meet|chat' { return 0xE8BD }
        'voip|phone|softphone|3cx|zoiper|linphone|ramal|telefon' { return 0xE717 }
        'anydesk|teamviewer|rustdesk|vnc|remote|rdp|connect|acesso|supremo|splashtop|screenconnect|dameware' { return 0xE7F4 }
        'antiv|security|seguran|defender|trend|endpoint|crowdstrike|sentinel|eset|kaspersky|malware|firewall|vpn|forti|sophos|bitwarden|keepass|password' { return 0xE72E }
        'zip|rar|archiver|compress' { return 0xE7B8 }
        'office|word|excel|powerpoint|outlook|acrobat|pdf|reader|notepad|libre|onenote|document|foxit|sumatra' { return 0xE8A5 }
        'vlc|media|spotify|player|audio|video|obs|camtasia|youtube|music' { return 0xE768 }
        'code|git|python|java|node|putty|ssh|winscp|filezilla|studio|sdk|powershell|terminal|docker|postman|jdk|dev' { return 0xE943 }
        'onedrive|dropbox|drive|cloud|sync|nextcloud|box' { return 0xE753 }
        'print|impress|scanner|hp smart' { return 0xE749 }
        default { return 0xE71D }
    }
}

function New-AZGlyphBitmap([int]$Code) {
    $bmp = New-Object System.Drawing.Bitmap(16, 16, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp); $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
    $brush = New-Object System.Drawing.SolidBrush($script:themeColors.Accent)
    $font = New-Object System.Drawing.Font('Segoe MDL2 Assets', 11)
    $sf = New-Object System.Drawing.StringFormat; $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
    $g.DrawString([string][char]$Code, $font, $brush, (New-Object System.Drawing.RectangleF(0, 0, 16, 16)), $sf)
    $g.Dispose(); $brush.Dispose(); $font.Dispose(); $sf.Dispose()
    return $bmp
}

function Get-AZAppIconIndex([string]$Name, [bool]$IsShortcut = $false, [bool]$Installed = $false) {
    # devolve o indice da imagem (>= 2) do programa; registra o icone na primeira vez
    $key = if ($IsShortcut) { "sc:$Name" } else { "app:$Name" }
    # se antes nao estava instalado (so glifo) e agora esta, tenta o icone real
    if ($script:azAppIconBase.ContainsKey($key) -and -not $IsShortcut -and $Installed -and $script:azAppIconBase[$key].Kind -eq 'glyph' -and -not $script:azAppIconBase[$key].Tried) {
        $script:azAppIconBase[$key].Tried = $true
        $real = Get-AZAppExeIcon $Name
        if ($real) { $script:azAppIconBase[$key].Bmp.Dispose(); $script:azAppIconBase[$key].Bmp = $real; $script:azAppIconBase[$key].Kind = 'exe' }
    }
    if (-not $script:azAppIconBase.ContainsKey($key)) {
        $bmp = $null
        if (-not $IsShortcut -and $Installed) { $bmp = Get-AZAppExeIcon $Name }
        $kind = 'exe'
        if (-not $bmp) { $bmp = New-AZGlyphBitmap (Get-AZAppGlyph $Name $IsShortcut); $kind = 'glyph' }
        $script:azAppIconBase[$key] = @{ Bmp = $bmp; Kind = $kind; Tried = [bool]$Installed; Code = $(if ($kind -eq 'glyph') { Get-AZAppGlyph $Name $IsShortcut } else { 0 }) }
        [void]$script:azAppIconOrder.Add($key)
    }
    return (2 + $script:azAppIconOrder.IndexOf($key))
}

function Populate-AppsTreeView {
    $script:azUninstallIndex = $null
    $appsTreeView.BeginUpdate()
    try {
        $appsTreeView.Nodes.Clear()

        # Lista de nomes instalados (registro/Store) para consulta rapida
        $installedList = @()
        if ($script:cachedInstalledApps) { $installedList = @($script:cachedInstalledApps.Keys) }

        # Funcao auxiliar para criar e colorir os nos.
        # Desempenho: regex criada UMA vez por app e laco com 'break' (antes: pipeline Where-Object por app).
        # Lookarounds no lugar de \b: nomes como "Notepad++" passam a casar corretamente.
        function New-AppNode($appName, $categoryNode, $chocoPackage, [bool]$isCustom = $false, [bool]$isShared = $false) {
            $node = New-Object System.Windows.Forms.TreeNode("$appName")
            $node.Tag = $appName   # nome original: usado para localizar a tarefa mesmo apos o texto ser anotado
            $pkgKey = if ($chocoPackage) { "$chocoPackage".ToLower() } else { $null }

            $match = $false
            $rx = New-Object System.Text.RegularExpressions.Regex(("(?<!\w)" + [regex]::Escape($appName) + "(?!\w)"), [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
            foreach ($n in $installedList) { if ($rx.IsMatch($n)) { $match = $true; break } }
            $chocoVersion = if ($pkgKey -and $script:chocoInstalledMap -and $script:chocoInstalledMap.ContainsKey($pkgKey)) { $script:chocoInstalledMap[$pkgKey] } else { $null }
            if ($match -or $chocoVersion) {
                $node.Text += $(if ($chocoVersion) { " (Instalado v$chocoVersion)" } else { " (Instalado)" })
                $node.ForeColor = (Get-AZSemanticColor 'Ok')
                $node.Checked = $false # Desmarca por padrao se ja estiver instalado
            }
            # Nova versao disponivel segundo 'choco outdated'
            if ($pkgKey -and $script:chocoOutdatedMap -and $script:chocoOutdatedMap.ContainsKey($pkgKey)) {
                $node.Text += " -> NOVA VERSÃO v$($script:chocoOutdatedMap[$pkgKey])"
                $node.ForeColor = (Get-AZSemanticColor 'Warn')
            }
            if ($isShared) { $node.Text += " [compartilhado]" } elseif ($isCustom) { $node.Text += " [personalizado]" }
            $ii = Get-AZAppIconIndex $appName $false ([bool]($match -or $chocoVersion))
            $node.ImageIndex = $ii; $node.SelectedImageIndex = $ii
            $categoryNode.Nodes.Add($node) | Out-Null
        }

        # Cria as categorias da arvore
        $recomm = New-Object System.Windows.Forms.TreeNode("Aplicativos Recomendados")
        $optional = New-Object System.Windows.Forms.TreeNode("Aplicativos Opcionais")
        $remoteAccess = New-Object System.Windows.Forms.TreeNode("Acessos Remotos")
        $shortcuts = New-Object System.Windows.Forms.TreeNode("Atalhos da Web")

        # Popula as categorias a partir da configuracao central (inclui os itens personalizados)
        foreach ($a in @($script:config.RecommendedApps)) { New-AppNode -appName $a.Name -categoryNode $recomm -chocoPackage $a.ChocoPackage -isCustom ([bool]$a.Custom) -isShared ([bool]$a.Shared) }
        foreach ($a in @($script:config.OptionalApps))    { New-AppNode -appName $a.Name -categoryNode $optional -chocoPackage $a.ChocoPackage -isCustom ([bool]$a.Custom) -isShared ([bool]$a.Shared) }
        foreach ($a in @($script:config.RemoteAccessApps)) { New-AppNode -appName $a.Name -categoryNode $remoteAccess -chocoPackage $a.ChocoPackage -isCustom ([bool]$a.Custom) -isShared ([bool]$a.Shared) }
        foreach ($s in @($script:config.WebShortcuts)) {
            $sn = New-Object System.Windows.Forms.TreeNode($(if ($s.Shared) { "Criar Atalho: $($s.Name) [compartilhado]" } elseif ($s.Custom) { "Criar Atalho: $($s.Name) [personalizado]" } else { "Criar Atalho: $($s.Name)" }))
            $sn.Tag = "Criar Atalho: $($s.Name)"
            $si = Get-AZAppIconIndex "$($s.Name)" $true
            $sn.ImageIndex = $si; $sn.SelectedImageIndex = $si
            $shortcuts.Nodes.Add($sn) | Out-Null
        }

        foreach ($c in @($recomm, $optional, $remoteAccess, $shortcuts)) { $c.ImageIndex = 1; $c.SelectedImageIndex = 1 }
        if (Get-Command Set-AZTreeRunIcons -ErrorAction SilentlyContinue) { Set-AZTreeRunIcons }
        $appsTreeView.Nodes.AddRange(@($recomm, $optional, $remoteAccess, $shortcuts))
        $appsTreeView.ExpandAll()
        if ($appsTreeView.Nodes.Count -gt 0) { $appsTreeView.Nodes[0].EnsureVisible() }
    } finally {
        $appsTreeView.EndUpdate()
    }
}

