# --- LOGICA PRINCIPAL E EVENTOS ---

# =================================================================================================
# Todas as tarefas com Confirm-Action serao marcadas como Interativas.
# =================================================================================================
$systemTasks = [ordered]@{
    "Validar/Alterar Nome da Máquina"          = @{ Action = { Handle-Hostname }; Interactive = $true }
    "Ativar o Windows (Precisa da Chave)"                         = @{ Action = { Activate-Windows }; Interactive = $true }
    "Instalar Gerenciador de Pacotes Chocolatey" = { Install-Chocolatey }
    "Instalar Microsoft Visual C++ Runtimes"   = { Install-VCRedist }
    "Instalar .NET Framework (Mais Recente)"     = { Install-DotNetFX }
    "Instalar .NET Framework 3.5"              = { Install-DotNetFX35 }
    "Instalar .NET Framework 4.8"              = { Install-DotNetFX48 }
    "Instalar DirectX"                         = { Install-DirectX }
    "Travar Windows na versão 25H2 (impede atualizar para versões mais novas)" = { Set-TargetReleaseVersion }
    "Validar integração com Active Directory / Entra ID (resultado no log)" = { Test-DirectoryIntegration }
    "Diagnosticar versão do Windows e travas de atualização (resultado no log)" = { Show-WindowsUpdateStatus }
    "Liberar versão do Windows (remove trava 25H2, adiamentos e pausas)" = @{ Action = { Remove-WindowsUpdateVersionLock }; Interactive = $true }
    "Atualizar para a ÚLTIMA versão do Windows 11 (forçar - Assistente da Microsoft)" = @{ Action = { Install-LatestWindowsFeatureUpdate }; Interactive = $true }
    "Forçar Todas as Atualizações do Windows (Vai pedir para reiniciar)"  = { Force-WindowsUpdates }
    "Resumo do Sistema (Modelo, Serial, Windows, RAM, Disco, Uptime)" = { Show-SystemSummary }
    "Exportar Inventário de Softwares (CSV na Área de Trabalho)"      = { Export-SoftwareInventory }
}

$personalizationTasks = [ordered]@{
    "Configurar Tema e Barra de Tarefas"       = { Configure-System-ThemeAndTaskbar }
    "Configurar Wallpaper do Windows (com Seleção)" = @{ Action = { Configure-System-Wallpaper }; Interactive = $true }
    "Instalar Fundos do Microsoft Teams"  = @{ Action = { Configure-Teams-Backgrounds }; Interactive = $true }
}

$debloatTasks = [ordered]@{
    "Desativar Telemetria"                     = @{ Action = { Disable-Telemetry }; Interactive = $true }
    "Ajustar para Melhor Desempenho"           = @{ Action = { Adjust-For-Performance }; Interactive = $true }
    "Limpar Prefetch do Windows"               = @{ Action = { Clean-Prefetch }; Interactive = $true }
    "Esvaziar Lixeira"                         = @{ Action = { Empty-RecycleBin }; Interactive = $true }
    "Executar Limpeza de Disco Avançada (Demorado)"       = @{ Action = { Disk-Cleanup }; Interactive = $true }
    "Limpar Arquivos Temporários de Instalação (Demorado)" = @{ Action = { Clean-TempFiles }; Interactive = $true }
}

$maintenanceTasks = [ordered]@{
    "Verificar Integridade do Sistema (SFC)"       = { Run-SFC-Scan }
    "Reparar Imagem do Windows (DISM)"             = { Run-DISM-Repair }
    "Verificar Disco (Chkdsk - requer reinicialização)" = @{ Action = { Run-Chkdsk }; Interactive = $true }
    "Limpar Cache de DNS"                          = { Flush-DNS-Cache }
    "Redefinir Catálogo Winsock (requer reinicialização)" = { Reset-Winsock }
	"Redefinir Pesquisa do Windows (WebExperience) - Quando menu iniciar estiver lento" = { Start-ResetWebExperience } 
    "Manutenção OneDrive"                          = @{ Action = { Validate-And-Repair-OneDrive }; Interactive = $true }
    "Verificar Novas Versões de Apps (Chocolatey)" = { Report-ChocoUpdates }
    "Atualizar Todos os Apps (Chocolatey - choco upgrade all)" = { Update-AllChocoApps }
    "Limpar Fila de Impressão (Reinicia o Spooler)" = @{ Action = { Clear-PrintQueue }; Interactive = $true }
    "Limpar Cache da Microsoft Store (wsreset)"    = { Reset-StoreCache }
}

# --- Tarefas de software (padrao + personalizados) ---
Load-AZSharedCache   # ultima configuracao compartilhada conhecida (funciona offline)
Merge-AZCustomApps
Build-AppTasks

$endpointSecurityTasks = [ordered]@{
    "Instalar Trend Micro (Subscrição NFR)" = { Install-TrendMicroAgent -SubscriptionType "NFR" -ActivationUrl "https://wfbs-svc-nabu.trendmicro.com/scansource_br:f80e424527c74decad12f7d4f519d706/download/pt/view/activation_mgclink?id=la8EQHxcCAR-qQ2yx9sL6wZQpAVk-iRH6T9w5U1zRDGn13cJ3T-PisiQ74SfuUBUYegl6tmbSzq25eoUyFljyJi9vNiPYLzKPT_r-JQvLFSV7ZundxYfo8PTuN8e_vgne9ZyQHNJZEwAuBEnvpczbw%3D%3D&store=1&pscd=scd6GSqa" }
    "Instalar Trend Micro (Subscrição Paga)" = { Install-TrendMicroAgent -SubscriptionType "Paga" -ActivationUrl "https://wfbs-svc-nabu.trendmicro.com/scansource_br:f80e424527c74decad12f7d4f519d706/download/en/view/activation_mgclink?id=c_PkZgH9vGVgXwp4nTZjNxJY8zsDLWE7eI8Z1sxW3282gCYv7DtA0WUrTcF8c6SDZV2aACx-Y0C4aHBbLJp4IssPsmadDKR42iBZKqHWmGfxsVb0U7F234d8D50LOwUPwNjqOk_SFeDWXv6xZUh3SQ%3D%3D&store=1&pscd=wzjvpzqa" }
}

# --- Botao "Executar" por item (lista) e icone de execucao (arvore de softwares) ---
function Invoke-AZRunSingle([string]$Name, $Definition) {
    if (-not $Definition) { Update-Status "AVISO: tarefa '$Name' não encontrada."; return }
    if (-not (Confirm-Action "Executar agora este item?`n`n$Name" "Executar item")) { return }
    $tasks = [System.Collections.ArrayList]::new()
    [void]$tasks.Add(@{ Name = $Name; Definition = $Definition })
    Start-Execution -CustomTasks $tasks -Title $Name
}

function Set-AZTreeRunIcons {
    # Icone 0 = botao "executar" (play); icone 1 = vazio (categorias). Recolorido conforme o tema.
    if (-not $appsTreeView) { return }
    try {
        $il = New-Object System.Windows.Forms.ImageList
        $il.ColorDepth = [System.Windows.Forms.ColorDepth]::Depth32Bit; $il.ImageSize = New-Object System.Drawing.Size(40, 18)
        $bmp = New-Object System.Drawing.Bitmap(40, 18, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $g = [System.Drawing.Graphics]::FromImage($bmp); $g.SmoothingMode = 'AntiAlias'
        $brush = New-Object System.Drawing.SolidBrush($script:themeColors.Accent)
        $g.FillRectangle($brush, 1, 2, 18, 14)
        $fg = New-Object System.Drawing.SolidBrush($script:themeColors.ForegroundButton)
        $font = New-Object System.Drawing.Font("Segoe UI Symbol", 8, [System.Drawing.FontStyle]::Bold)
        $sf = New-Object System.Drawing.StringFormat; $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
        $g.DrawString([string][char]0x25B6, $font, $fg, (New-Object System.Drawing.RectangleF(1, 2, 18, 14)), $sf)
        $g.Dispose(); $brush.Dispose(); $fg.Dispose(); $font.Dispose(); $sf.Dispose()
        [void]$il.Images.Add($bmp)
        [void]$il.Images.Add((New-Object System.Drawing.Bitmap(40, 18, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)))
        # indice 2..: botao executar + icone do programa (20 px de play, 2 de espaco, 16 do icone)
        foreach ($key in @($script:azAppIconOrder)) {
            $rec = $script:azAppIconBase[$key]
            if ($rec.Kind -eq 'glyph') { $rec.Bmp.Dispose(); $rec.Bmp = New-AZGlyphBitmap $rec.Code }   # recolore conforme o tema
            $comp = New-Object System.Drawing.Bitmap(40, 18, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
            $cg = [System.Drawing.Graphics]::FromImage($comp)
            $cg.DrawImage($bmp, 0, 0, 20, 18); $cg.DrawImage($rec.Bmp, 22, 1, 16, 16); $cg.Dispose()
            [void]$il.Images.Add($comp)
        }
        $old =$appsTreeView.ImageList; $appsTreeView.ImageList = $il; if ($old) { $old.Dispose() }
    } catch { }
}

$appsTreeView.Add_MouseDown({
    param($sender, $e)
    if ($e.Button -ne [System.Windows.Forms.MouseButtons]::Left) { return }
    $h = $sender.HitTest($e.X, $e.Y)
    if ($h.Node -and $h.Location -eq [System.Windows.Forms.TreeViewHitTestLocations]::Image -and $h.Node.Nodes.Count -eq 0 -and $e.X -lt ($h.Node.Bounds.X - 20)) {
        $name = if ($h.Node.Tag) { [string]$h.Node.Tag } else { $h.Node.Text }
        $def = if ($script:appTasks.Contains($name)) { $script:appTasks[$name] } elseif ($script:shortcutTasks.Contains($name)) { $script:shortcutTasks[$name] } else { $null }
        Invoke-AZRunSingle $name $def
    }
})
Set-AZTreeRunIcons

# Clique no botao de execucao de uma lista: executa so aquele item
function Register-AZRunHandlers {
    $pairs = @(
        @($systemCheckedListBox, 'system'), @($maintenanceCheckedListBox, 'maintenance'), @($personalizationCheckedListBox, 'personalization'),
        @($debloatCheckedListBox, 'debloat'), @($endpointSecurityCheckedListBox, 'endpoint'))
    foreach ($p in $pairs) {
        $lb = $p[0]; $lb.Tag = $p[1]
        if ($lb.GetType().Name -eq 'AZRunListBox') {
            $lb.Add_RunItem({
                $name = "$($this.Items[$this.RunIndex])"
                $tbl = switch ($this.Tag) { 'system' { $systemTasks } 'maintenance' { $maintenanceTasks } 'personalization' { $personalizationTasks } 'debloat' { $debloatTasks } default { $endpointSecurityTasks } }
                Invoke-AZRunSingle $name $tbl[$name]
            })
        }
    }
}

# --- Populacao Inicial dos Controles ---
$systemTasks.Keys | ForEach-Object { $systemCheckedListBox.Items.Add($_, $false) }
$maintenanceTasks.Keys | ForEach-Object { $maintenanceCheckedListBox.Items.Add($_, $false) }
$personalizationTasks.Keys | ForEach-Object { $personalizationCheckedListBox.Items.Add($_, $false) }
Populate-AppsTreeView
$debloatTasks.Keys | ForEach-Object { $debloatCheckedListBox.Items.Add($_, $false) }
$endpointSecurityTasks.Keys | ForEach-Object { $endpointSecurityCheckedListBox.Items.Add($_, $false) }
Register-AZRunHandlers
Build-AZHome   # aba Home: templates e botoes de acao rapida
Build-AZDriversTab   # aba Drivers: inventario, verificacao de versoes e download
Build-AZComplianceTab   # aba Conformidade: checklist de programas e atualizacoes
Add-ListViewColumns $bloatwarePanel.Control @("(#)", "Nome", "Status")


# #############################################################################
# ####### INICIO DA ASSOCIACAO DE EVENTOS #######
# #############################################################################

# --- Evento do botao de MANUTENCAO COMPLETA (Choco + Registro) ---
$cleanChocoCacheButton.Add_Click({
    if (-not (Confirm-Action "Isso ira executar uma MANUTENÇÃO COMPLETA:`n`n1. Limpar registros órfãos do Windows.`n2. Atualizar o Choco e limpar seus caches.`n3. Forçar sincronia do Choco com o Windows.`n`nEste e o 'botão do pânico' para resolver problemas de instalação. Deseja continuar?")) { return }
    
    # Executa a limpeza de registro primeiro, pois ela pode ser a causa dos problemas do Choco
    Clean-OrphanedRegistryEntries

    # Executa a manutencao completa do Chocolatey
    Run-Task "Manutenção Completa do Chocolatey" {
        Ensure-ChocolateyIsInstalled | Out-Null
        $chocoExe = "$env:ProgramData\chocolatey\bin\choco.exe"
        
        Update-Status "--> ETAPA 1/2: Atualizando o Chocolatey e limpando caches..."
        & $chocoExe upgrade chocolatey -y -r
        $tempPath = Join-Path $env:ProgramData "chocolatey\temp"
        if (Test-Path $tempPath) { Remove-Item -Path "$tempPath\*" -Recurse -Force -ErrorAction SilentlyContinue }
        $downloadsPath = Join-Path $env:ProgramData "chocolatey\downloads"
        if (Test-Path $downloadsPath) { Remove-Item -Path "$downloadsPath\*" -Recurse -Force -ErrorAction SilentlyContinue }

        Update-Status "--> ETAPA 2/2: Iniciando Sincronização Forcada do Choco..."
        Update-Status "... Obtendo lista de pacotes do Chocolatey..."
        $chocoPackages = & $chocoExe list --local-only --exact --limit-output -r | ForEach-Object { ($_.Split('|')[0]) }
        
        Update-Status "... Re-verificando lista de programas do Registro do Windows..."
        $installedWindowsApps = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
        $regPaths = @("HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall", "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall", "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall")
        foreach ($p in $regPaths) {
            Get-ChildItem -Path $p -ErrorAction SilentlyContinue | ForEach-Object {
                $displayName = $_.GetValue("DisplayName")
                if (-not [string]::IsNullOrWhiteSpace($displayName)) {
                    $installedWindowsApps.Add($displayName) | Out-Null
                }
            }
        }
        
        Update-Status "... Comparando as listas para encontrar pacotes choco órfãos..."
        $orphanFound = $false
        foreach ($pkgName in $chocoPackages) {
            if ([string]::IsNullOrWhiteSpace($pkgName) -or $pkgName -eq 'chocolatey') { continue }
			$match = $installedWindowsApps | Where-Object { $_ -match "\b$([regex]::Escape($pkgName))\b" }
            if (-not $match) {
                $orphanFound = $true
                Update-Status "AVISO: Pacote Choco órfão detectado: '$pkgName'."
                Update-Status "--> Forçando desinstalação para limpar o registro do Choco..."
                & $chocoExe uninstall $pkgName --force -y -r
            }
        }

        if (-not $orphanFound) {
            Update-Status "... Nenhum pacote choco órfão encontrado. O Chocolatey esta sincronizado."
        }
        
        Update-Status "--> Manutenção concluída. Atualizando todas as listas no AZTools..."
        Refresh-AppLists
    }
})

# Evento para o timer que dispara as analises iniciais assim que a UI e exibida
$script:hasInitialized = $false

# Evento para o timer que monitora o progresso da execucao em segundo plano
$script:progressTimer.Add_Tick({
    if ($script:runs.Count -eq 0) { $script:progressTimer.Stop(); return }

    # Cada execucao tem a propria fila; todas dividem um orcamento de ~70 ms por tick (a janela nunca fica presa em rajadas de log)
    $budget = [System.Diagnostics.Stopwatch]::StartNew()
    $multi = ($script:runs.Count -gt 1)
    foreach ($run in @($script:runs)) {
        if ($run.Done) {
            # execucoes concluidas ficam visiveis por 20 s e saem da lista
            if ($run.DoneAt -and ((Get-Date) - $run.DoneAt).TotalSeconds -gt 20) {
                try { if ($run.Item) { $script:runsList.Items.Remove($run.Item) } } catch { }
                $script:runs.Remove($run); Set-AZRunsPanelHeight
            }
            continue
        }
        Read-AZRunQueue $run
        $prefix = if ($multi) { "[$($run.Short)] " } else { "" }
        $logBuf = New-Object System.Collections.Generic.List[string]
        while ($run.Msgs.Count -gt 0 -and $budget.ElapsedMilliseconds -lt 70) {
            $msg = $run.Msgs.Dequeue()
            if ($msg.StartsWith("TASKSTART:")) {
                $ps = $msg.Split(":", 4)
                $run.Idx = [int]$ps[1]; $run.BgTotal = [int]$ps[2]; $run.TaskName = $ps[3]; $run.Sub = 0; $run.TaskSw = [System.Diagnostics.Stopwatch]::StartNew()
                Update-AZRunPercent $run
            }
            elseif ($msg.StartsWith("PROGRESS:")) {
                $parts = $msg.Split(":")
                $percent = [int]$parts[1]; $taskName = $parts[2]
                if ($run.TaskName -and $run.TaskSw) { Add-AZTaskTime $run.TaskName $run.TaskSw.Elapsed.TotalSeconds }   # aprende a duracao da tarefa
                $run.Sub = 0
                $run.Percent = $run.Base + $run.Span * $percent / 100.0
                $run.StageText = "Tarefa $([math]::Round($percent * $run.BgTotal / 100.0)) de $($run.BgTotal) concluída: $taskName"
                $logBuf.Add("$prefix[$percent%] Executando: $taskName...")
            }
            elseif ($msg.StartsWith("LOG:")) {
                $logText = $msg.Substring(4)
                $logBuf.Add("$prefix$logText")
                # Tarefas que informam "[NN%] ..." movem a barra dentro da tarefa atual
                if ($logText -match '^\[(\d{1,3})%\]') { $run.Sub = [math]::Min(100, [int]$Matches[1]); Update-AZRunPercent $run }
            }
            elseif ($msg.StartsWith("COMPLETE:")) { $run.Failed = ($msg.Split(":")[1] -eq 'True') }
            elseif ($msg.StartsWith("REBOOT_REQUIRED:")) { $run.Reboot = ($msg.Split(":")[1] -eq 'True') }
        }
        Add-AZLogBatch $logBuf.ToArray()

        if ($run.Job.State -in @('Completed', 'Failed', 'Stopped') -and $run.Msgs.Count -eq 0 -and $run.Job.Queue.IsEmpty) {
            # (a execucao acabou e a fila de mensagens foi toda mostrada)
            Read-AZRunQueue $run
            $finalLog = @()
            while ($run.Msgs.Count -gt 0) { $m = $run.Msgs.Dequeue(); if ($m.StartsWith("COMPLETE:")) { $run.Failed = ($m.Split(":")[1] -eq 'True') } elseif ($m.StartsWith("REBOOT_REQUIRED:")) { $run.Reboot = ($m.Split(":")[1] -eq 'True') } elseif ($m.StartsWith("LOG:")) { $finalLog += "$prefix$($m.Substring(4))" } }
            # erros que escaparam das tarefas (excecoes nao tratadas no executor)
            foreach ($er in @($run.Job.Ps.Streams.Error | Select-Object -First 5)) { $finalLog += "${prefix}ERRO (execução): $($er.ToString())" }
            if ($finalLog.Count -gt 0) { Add-AZLogBatch $finalLog }
            if ($run.Job.State -eq 'Failed') { $run.Failed = $true }
            if ($run.Reboot) { $script:rebootRequired = $true }
            $run.Done = $true; $run.DoneAt = Get-Date; $run.Sw.Stop(); $run.Percent = 100
            $run.StageText = if ($run.Failed) { "Concluída com falhas" } else { "Concluída" }
            $run.StateText = if ($run.Failed) { "Falhas" } else { "OK" }
            if ($run.Item) { $run.Item.ForeColor = $(if ($run.Failed) { Get-AZSemanticColor 'Bad' } else { Get-AZSemanticColor 'Ok' }) }
            Stop-AZRun $run
            Update-Status "Execução '$($run.Title)' $(if ($run.Failed) { 'concluída com uma ou mais falhas' } else { 'concluída com sucesso' })."
            Play-AZSound $(if ($run.Failed) { "Error" } else { "Success" })

            if (-not (Test-AZRunsActive)) {
                $script:uiBeat.Activity = ""
                $anyFailed = (@($script:runs | Where-Object { $_.Failed }).Count -gt 0) -or $script:interactiveFailed
                Set-AZProgress 100 $(if ($anyFailed) { "Concluído com falhas" } else { "Concluído" }) $anyFailed
                $resetShutdownTimer.Invoke()   # reinicia a contagem de inatividade (15:00)
            }
            if ($script:dismRepairSuggested) {
                $script:dismRepairSuggested = $false
                [System.Windows.Forms.MessageBox]::Show("O Windows não encontrou os arquivos para instalar/alterar um ou mais recursos.`n`nRecomenda-se executar 'Reparar Imagem do Windows (DISM)' e 'Verificar Integridade do Sistema (SFC)'.", "Sugestão de Reparo", "OK", "Information")
            }
            if ($run.Reboot) {
                [System.Windows.Forms.MessageBox]::Show("A execução '$($run.Title)' requer que o computador seja reiniciado para aplicar as alterações.", "Reinicialização Necessária", "OK", "Warning")
            }
        }
    }
    Update-AZRunsUi
})

# --- Eventos dos Controles da Interface ---
# ===================================================================================
# Eventos Gerais e Finais
# ===================================================================================

$form.Add_FormClosing({
    param($s, $e)
    if ((Test-AZRunsActive) -and -not (Confirm-Action "Há execuções em andamento. Fechar agora interrompe todas.`n`nFechar mesmo assim?" "Fechar")) { $e.Cancel = $true; return }
    # Lembra o tamanho da janela (o normal, mesmo se fechar maximizada)
    try {
        $b = if ($form.WindowState -eq 'Normal') { $form.Size } else { $form.RestoreBounds.Size }
        $script:settings.WindowW = [int]$b.Width; $script:settings.WindowH = [int]$b.Height
        $script:settings.WindowMax = ($form.WindowState -eq 'Maximized')
        [void](Save-AZSettings)
    } catch {}
    # Encerra tarefas de fundo pendentes (runspaces)
    try { $script:asyncTimer.Stop(); foreach ($j in @($script:asyncJobs)) { try { $j.Ps.Stop() } catch {}; try { $j.Ps.Dispose() } catch {} }; $script:asyncJobs.Clear() } catch {}
    # --- CORREcaO CRiTICA: MATAR O TIMER ---
    if ($script:shutdownTimer) {
        $script:shutdownTimer.Stop()
        $script:shutdownTimer.Dispose()
        $script:shutdownTimer = $null
    }
    # ---------------------------------------

    # Limpeza de recursos: timers, jobs pendentes e o arquivo de log
    foreach ($t in @($script:progressTimer, $script:initialScanTimer)) { if ($t) { try { $t.Stop(); $t.Dispose() } catch {} } }
    Stop-AZAllRuns
    try { $script:uiBeatTimer.Stop(); $script:uiBeat.Quit = $true; if ($script:uiWatchdog) { $script:uiWatchdog.Dispose() } } catch {}
    if ($script:logWriter) { try { $script:logWriter.Flush(); $script:logWriter.Dispose() } catch {}; $script:logWriter = $null }
})

# Logica dos checkboxes da arvore de aplicativos (Pai marca Filho)
$appsTreeView.Add_AfterCheck({
    param($sender, $e)
    if ($script:isUpdatingChecks) { return }
    try {
        $script:isUpdatingChecks = $true
        $node = $e.Node
        
        # Sincroniza Filhos (Baixo)
        $node.Nodes | ForEach-Object { $_.Checked = $node.Checked }

        # Sincroniza Pai (Cima)
        $p = $node.Parent
        while ($p -ne $null) {
            $allChecked = $true
            foreach($child in $p.Nodes) { if (-not $child.Checked) { $allChecked = $false; break } }
            $p.Checked = $allChecked
            # Dica visual: Se nao estiver tudo marcado, muda a cor do texto do Pai para Salmon
            if (-not $allChecked -and ($p.Nodes | Where-Object { $_.Checked })) { $p.ForeColor = (Get-AZSemanticColor 'Bad') }
            else { $p.ForeColor = $script:themeColors.Foreground }
            $p = $p.Parent
        }
    }
    finally { $script:isUpdatingChecks = $false }
})

# Eventos dos Botoes Principais
$closeButtonMain.Add_Click({ $form.Close() })
$clearLogButton.Add_Click({ $statusBox.Clear() })
$runAllButton.Add_Click({ Start-Execution -AllTabs })
$runCurrentTabButton.Add_Click({ Start-Execution })

# --- EVENTOS DA ABA DE LIMPEZA ---

# 1. Definicao da acao de calcular tamanho (para evitar repetir codigo)
$calculateTotalSizeAction = {
    $totalBytes = 0
    function Get-CheckedSizeRecursive($nodes) {
        $sum = 0
        foreach ($node in $nodes) {
            if ($node.Checked -and ($node.Tag -is [System.Collections.IDictionary])) {
                if ($node.Tag.ContainsKey('Size')) {
                    try { $sum += [long]$node.Tag.Size } catch {}
                }
            }
            if ($node.Nodes.Count -gt 0) {
                $sum += Get-CheckedSizeRecursive -nodes $node.Nodes
            }
        }
        return $sum
    }
    $totalBytes = Get-CheckedSizeRecursive -nodes $filesPanel.Control.Nodes
    
    $formatted = ""
    if ($totalBytes -ge 1GB) { $formatted = "{0:N2} GB" -f ($totalBytes / 1GB) }
    elseif ($totalBytes -ge 1MB) { $formatted = "{0:N2} MB" -f ($totalBytes / 1MB) }
    elseif ($totalBytes -ge 1KB) { $formatted = "{0:N2} KB" -f ($totalBytes / 1KB) }
    else { $formatted = "$totalBytes B" }

    $filesPanel.SummaryLabel.Text = "Total a ser limpo: $formatted"
}

# Associacoes da Aba de Arquivos
$filesPanel.Control.Add_AfterCheck({
    param($sender, $e)
    if ($script:isUpdatingChecks) { return }
    try {
        $script:isUpdatingChecks = $true
        $node = $e.Node
        
        # Baixo
        $node.Nodes | ForEach-Object { $_.Checked = $node.Checked }

        # Cima
        $p = $node.Parent
        while ($p -ne $null) {
            $allChecked = $true
            foreach($child in $p.Nodes) { if (-not $child.Checked) { $allChecked = $false; break } }
            $p.Checked = $allChecked
            # Visual parcial por cor
            if (-not $allChecked -and ($p.Nodes | Where-Object { $_.Checked })) { $p.ForeColor = (Get-AZSemanticColor 'Bad') }
            else { $p.ForeColor = $script:themeColors.Foreground }
            $p = $p.Parent
        }
    }
    finally { 
        $script:isUpdatingChecks = $false 
        & $calculateTotalSizeAction 
    }
})
$filesPanel.AnalyzeButton.Add_Click({ Analyze-CleanableFiles; & $calculateTotalSizeAction })
$filesPanel.SimpleCleanButton.Add_Click({ Select-SafeItemsOnly -TreeView $filesPanel.Control; Update-Status "Filtro: Limpeza Segura."; & $calculateTotalSizeAction })
$filesPanel.DeepCleanButton.Add_Click({ Set-CheckedStateOnControl -Control $filesPanel.Control -State $true; Update-Status "Filtro: Selecionar Tudo."; & $calculateTotalSizeAction })
$filesPanel.CleanNowButton.Add_Click({ Clean-SelectedFiles; & $calculateTotalSizeAction })

$filesPanel.SortBox.Add_SelectedIndexChanged({
    if ($filesPanel.Control.Nodes.Count -gt 0) { Update-Status "Dica: Clique em 'Analisar' para reordenar a lista." }
})

# Associacoes da Aba de Registro
$analyzeRegButton.Add_Click({ Analyze-RegistryIssues })
$backupRegButton.Add_Click({ Backup-SelectedRegistryIssues })
$cleanRegButton.Add_Click({ Clean-SelectedRegistryIssues })
$regCleanerListView.Add_ItemChecked({ $regCleanerSummaryLabel.Text = "Total de itens selecionados: $($this.CheckedItems.Count)" })

# Associacoes da Aba de Softwares
$scanChocoButton.Add_Click({ Scan-OutdatedChocoAppsAsync -OnDone { Populate-AppsTreeView } })
$updateChocoButton.Add_Click({ Update-SelectedChocoApps })
$updateAllChocoButton.Add_Click({
    if (-not (Confirm-Action "Atualizar TODOS os aplicativos gerenciados pelo Chocolatey (choco upgrade all)?")) { return }
    $tasks = [System.Collections.ArrayList]::new()
    $tasks.Add(@{ Name = "Atualizar Todos os Apps (Chocolatey)"; Definition = { Update-AllChocoApps } }) | Out-Null
    Start-Execution -CustomTasks $tasks -Title $Name
})
$chocoUpdatesListView.Add_ItemChecked({ $updateChocoButton.Enabled = ($this.CheckedItems.Count -gt 0) })
$scanRegButton.Add_Click({ Scan-RegistryApps })
$uninstallRegButton.Add_Click({ Uninstall-SelectedApps })
$regUpdatesListView.Add_ItemChecked({ $uninstallRegButton.Enabled = ($this.CheckedItems.Count -gt 0) })
$regUpdatesListView.Add_SelectedIndexChanged({ $searchForUpdateButton.Enabled = ($this.SelectedItems.Count -gt 0) })
$searchForUpdateButton.Add_Click({
    if ($regUpdatesListView.SelectedItems.Count -gt 0) {
        $appName = $regUpdatesListView.SelectedItems[0].SubItems[2].Text
        $encoded = [System.Web.HttpUtility]::UrlEncode("$appName download latest version")
        Start-Process "https://www.google.com/search?q=$encoded"
    }
})
$regSearchBox.Add_TextChanged({
    $txt = $this.Text
    if ($script:cachedInstalledApps) {
        $regUpdatesListView.BeginUpdate(); $regUpdatesListView.Items.Clear()
        $script:cachedInstalledApps.Values | Where-Object { $_.Name -like "*$txt*" } | Sort-Object Name | ForEach-Object {
            $itm = New-Object System.Windows.Forms.ListViewItem($_.Origin)
            $itm.SubItems.AddRange(@("0", $_.Name, "$($_.Version)", "$($_.Publisher)")); $itm.Tag = $_.UninstallString
            $regUpdatesListView.Items.Add($itm) | Out-Null
        }
        $regUpdatesListView.EndUpdate()
    }
})

# Associacoes Bloatware e Features
$bloatwarePanel.AnalyzeButton.Add_Click({ Analyze-Bloatware })
$bloatwarePanel.CleanButton.Add_Click({ Apply-BloatwareActions })
$featuresSearchBox.Add_TextChanged({
    $txt = $this.Text
    if ($script:cachedWindowsFeatures) {
        $windowsFeaturesListView.BeginUpdate(); $windowsFeaturesListView.Items.Clear()
        $script:cachedWindowsFeatures | Where-Object { $_.FeatureName -like "*$txt*" } | ForEach-Object {
            $itm = New-Object System.Windows.Forms.ListViewItem($_.FeatureName); $itm.SubItems.Add($_.State); $itm.Tag = $_.FeatureName
            if ($_.State -eq 'Enabled') { $itm.ForeColor = (Get-AZSemanticColor 'Ok'); $itm.Checked = $false } else { $itm.ForeColor = (Get-AZSemanticColor 'Bad') }
            $windowsFeaturesListView.Items.Add($itm) | Out-Null
        }
        $windowsFeaturesListView.EndUpdate()
    }
})

# Troca de Abas (Auto-analise)
# Troca de Abas (Carregamento sob Demanda / Lazy Loading)
$script:manualHintShown = @{}
$tabControl.Add_SelectedIndexChanged({
    $currentTabName = $tabControl.SelectedTab.Text
    $script:uiBeat.Activity = "aba: $currentTabName"
    
    # Controle dos botoes de execucao (Run Current)
    $runnableTabs = @("Sistema e Manutenção", "Recursos do Windows (Beta)", "Personalização (Beta)", "Softwares", "Otimização e Bloatware", "Endpoint Security")
    $runCurrentTabButton.Enabled = $currentTabName -in $runnableTabs

    # --- LÓGICA 1: Aba de Limpeza (Arquivos e Registro) ---
    # Os carregamentos abaixo usam try/finally: uma falha nao deixa mais o cursor preso em "aguarde"
    # e a aba pode ser analisada novamente (a flag so e marcada quando termina sem erro).
    if ($currentTabName -in @("Limpeza de Arquivos e Registros","Otimização e Bloatware") -and -not $script:settings.AutoAnalyze -and -not $script:manualHintShown[$currentTabName]) {
        # Analises pesadas so rodam quando o usuario pede (botao Analisar) ou com "Analisar abas automaticamente" ligado no Configurador
        $script:manualHintShown[$currentTabName] = $true
        Update-Status "Aba pronta. Clique em 'Analisar' para escanear (a análise automática pode ser ligada em Configurações)."
    }
    if ($currentTabName -eq "Limpeza de Arquivos e Registros" -and $script:settings.AutoAnalyze -and (-not $script:cleanupTabHasBeenAnalyzed)) {
        $form.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
        try {
            Update-Status "Carregando análise de limpeza (Arquivos e Registro)..."
            [System.Windows.Forms.Application]::DoEvents()
            Analyze-CleanableFiles   # Item 3 (Analise de Arquivos)
            Analyze-RegistryIssues   # Item 4 (Analise de Registro)
            $script:cleanupTabHasBeenAnalyzed = $true
        } catch { Update-Status "ERRO ao carregar a aba de limpeza: $($_.Exception.Message)" }
        finally { $form.Cursor = [System.Windows.Forms.Cursors]::Default }
    }

    # --- LÓGICA 2: Aba de Softwares (Lista de Apps Instalados) ---
    elseif ($currentTabName -eq "Softwares" -and (-not $script:softwaresTabHasBeenAnalyzed)) {
        $form.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
        try {
            # Tudo em segundo plano: a aba abre na hora e as listas vao aparecendo (antes: janela travada)
            $script:softwaresTabHasBeenAnalyzed = $true
            Update-Status "Carregando softwares e atualizações em segundo plano..."
            Initialize-AZSoftwareData
        } catch { Update-Status "ERRO ao carregar a aba de softwares: $($_.Exception.Message)" }
        finally { $form.Cursor = [System.Windows.Forms.Cursors]::Default }
    }
	
    # --- LÓGICA 3: Aba de Otimizacao (Bloatware) ---
    elseif ($currentTabName -eq "Otimização e Bloatware" -and $script:settings.AutoAnalyze -and (-not $script:debloatTabHasBeenAnalyzed)) {
        $form.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
        try {
            Update-Status "Verificando aplicativos nativos (Bloatware)..."
            [System.Windows.Forms.Application]::DoEvents()
            Analyze-Bloatware         # Item 2 (Bloatware)
            $script:debloatTabHasBeenAnalyzed = $true
        } catch { Update-Status "ERRO ao carregar a aba de bloatware: $($_.Exception.Message)" }
        finally { $form.Cursor = [System.Windows.Forms.Cursors]::Default }
    }
})

# =============================================================================
# LOGICA DO TIMER DE INATIVIDADE
# =============================================================================

# 1. CRIA O OBJETO TIMER (Crucial: Deve acontecer antes de definir propriedades)
$script:shutdownTimer = New-Object System.Windows.Forms.Timer
$script:shutdownTimer.Interval = 1000 

# 2. Define o alvo inicial
$script:shutdownTargetTime = (Get-Date).AddMinutes(15)

# 3. Define a acao do Timer (BLOCO CORRIGIDO)
$script:shutdownTimer.Add_Tick({
    # 1. SEGURANcA TOTAL: Se o tempo alvo for nulo, recomeca a contagem e nao faz nada.
    if (-not $script:shutdownTargetTime) { 
        $script:shutdownTargetTime = (Get-Date).AddMinutes(15)
        return 
    }
    
    # 2. Se o Form nao estiver visivel (ainda carregando), nao faz nada.
    if (-not $form.Visible) { return }
	
    # Se estiver rodando tarefa (Job), reseta o relógio
    if (Test-AZRunsActive) {
        $script:shutdownTargetTime = (Get-Date).AddMinutes(15)
        return
    }

    $timeDifference = $script:shutdownTargetTime - (Get-Date)
    
    if ($timeDifference.TotalSeconds -le 0) {
        $script:shutdownTimer.Stop()
        Update-Status "Temporizador de inatividade atingido. Fechando..."
        $form.Close()
    } else {
        # Atualiza Label (Lógica existente mantida)
        try {
            $lblArr = $form.Controls.Find('shutdownLabel', $true)
            if ($lblArr -and $lblArr.Count -gt 0) {
                $lbl = $lblArr[0]
                $lbl.Text = "{0:mm\:ss}" -f $timeDifference
                if ($timeDifference.TotalSeconds -le 60) { $lbl.ForeColor = (Get-AZSemanticColor 'Bad') } 
                else { $lbl.ForeColor = $script:themeColors.Foreground }
            }
        } catch {}
    }
})
# 4. Funcao de Reset
$resetShutdownTimer = {
    $script:shutdownTargetTime = (Get-Date).AddMinutes(15)
    try {
        $lblArr = $form.Controls.Find('shutdownLabel', $true)
        if ($lblArr -and $lblArr.Count -gt 0) { $lblArr[0].ForeColor = $script:themeColors.Foreground }
    } catch {}
}

# 5. Associa eventos de movimento para resetar o timer
$form.Add_MouseMove($resetShutdownTimer)
$form.Add_KeyDown($resetShutdownTimer)
$mainAreaPanel.Add_MouseMove($resetShutdownTimer)
$tabControl.Add_MouseMove($resetShutdownTimer)

# ===================================================================================
# JANELA DO CONFIGURADOR
# ===================================================================================
function Test-AZImageFile([string]$Path) {
    $ext = [System.IO.Path]::GetExtension($Path).ToLower()
    if ($ext -notin @('.png', '.jpg', '.jpeg', '.bmp', '.gif', '.ico')) { throw "Formato não suportado ($ext). Use PNG, JPG, BMP, GIF ou ICO." }
    if ((Get-Item -LiteralPath $Path).Length -gt 5MB) { throw "Arquivo muito grande (máximo 5 MB)." }
    if ($ext -eq '.ico') { $t = New-Object System.Drawing.Icon($Path); $t.Dispose() }
    else { $img = [System.Drawing.Image]::FromFile($Path); $img.Dispose() }
}

function Update-AZCfgSwatches {
    foreach ($key in @($script:cfgUi.Swatches.Keys)) {
        $btn = $script:cfgUi.Swatches[$key]
        $c = [System.Drawing.ColorTranslator]::FromHtml($script:cfgWork[$key])
        $btn.BackColor = $c
        $btn.ForeColor = Get-ContrastTextColor $c
        $btn.Text = $script:cfgWork[$key].ToUpper()
    }
}

function Get-AZCfgSoundSpec([string]$Evt) {
    $row = $script:cfgUi.Sounds[$Evt]
    $sel = "$($row.Combo.SelectedItem)"
    if ($sel -eq "Nenhum" -or -not $sel) { return "None" }
    if ($sel -eq "Arquivo .wav") { if ($row.Path.Text) { return "File:$($row.Path.Text)" } else { return "None" } }
    return "System:$sel"
}

function Load-AZCfgUi {
    # Preenche os controles do configurador a partir do conjunto de trabalho
    $w = $script:cfgWork; $ui = $script:cfgUi
    $ui.Loading = $true
    $ui.ThemeCombo.SelectedItem = $(if ($script:themePresets.Contains($w.Theme)) { $w.Theme } else { "Personalizado" })
    Update-AZCfgSwatches
    $ui.LogoText.Text = "$($w.LogoPath)"
    $ui.FaviconText.Text = "$($w.FaviconPath)"
    $ui.StartupCheck.Checked = [bool]$w.StartWithWindows
    $ui.SoundsCheck.Checked = [bool]$w.SoundsEnabled
    $ui.AutoCheck.Checked = [bool]$w.AutoAnalyze
    $ui.TopCheck.Checked = [bool]$w.AlwaysOnTop
    $ui.GitRead.Text = "$($w.SharedBaseUrl)"; $ui.GitRemote.Text = "$($w.GitRemoteUrl)"; $ui.GitBranch.Text = "$($w.GitBranch)"
    $ui.RepoPath.Text = "$($w.RepoPath)"; $ui.GitKey.Text = "$($w.GitSshKeyPath)"; $ui.GitName.Text = "$($w.GitAuthorName)"; $ui.GitMail.Text = "$($w.GitAuthorEmail)"
    $ui.GitResult.Text = ""
    $ui.LayoutCombo.SelectedItem = $(if ($script:layoutModels.Contains("$($w.Layout)")) { "$($w.Layout)" } else { "Clássico" })
    foreach ($evt in @('Open', 'Start', 'Success', 'Error')) {
        $row = $ui.Sounds[$evt]; $spec = "$($w["Sound$evt"])"
        if ($spec.StartsWith("System:")) { $row.Combo.SelectedItem = $spec.Substring(7); $row.Path.Text = "" }
        elseif ($spec.StartsWith("File:")) { $row.Combo.SelectedItem = "Arquivo .wav"; $row.Path.Text = $spec.Substring(5) }
        else { $row.Combo.SelectedItem = "Nenhum"; $row.Path.Text = "" }
    }
    $ui.Loading = $false
}

function Save-AZCfgUi {
    $w = $script:cfgWork; $ui = $script:cfgUi
    try {
        # Imagens: copia para a pasta de configuracoes (somente ao salvar)
        foreach ($pair in @(@('LogoPath', 'logo'), @('FaviconPath', 'favicon'))) {
            $key = $pair[0]; $kind = $pair[1]; $p = "$($w[$key])"
            if ($p) {
                if (-not $p.StartsWith($script:settingsDir, [System.StringComparison]::OrdinalIgnoreCase)) { $w[$key] = Import-AZImage $p $kind }
            } else {
                Get-ChildItem -LiteralPath $script:settingsDir -Filter "$kind.*" -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
            }
        }
        # Sons
        $w.SoundsEnabled = $ui.SoundsCheck.Checked
        $w.AutoAnalyze = $ui.AutoCheck.Checked
        $w.AlwaysOnTop = $ui.TopCheck.Checked
        # Repositorio Git / compartilhamento (valida antes de salvar)
        $gRead = $ui.GitRead.Text.Trim(); if ($gRead -and $gRead -notmatch '^https://\S+$') { throw "O endereco de leitura deve comecar com https:// (ou ficar vazio para usar o padrao)." }
        $gRemote = $ui.GitRemote.Text.Trim(); if ($gRemote -and $gRemote -notmatch '^(git@[\w.\-]+:[\w.\-/]+|ssh://git@[\w.\-]+(:\d+)?/[\w.\-/]+|https://[\w.\-]+/[\w.\-/]+)$') { throw "Endereço do repositório remoto inválido. Exemplo: git@github.com:usuário/repo.git" }
        $gBranch = $ui.GitBranch.Text.Trim(); if (-not $gBranch) { $gBranch = 'main' }; if ($gBranch -notmatch '^[\w./\-]{1,60}$') { throw "Nome de branch inválido." }
        $gRepo = $ui.RepoPath.Text.Trim(); if ($gRepo -and -not (Test-Path -LiteralPath $gRepo -PathType Container)) { throw "A pasta local do repositório não existe: $gRepo" }
        $gKey = $ui.GitKey.Text.Trim(); if ($gKey -and -not (Test-Path -LiteralPath $gKey -PathType Leaf)) { throw "O arquivo da chave SSH não existe: $gKey" }
        $gMail = $ui.GitMail.Text.Trim(); if ($gMail -and $gMail -notmatch '^[^@\s]+@[^@\s]+\.[^@\s]+$') { throw "E-mail do autor inválido." }
        $w.SharedBaseUrl = $gRead.TrimEnd('/'); $w.GitRemoteUrl = $gRemote; $w.GitBranch = $gBranch; $w.RepoPath = $gRepo
        $w.GitSshKeyPath = $gKey; $w.GitAuthorName = (($ui.GitName.Text -replace '[\x00-\x1F]', '').Trim()); $w.GitAuthorEmail = $gMail
        foreach ($evt in @('Open', 'Start', 'Success', 'Error')) { $w["Sound$evt"] = Get-AZCfgSoundSpec $evt }
        # Iniciar com o Windows
        $want = $ui.StartupCheck.Checked
        if ($want -ne (Test-AZStartupEnabled)) { Set-AZStartup $want }
        $w.StartWithWindows = $want

        foreach ($k in @($w.Keys)) { $script:settings[$k] = $w[$k] }
        if (-not (Save-AZSettings)) { return }

        Apply-AZTheme
        Apply-AZLayout
        Set-AZTopMost ([bool]$w.AlwaysOnTop) $false
        Set-AZLogo
        Set-AZFavicon
        Apply-DarkTheme -Control $ui.Dialog
        Update-AZCfgSwatches
        Update-Status "Configurações salvas e aplicadas (tema: $($w.Theme); iniciar com o Windows: $(if ($want) { 'sim' } else { 'nao' }); sons: $(if ($w.SoundsEnabled) { 'ativados' } else { 'desativados' }))."
        [System.Windows.Forms.MessageBox]::Show($ui.Dialog, "Configurações salvas e aplicadas.", "Configurações", "OK", "Information") | Out-Null
    } catch {
        [System.Windows.Forms.MessageBox]::Show($ui.Dialog, "Não foi possível salvar: $($_.Exception.Message)", "Erro", "OK", "Error") | Out-Null
    }
}

function Show-AZConfigurator {
    $ui = @{ Swatches = @{}; Sounds = @{}; Loading = $false }
    $script:cfgUi = $ui
    $script:cfgWork = @{}
    foreach ($k in $script:settings.Keys) { $script:cfgWork[$k] = $script:settings[$k] }
    $script:cfgWork.StartWithWindows = Test-AZStartupEnabled

    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = "Configurações do AZTools"
    $dlg.Size = New-Object System.Drawing.Size(640, 720)
    $dlg.StartPosition = "CenterParent"
    $dlg.FormBorderStyle = "FixedDialog"
    $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false
    $dlg.TopMost = $true
    $ui.Dialog = $dlg

    $bottom = New-Object System.Windows.Forms.Panel; $bottom.Height = 46; $bottom.Dock = "Bottom"
    $scroll = New-Object System.Windows.Forms.Panel; $scroll.Dock = "Fill"; $scroll.AutoScroll = $true
    $dlg.Controls.AddRange(@($scroll, $bottom))

    function New-CfgLabel($text, $x, $y, $w = 150) { $l = New-Object System.Windows.Forms.Label; $l.Text = $text; $l.Location = New-Object System.Drawing.Point($x, $y); $l.Size = New-Object System.Drawing.Size($w, 22); $l.TextAlign = "MiddleLeft"; return $l }
    function New-CfgButton($text, $x, $y, $w = 90) { $b = New-Object System.Windows.Forms.Button; $b.Text = $text; $b.Location = New-Object System.Drawing.Point($x, $y); $b.Size = New-Object System.Drawing.Size($w, 26); return $b }

    # ---------------- Grupo: Tema e Cores ----------------
    $gTheme = New-Object System.Windows.Forms.GroupBox; $gTheme.Text = "Tema e Cores"; $gTheme.Location = New-Object System.Drawing.Point(10, 8); $gTheme.Size = New-Object System.Drawing.Size(590, 220)
    $gTheme.Controls.Add((New-CfgLabel "Tema:" 15 25 60))
    $ui.ThemeCombo = New-Object System.Windows.Forms.ComboBox; $ui.ThemeCombo.DropDownStyle = "DropDownList"; $ui.ThemeCombo.Location = New-Object System.Drawing.Point(80, 25); $ui.ThemeCombo.Width = 220
    foreach ($n in $script:themePresets.Keys) { [void]$ui.ThemeCombo.Items.Add($n) }
    [void]$ui.ThemeCombo.Items.Add("Personalizado")
    $ui.ThemeCombo.Add_SelectedIndexChanged({
        if ($script:cfgUi.Loading) { return }
        $name = "$($script:cfgUi.ThemeCombo.SelectedItem)"
        $script:cfgWork.Theme = $name
        if ($script:themePresets.Contains($name)) {
            foreach ($key in $script:themePresets[$name].Keys) { $script:cfgWork[$key] = $script:themePresets[$name][$key] }
            Update-AZCfgSwatches
        }
    })
    $gTheme.Controls.Add($ui.ThemeCombo)

    $colorRows = @(
        @('FormBackground', 'Fundo da janela'), @('ControlBackground', 'Fundo dos controles'),
        @('ControlBorder', 'Borda dos controles'), @('Foreground', 'Cor do texto'), @('Accent', 'Cor de destaque (botões)')
    )
    $y = 60
    foreach ($row in $colorRows) {
        $gTheme.Controls.Add((New-CfgLabel $row[1] 15 $y 180))
        $sw = New-CfgButton "" 200 $y 100; $sw.Tag = $row[0]; $sw.FlatStyle = "Flat"
        $sw.Add_Click({
            $key = $this.Tag
            $cd = New-Object System.Windows.Forms.ColorDialog; $cd.FullOpen = $true
            $cd.Color = [System.Drawing.ColorTranslator]::FromHtml($script:cfgWork[$key])
            if ($cd.ShowDialog($script:cfgUi.Dialog) -eq [System.Windows.Forms.DialogResult]::OK) {
                $script:cfgWork[$key] = ('#{0:X2}{1:X2}{2:X2}' -f $cd.Color.R, $cd.Color.G, $cd.Color.B)
                $script:cfgWork.Theme = "Personalizado"
                $script:cfgUi.Loading = $true; $script:cfgUi.ThemeCombo.SelectedItem = "Personalizado"; $script:cfgUi.Loading = $false
                Update-AZCfgSwatches
            }
        })
        $ui.Swatches[$row[0]] = $sw
        $gTheme.Controls.Add($sw)
        $y += 30
    }
    $scroll.Controls.Add($gTheme)

    # ---------------- Grupo: Identidade Visual ----------------
    $gId = New-Object System.Windows.Forms.GroupBox; $gId.Text = "Identidade Visual (Logo e Favicon)"; $gId.Location = New-Object System.Drawing.Point(10, 236); $gId.Size = New-Object System.Drawing.Size(590, 120)
    $imgFilter = "Imagens|*.png;*.jpg;*.jpeg;*.bmp;*.gif;*.ico"
    $gId.Controls.Add((New-CfgLabel "Logo (barra de título):" 15 28 140))
    $ui.LogoText = New-Object System.Windows.Forms.TextBox; $ui.LogoText.ReadOnly = $true; $ui.LogoText.Location = New-Object System.Drawing.Point(160, 28); $ui.LogoText.Width = 220
    $btnLogo = New-CfgButton "Procurar..." 388 26 90; $btnLogoDef = New-CfgButton "Padrão" 484 26 90
    $gId.Controls.Add((New-CfgLabel "Favicon (ícone da janela):" 15 68 145))
    $ui.FaviconText = New-Object System.Windows.Forms.TextBox; $ui.FaviconText.ReadOnly = $true; $ui.FaviconText.Location = New-Object System.Drawing.Point(160, 68); $ui.FaviconText.Width = 220
    $btnFav = New-CfgButton "Procurar..." 388 66 90; $btnFavDef = New-CfgButton "Padrão" 484 66 90
    $btnLogo.Add_Click({
        $ofd = New-Object System.Windows.Forms.OpenFileDialog; $ofd.Filter = "Imagens|*.png;*.jpg;*.jpeg;*.bmp;*.gif;*.ico"
        if ($ofd.ShowDialog($script:cfgUi.Dialog) -eq [System.Windows.Forms.DialogResult]::OK) {
            try { Test-AZImageFile $ofd.FileName; $script:cfgWork.LogoPath = $ofd.FileName; $script:cfgUi.LogoText.Text = $ofd.FileName }
            catch { [System.Windows.Forms.MessageBox]::Show($script:cfgUi.Dialog, $_.Exception.Message, "Imagem inválida", "OK", "Warning") | Out-Null }
        }
    })
    $btnFav.Add_Click({
        $ofd = New-Object System.Windows.Forms.OpenFileDialog; $ofd.Filter = "Imagens|*.png;*.jpg;*.jpeg;*.bmp;*.gif;*.ico"
        if ($ofd.ShowDialog($script:cfgUi.Dialog) -eq [System.Windows.Forms.DialogResult]::OK) {
            try { Test-AZImageFile $ofd.FileName; $script:cfgWork.FaviconPath = $ofd.FileName; $script:cfgUi.FaviconText.Text = $ofd.FileName }
            catch { [System.Windows.Forms.MessageBox]::Show($script:cfgUi.Dialog, $_.Exception.Message, "Imagem inválida", "OK", "Warning") | Out-Null }
        }
    })
    $btnLogoDef.Add_Click({ $script:cfgWork.LogoPath = ""; $script:cfgUi.LogoText.Text = "" })
    $btnFavDef.Add_Click({ $script:cfgWork.FaviconPath = ""; $script:cfgUi.FaviconText.Text = "" })
    $gId.Controls.AddRange(@($ui.LogoText, $btnLogo, $btnLogoDef, $ui.FaviconText, $btnFav, $btnFavDef))
    $scroll.Controls.Add($gId)

    # ---------------- Grupo: Inicializacao ----------------
    $gStart = New-Object System.Windows.Forms.GroupBox; $gStart.Text = "Inicialização"; $gStart.Location = New-Object System.Drawing.Point(10, 364); $gStart.Size = New-Object System.Drawing.Size(590, 82)
    $ui.StartupCheck = New-Object System.Windows.Forms.CheckBox; $ui.StartupCheck.Text = "Iniciar o AZTools junto com o Windows (como administrador)"; $ui.StartupCheck.Location = New-Object System.Drawing.Point(15, 24); $ui.StartupCheck.Width = 345
    $ui.StartupCheck.Text = "Iniciar com o Windows (administrador)"
    $ui.AutoCheck = New-Object System.Windows.Forms.CheckBox; $ui.AutoCheck.Text = "Analisar abas pesadas automaticamente"; $ui.AutoCheck.Location = New-Object System.Drawing.Point(365, 24); $ui.AutoCheck.Width = 215
    $lblStartInfo = New-CfgLabel "Cria uma tarefa agendada que abre o AZTools 30s após o login, baixando a versão mais recente (com verificação SHA256) ou usando a copia local se estiver offline." 15 46 565
    $lblStartInfo.Height = 30; $lblStartInfo.TextAlign = "TopLeft"
    $gStart.Controls.AddRange(@($ui.StartupCheck, $ui.AutoCheck, $lblStartInfo))
    $scroll.Controls.Add($gStart)

    # ---------------- Grupo: Sons ----------------
    $gSnd = New-Object System.Windows.Forms.GroupBox; $gSnd.Text = "Sons de Execução"; $gSnd.Location = New-Object System.Drawing.Point(10, 454); $gSnd.Size = New-Object System.Drawing.Size(590, 190)
    $ui.SoundsCheck = New-Object System.Windows.Forms.CheckBox; $ui.SoundsCheck.Text = "Ativar sons"; $ui.SoundsCheck.Location = New-Object System.Drawing.Point(15, 22); $ui.SoundsCheck.Width = 200
    $gSnd.Controls.Add($ui.SoundsCheck)
    $sndRows = @(@('Open', 'Ao abrir o AZTools'), @('Start', 'Ao iniciar execução'), @('Success', 'Concluído com sucesso'), @('Error', 'Concluído com falha'))
    $y = 52
    foreach ($sr in $sndRows) {
        $evt = $sr[0]
        $gSnd.Controls.Add((New-CfgLabel $sr[1] 15 $y 150))
        $cb = New-Object System.Windows.Forms.ComboBox; $cb.DropDownStyle = "DropDownList"; $cb.Location = New-Object System.Drawing.Point(170, $y); $cb.Width = 110
        foreach ($i in @("Nenhum", "Asterisk", "Beep", "Exclamation", "Hand", "Question", "Arquivo .wav")) { [void]$cb.Items.Add($i) }
        $tb = New-Object System.Windows.Forms.TextBox; $tb.ReadOnly = $true; $tb.Location = New-Object System.Drawing.Point(288, $y); $tb.Width = 140
        $bb = New-CfgButton "..." 434 ($y - 2) 36; $bb.Tag = $evt
        $bt = New-CfgButton "Testar" 476 ($y - 2) 98; $bt.Tag = $evt
        $bb.Add_Click({
            $e = $this.Tag
            $ofd = New-Object System.Windows.Forms.OpenFileDialog; $ofd.Filter = "Som WAV|*.wav"
            if ($ofd.ShowDialog($script:cfgUi.Dialog) -eq [System.Windows.Forms.DialogResult]::OK) {
                $script:cfgUi.Sounds[$e].Path.Text = $ofd.FileName
                $script:cfgUi.Sounds[$e].Combo.SelectedItem = "Arquivo .wav"
            }
        })
        $bt.Add_Click({ $e = $this.Tag; Play-AZSound -EventName $e -SpecOverride (Get-AZCfgSoundSpec $e) -Force })
        $ui.Sounds[$evt] = @{ Combo = $cb; Path = $tb }
        $gSnd.Controls.AddRange(@($cb, $tb, $bb, $bt))
        $y += 32
    }
    $scroll.Controls.Add($gSnd)

    # ---------------- Grupo: Layout ----------------
    $gLay = New-Object System.Windows.Forms.GroupBox; $gLay.Text = "Layout da Janela"; $gLay.Location = New-Object System.Drawing.Point(10, 652); $gLay.Size = New-Object System.Drawing.Size(590, 100)
    $gLay.Controls.Add((New-CfgLabel "Modelo:" 15 25 60))
    $ui.LayoutCombo = New-Object System.Windows.Forms.ComboBox; $ui.LayoutCombo.DropDownStyle = "DropDownList"; $ui.LayoutCombo.Location = New-Object System.Drawing.Point(80, 25); $ui.LayoutCombo.Width = 220
    foreach ($n in $script:layoutModels.Keys) { [void]$ui.LayoutCombo.Items.Add($n) }
    $ui.LayoutDesc = New-CfgLabel "" 15 55 560
    $ui.LayoutDesc.Height = 36; $ui.LayoutDesc.TextAlign = "TopLeft"
    $ui.LayoutCombo.Add_SelectedIndexChanged({
        $sel = "$($script:cfgUi.LayoutCombo.SelectedItem)"
        if ($sel) { $script:cfgUi.LayoutDesc.Text = $script:layoutModels[$sel]; $script:cfgWork.Layout = $sel }
    })
    $ui.TopCheck = New-Object System.Windows.Forms.CheckBox; $ui.TopCheck.Text = "Manter a janela sempre na frente"; $ui.TopCheck.Location = New-Object System.Drawing.Point(320, 25); $ui.TopCheck.Width = 260
    $gLay.Controls.AddRange(@($ui.LayoutCombo, $ui.LayoutDesc, $ui.TopCheck))
    $scroll.Controls.Add($gLay)

    # ---------------- Grupo: Repositorio Git (configuracao compartilhada) ----------------
    function New-CfgText($x, $y, $w) { $t = New-Object System.Windows.Forms.TextBox; $t.Location = New-Object System.Drawing.Point($x, $y); $t.Width = $w; return $t }
    $gGit = New-Object System.Windows.Forms.GroupBox; $gGit.Text = "Repositório Git (configuração compartilhada)"; $gGit.Location = New-Object System.Drawing.Point(10, 762); $gGit.Size = New-Object System.Drawing.Size(590, 345)
    $gGit.Controls.Add((New-CfgLabel "Leitura (https):" 15 25 130));          $ui.GitRead   = New-CfgText 150 25 420
    $gGit.Controls.Add((New-CfgLabel "Repositório remoto:" 15 55 130));       $ui.GitRemote = New-CfgText 150 55 420
    $gGit.Controls.Add((New-CfgLabel "Branch:" 15 85 130));                   $ui.GitBranch = New-CfgText 150 85 120
    $gGit.Controls.Add((New-CfgLabel "Pasta local do repo:" 15 115 130));     $ui.RepoPath  = New-CfgText 150 115 330
    $gGit.Controls.Add((New-CfgLabel "Chave SSH (arquivo):" 15 145 130));     $ui.GitKey    = New-CfgText 150 145 330
    $gGit.Controls.Add((New-CfgLabel "Autor (nome / e-mail):" 15 175 130));   $ui.GitName   = New-CfgText 150 175 200; $ui.GitMail = New-CfgText 360 175 210
    $btnRepoBrowse = New-CfgButton "Procurar..." 490 113 80; $btnKeyBrowse = New-CfgButton "Procurar..." 490 143 80
    $btnKeyImport = New-CfgButton "Importar chave..." 15 205 160; $btnKeyGen = New-CfgButton "Gerar nova chave" 183 205 160; $btnKeyPub = New-CfgButton "Copiar chave pública" 351 205 160
    $btnGitTest = New-CfgButton "Testar conexão com o git" 15 245 190
    $ui.GitResult = New-CfgLabel "" 215 245 360
    $ui.GitInfo = New-CfgLabel "Leitura: de onde todos baixam a configuração (vazio = padrão). Remoto/chave/branch/autor: usados ao PUBLICAR (admin). 'Importar' copia a sua chave privada para uma pasta protegida do AZTools (só o seu usuário lê); 'Gerar' cria uma chave nova (sem senha) e 'Copiar chave pública' leva a parte pública para você cadastrar no GitHub (Deploy keys, com permissão de escrita). A chave fica fora do código e nunca é enviada ao repositório." 15 280 560
    $ui.GitInfo.Height = 60; $ui.GitInfo.TextAlign = "TopLeft"
    $btnRepoBrowse.Add_Click({
        $fb = New-Object System.Windows.Forms.FolderBrowserDialog; $fb.Description = "Pasta local do repositório (a que contem .git)"
        if ($fb.ShowDialog($script:cfgUi.Dialog) -eq [System.Windows.Forms.DialogResult]::OK) { $script:cfgUi.RepoPath.Text = $fb.SelectedPath }
    })
    $btnKeyBrowse.Add_Click({
        $ofd = New-Object System.Windows.Forms.OpenFileDialog; $ofd.Title = "Arquivo da chave SSH privada"; $ofd.InitialDirectory = Join-Path $env:USERPROFILE ".ssh"; $ofd.Filter = "Todos os arquivos (*.*)|*.*"
        if ($ofd.ShowDialog($script:cfgUi.Dialog) -eq [System.Windows.Forms.DialogResult]::OK) { $script:cfgUi.GitKey.Text = $ofd.FileName }
    })
    $btnKeyImport.Add_Click({
        $u = $script:cfgUi
        $ofd = New-Object System.Windows.Forms.OpenFileDialog; $ofd.Title = "Escolha a chave SSH PRIVADA para importar (não o .pub)"; $ofd.InitialDirectory = Join-Path $env:USERPROFILE ".ssh"; $ofd.Filter = "Todos os arquivos (*.*)|*.*"
        if ($ofd.ShowDialog($u.Dialog) -ne [System.Windows.Forms.DialogResult]::OK) { return }
        try {
            $dest = Import-AZSshKey $ofd.FileName
            $u.GitKey.Text = $dest
            $u.GitResult.ForeColor = Get-AZSemanticColor 'Ok'; $u.GitResult.Text = "Chave importada para a pasta protegida do AZTools. Clique em 'Salvar e Aplicar' e depois em 'Testar conexão'."
            Update-Status "Chave SSH importada para $dest."
        } catch { $u.GitResult.ForeColor = Get-AZSemanticColor 'Bad'; $u.GitResult.Text = "$($_.Exception.Message)" }
    })
    $btnKeyGen.Add_Click({
        $u = $script:cfgUi
        if (-not (Confirm-Action "Gerar uma NOVA chave SSH (ed25519, sem senha) para o AZTools?`n`nIsso substitui a chave anterior guardada pelo AZTools. Depois cadastre a chave pública no GitHub (botão 'Copiar chave pública')." "Gerar chave")) { return }
        try {
            $dest = New-AZSshKey
            $u.GitKey.Text = $dest
            $pub = Get-AZSshPublicKey $dest
            try { [System.Windows.Forms.Clipboard]::SetText($pub) } catch { }
            $u.GitResult.ForeColor = Get-AZSemanticColor 'Ok'; $u.GitResult.Text = "Chave gerada e a chave pública foi copiada. Cadastre-a no GitHub e clique em 'Salvar e Aplicar'."
            [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Chave gerada.`n`nA chave PÚBLICA foi copiada para a área de transferência. No GitHub:`n  Repositório > Settings > Deploy keys > Add deploy key`n  Cole a chave e marque 'Allow write access'.`n`nDepois clique em 'Salvar e Aplicar' e em 'Testar conexão com o git'.`n`n$pub", "Chave SSH", "OK", "Information") | Out-Null
        } catch { $u.GitResult.ForeColor = Get-AZSemanticColor 'Bad'; $u.GitResult.Text = "$($_.Exception.Message)" }
    })
    $btnKeyPub.Add_Click({
        $u = $script:cfgUi
        try {
            $pub = Get-AZSshPublicKey $u.GitKey.Text.Trim()
            [System.Windows.Forms.Clipboard]::SetText($pub)
            $u.GitResult.ForeColor = Get-AZSemanticColor 'Ok'; $u.GitResult.Text = "Chave pública copiada. Cole em GitHub > Settings > Deploy keys (com escrita)."
        } catch { $u.GitResult.ForeColor = Get-AZSemanticColor 'Bad'; $u.GitResult.Text = "$($_.Exception.Message)" }
    })
    $btnGitTest.Add_Click({
        $u = $script:cfgUi
        $u.GitResult.ForeColor = $script:themeColors.Foreground; $u.GitResult.Text = "Testando (até 30 s)..."
        $u.Dialog.Cursor = [System.Windows.Forms.Cursors]::WaitCursor; [System.Windows.Forms.Application]::DoEvents()
        try { $r = Test-AZGitConnection -Url $u.GitRemote.Text.Trim() -Branch $u.GitBranch.Text.Trim() -KeyPath $u.GitKey.Text.Trim() }
        finally { $u.Dialog.Cursor = [System.Windows.Forms.Cursors]::Default }
        $u.GitResult.Text = $r.Message
        $u.GitResult.ForeColor = if ($r.Ok) { Get-AZSemanticColor 'Ok' } else { Get-AZSemanticColor 'Bad' }
    })
    $gGit.Controls.AddRange(@($ui.GitRead, $ui.GitRemote, $ui.GitBranch, $ui.RepoPath, $ui.GitKey, $ui.GitName, $ui.GitMail, $btnRepoBrowse, $btnKeyBrowse, $btnKeyImport, $btnKeyGen, $btnKeyPub, $btnGitTest, $ui.GitResult, $ui.GitInfo))
    $scroll.Controls.Add($gGit)
    # ---------------- Botoes inferiores ----------------
    $btnSave = New-CfgButton "Salvar e Aplicar" 10 8 150
    $btnReset = New-CfgButton "Restaurar Padrão" 168 8 150
    $btnClose = New-CfgButton "Fechar" 508 8 100
    $btnSave.Add_Click({ Save-AZCfgUi })
    $btnReset.Add_Click({
        $d = Get-AZDefaultSettings
        foreach ($k in $d.Keys) { $script:cfgWork[$k] = $d[$k] }
        $script:cfgWork.CustomApps = $script:settings.CustomApps   # "Restaurar Padrao" nao apaga os softwares personalizados
        $script:cfgWork.RepoPath = $script:settings.RepoPath
        $script:cfgWork.ActionTemplates = $script:settings.ActionTemplates   # "Restaurar Padrao" nao apaga seus templates
        $script:cfgWork.HomeHidden = $script:settings.HomeHidden
        $script:cfgWork.HomeIcons = $script:settings.HomeIcons
        Load-AZCfgUi
    })
    $btnClose.Add_Click({ $script:cfgUi.Dialog.Close() })
    $bottom.Controls.AddRange(@($btnSave, $btnReset, $btnClose))

    Load-AZCfgUi
    Apply-DarkTheme -Control $dlg
    Update-AZCfgSwatches   # reaplica as cores das amostras (o tema do dialogo as sobrescreve)
    [void]$dlg.ShowDialog($form)
    $dlg.Dispose()
}

