# ===================================================================================
# HOME: botoes de acao rapida e TEMPLATES DE ACAO
#   - Template = lista nomeada de tarefas (as mesmas das outras abas), executada com um clique.
#   - Padroes (somente leitura) + templates do usuario (salvos em settings.json > ActionTemplates).
#   - Cada tarefa e identificada por "grupo|nome" (ex.: "system|Instalar DirectX").
# ===================================================================================
$script:azBuiltinTemplates = @(
    @{ Name = 'Limpeza rápida'; Description = 'Prefetch, lixeira, cache de DNS e cache da Microsoft Store.'
       Tasks = @('debloat|Limpar Prefetch do Windows', 'debloat|Esvaziar Lixeira', 'maintenance|Limpar Cache de DNS', 'maintenance|Limpar Cache da Microsoft Store (wsreset)') }
    @{ Name = 'Limpeza completa'; Description = 'Rápida + Limpeza de Disco e temporários (demorado).'
       Tasks = @('debloat|Limpar Prefetch do Windows', 'debloat|Esvaziar Lixeira', 'maintenance|Limpar Cache de DNS', 'maintenance|Limpar Cache da Microsoft Store (wsreset)', 'debloat|Executar Limpeza de Disco Avançada (Demorado)', 'debloat|Limpar Arquivos Temporários de Instalação (Demorado)') }
    @{ Name = 'Instalação básica'; Description = 'Chocolatey, Visual C++ Runtimes, .NET Framework e DirectX.'
       Tasks = @('system|Instalar Gerenciador de Pacotes Chocolatey', 'system|Instalar Microsoft Visual C++ Runtimes', 'system|Instalar .NET Framework (Mais Recente)', 'system|Instalar DirectX') }
    @{ Name = 'Windows em dia'; Description = 'Atualizações do Windows + SFC + DISM.'
       Tasks = @('system|Forçar Todas as Atualizações do Windows (Vai pedir para reiniciar)', 'maintenance|Verificar Integridade do Sistema (SFC)', 'maintenance|Reparar Imagem do Windows (DISM)') }
    @{ Name = 'Diagnóstico'; Description = 'Resumo, AD/Entra ID, versão do Windows e apps.'
       Tasks = @('system|Resumo do Sistema (Modelo, Serial, Windows, RAM, Disco, Uptime)', 'system|Validar integração com Active Directory / Entra ID (resultado no log)', 'system|Diagnosticar versão do Windows e travas de atualização (resultado no log)', 'maintenance|Verificar Novas Versões de Apps (Chocolatey)') }
    @{ Name = 'Rede e Windows lento'; Description = 'DNS, Winsock e pesquisa do Windows (Iniciar lento).'
       Tasks = @('maintenance|Limpar Cache de DNS', 'maintenance|Redefinir Catálogo Winsock (requer reinicialização)', 'maintenance|Redefinir Pesquisa do Windows (WebExperience) - Quando menu iniciar estiver lento') }
)

# Botoes de um clique (uma tarefa so)
$script:azQuickButtons = @(
    @{ Title = 'Chocolatey';             Desc = 'Gerenciador de pacotes';  Key = 'system|Instalar Gerenciador de Pacotes Chocolatey' }
    @{ Title = 'DirectX';                Desc = 'Instala/atualiza o DirectX';        Key = 'system|Instalar DirectX' }
    @{ Title = 'Visual C++ Runtimes';    Desc = 'Todos os runtimes';   Key = 'system|Instalar Microsoft Visual C++ Runtimes' }
    @{ Title = '.NET Framework';         Desc = 'Versão mais recente';               Key = 'system|Instalar .NET Framework (Mais Recente)' }
    @{ Title = 'Atualizar apps';         Desc = 'choco upgrade all';                 Key = 'maintenance|Atualizar Todos os Apps (Chocolatey - choco upgrade all)' }
    @{ Title = 'Resumo do sistema';      Desc = 'Modelo, serial, RAM, disco'; Key = 'system|Resumo do Sistema (Modelo, Serial, Windows, RAM, Disco, Uptime)' }
    @{ Title = 'Integração AD / Entra';  Desc = 'Máquina e usuário: AD ou Entra?'; Key = 'system|Validar integração com Active Directory / Entra ID (resultado no log)' }
    @{ Title = 'Atualizar o Windows';    Desc = 'Todas as atualizações'; Key = 'system|Forçar Todas as Atualizações do Windows (Vai pedir para reiniciar)' }
)

# --- Icones (emoji) dos itens da Home ---
# Padroes por item (codepoints, para manter o fonte em ASCII). O usuario pode trocar o icone de qualquer item.
$script:azDefaultIcons = @{
    'tpl|Limpeza rápida' = 0x1F9F9; 'tpl|Limpeza completa' = 0x1F9FC; 'tpl|Instalação básica' = 0x1F4E6; 'tpl|Windows em dia' = 0x1FA9F
    'tpl|Diagnóstico' = 0x1FA7A; 'tpl|Rede e Windows lento' = 0x1F310
    'quick|Chocolatey' = 0x1F36B; 'quick|DirectX' = 0x1F3AE; 'quick|Visual C++ Runtimes' = 0x1F527; 'quick|.NET Framework' = 0x1F9E9
    'quick|Atualizar apps' = 0x1F504; 'quick|Resumo do sistema' = 0x1F4BB; 'quick|Integração AD / Entra' = 0x1F510; 'quick|Atualizar o Windows' = 0x1F680
}
$script:azEmojiPalette = @(0x1F9F9, 0x1F9FC, 0x1F4E6, 0x1FA9F, 0x1FA7A, 0x1F310, 0x1F36B, 0x1F3AE, 0x1F527, 0x1F9E9, 0x1F504, 0x1F4BB, 0x1F510, 0x1F680, 0x2699, 0x1F6E0,
                          0x1F9F0, 0x1F6E1, 0x1F4E5, 0x1F9EA, 0x1F5A8, 0x1F4F6, 0x2601, 0x1F3E2, 0x1F50D, 0x1F4CB, 0x2B50, 0x26A1, 0x1F5D1, 0x1F4BE, 0x1F50C, 0x1F4CA,
                          0x1F4C1, 0x1F4F7, 0x1F4DE, 0x1F4E7, 0x1F512, 0x1F511, 0x1F527, 0x2705)

function ConvertFrom-AZCodePoint([int]$cp) { return [char]::ConvertFromUtf32($cp) }

function Get-AZHomeIcon([string]$Id, [string]$TemplateIcon = "") {
    # Ordem: icone escolhido pelo usuario para o item > icone do template > padrao do item > generico
    $ov = $null
    if ($script:settings.HomeIcons -is [System.Collections.IDictionary]) {
        $plainId = ConvertTo-AZPlain $Id   # ($pid e variavel automatica do PowerShell: nao usar)
        foreach ($k in $script:settings.HomeIcons.Keys) { if ((ConvertTo-AZPlain "$k") -eq $plainId) { $ov = $script:settings.HomeIcons[$k]; break } }
    }
    if ($ov) { return "$ov" }
    if ($TemplateIcon) { return $TemplateIcon }
    if ($script:azDefaultIcons.ContainsKey($Id)) { return (ConvertFrom-AZCodePoint $script:azDefaultIcons[$Id]) }
    return (ConvertFrom-AZCodePoint 0x25B6)
}

function New-AZEmojiBitmap([string]$Emoji, [int]$Size = 30) {
    # Desenha o emoji (glifo da fonte Segoe UI Emoji) em um bitmap transparente, na cor do texto dos botoes
    $bmp = New-Object System.Drawing.Bitmap($Size, $Size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    try {
        $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
        $font = New-Object System.Drawing.Font("Segoe UI Emoji", [single]($Size * 0.62), [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
        $brush = New-Object System.Drawing.SolidBrush($script:themeColors.ForegroundButton)
        $sf = New-Object System.Drawing.StringFormat; $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
        $g.DrawString($Emoji, $font, $brush, (New-Object System.Drawing.RectangleF(0, 0, $Size, $Size)), $sf)
        $font.Dispose(); $brush.Dispose(); $sf.Dispose()
    } finally { $g.Dispose() }
    return $bmp
}

function Show-AZIconPicker {
    # Escolha de emoji: grade de sugestoes + campo livre (Win + . abre o seletor de emojis do Windows).
    # Retorna o emoji escolhido, '' para "usar o padrao", ou $null se cancelado.
    param([string]$Current = "", [string]$Title = "Escolher ícone")
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = $Title; $dlg.Size = New-Object System.Drawing.Size(420, 400)
    $dlg.StartPosition = "CenterParent"; $dlg.FormBorderStyle = "FixedDialog"; $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false; $dlg.TopMost = $true
    $ui = @{ Dialog = $dlg; Result = $null }; $script:iconUi = $ui
    $dlg.Controls.Add((New-AZUiLabel "Ícone (emoji):" 15 15 100))
    $ui.Text = New-Object System.Windows.Forms.TextBox
    $ui.Text.Location = New-Object System.Drawing.Point(120, 14); $ui.Text.Width = 70; $ui.Text.MaxLength = 8
    $ui.Text.Font = New-Object System.Drawing.Font("Segoe UI Emoji", 14); $ui.Text.Text = $Current
    $dlg.Controls.Add($ui.Text)
    $dlg.Controls.Add((New-AZUiLabel "Digite/cole um emoji (Win + . abre o seletor do Windows) ou clique em uma sugestão:" 15 52 380))
    $dlg.Controls[$dlg.Controls.Count - 1].Height = 38; $dlg.Controls[$dlg.Controls.Count - 1].TextAlign = "TopLeft"
    $x0 = 15; $y0 = 95; $i = 0
    foreach ($cp in $script:azEmojiPalette) {
        $b = New-Object System.Windows.Forms.Button
        $b.Size = New-Object System.Drawing.Size(42, 38); $b.Location = New-Object System.Drawing.Point(($x0 + ($i % 8) * 47), ($y0 + [math]::Floor($i / 8) * 43))
        $b.Font = New-Object System.Drawing.Font("Segoe UI Emoji", 14); $b.Text = (ConvertFrom-AZCodePoint $cp); $b.Padding = New-Object System.Windows.Forms.Padding(0)
        $b.Add_Click({ $script:iconUi.Text.Text = $this.Text })
        $dlg.Controls.Add($b); $i++
    }
    $bOk = New-AZUiButton "OK" 100 320 90; $bDef = New-AZUiButton "Usar padrão" 200 320 110; $bCancel = New-AZUiButton "Cancelar" 320 320 80
    $bOk.Add_Click({
        $u = $script:iconUi; $t = ($u.Text.Text -replace '[\x00-\x1F]', '').Trim()
        if ($t.Length -eq 0) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Escolha ou digite um emoji (ou use 'Usar padrão').", "Ícone", "OK", "Information") | Out-Null; return }
        $u.Result = $t; $u.Dialog.Close()
    })
    $bDef.Add_Click({ $script:iconUi.Result = ""; $script:iconUi.Dialog.Close() })
    $bCancel.Add_Click({ $script:iconUi.Dialog.Close() })
    $dlg.Controls.AddRange(@($bOk, $bDef, $bCancel))
    Apply-DarkTheme -Control $dlg
    [void]$dlg.ShowDialog($form)
    $r = $ui.Result
    $dlg.Dispose()
    return $r
}

function Get-AZTaskCatalog {
    # Todas as tarefas disponiveis nas abas, em ordem: [{Key; Group; GroupLabel; Name; Definition}]
    $list = New-Object System.Collections.Generic.List[object]
    $sources = @(
        @{ Id = 'system';          Label = 'Sistema';       Table = $script:systemTasks }
        @{ Id = 'maintenance';     Label = 'Manutenção';    Table = $script:maintenanceTasks }
        @{ Id = 'personalization'; Label = 'Personalização'; Table = $script:personalizationTasks }
        @{ Id = 'debloat';         Label = 'Otimização';    Table = $script:debloatTasks }
        @{ Id = 'endpoint';        Label = 'Segurança';     Table = $script:endpointSecurityTasks }
        @{ Id = 'apps';            Label = 'Software';      Table = $script:appTasks }
        @{ Id = 'shortcuts';       Label = 'Atalho';        Table = $script:shortcutTasks }
    )
    foreach ($s in $sources) {
        if (-not $s.Table) { continue }
        foreach ($name in @($s.Table.Keys)) {
            $list.Add(@{ Key = "$($s.Id)|$name"; Group = $s.Id; GroupLabel = $s.Label; Name = "$name"; Definition = $s.Table[$name] })
        }
    }
    return $list.ToArray()
}

function Get-AZAllTemplates {
    $all = New-Object System.Collections.Generic.List[object]
    foreach ($b in $script:azBuiltinTemplates) { $all.Add(@{ Name = $b.Name; Description = $b.Description; Tasks = @($b.Tasks); Builtin = $true }) }
    foreach ($t in @($script:settings.ActionTemplates)) {
        if ($t -and $t.Name) { $all.Add(@{ Name = "$($t.Name)"; Description = "$($t.Description)"; Icon = "$($t.Icon)"; Tasks = @($t.Tasks); Builtin = $false }) }
    }
    return $all.ToArray()
}

function Resolve-AZTemplateTasks($Keys) {
    # Converte as chaves do template nas tarefas reais (ignora e avisa as que nao existem mais)
    $byKey = @{}
    foreach ($c in (Get-AZTaskCatalog)) { $byKey[(ConvertTo-AZPlain $c.Key)] = $c }
    $tasks = [System.Collections.ArrayList]::new(); $missing = New-Object System.Collections.Generic.List[string]
    foreach ($k in @($Keys)) {
        $pk = ConvertTo-AZPlain "$k"
        if ($byKey.ContainsKey($pk)) { [void]$tasks.Add(@{ Name = $byKey[$pk].Name; Definition = $byKey[$pk].Definition }) }
        else { $missing.Add("$k") }
    }
    return @{ Tasks = $tasks; Missing = $missing.ToArray() }
}

function Invoke-AZTemplate($Template) {
    if (-not $Template) { return }
    $r = Resolve-AZTemplateTasks $Template.Tasks
    foreach ($m in $r.Missing) { Update-Status "AVISO: tarefa não encontrada no template '$($Template.Name)': $m" }
    if ($r.Tasks.Count -eq 0) { [System.Windows.Forms.MessageBox]::Show($form, "Este template não tem nenhuma tarefa válida.", "Template", "OK", "Warning") | Out-Null; return }
    $names = @($r.Tasks | ForEach-Object { "- $($_.Name)" })
    $shown = ($names | Select-Object -First 12) -join "`n"
    if ($names.Count -gt 12) { $shown += "`n... e mais $($names.Count - 12)" }
    if (-not (Confirm-Action "Executar '$($Template.Name)' ($($r.Tasks.Count) tarefa(s))?`n`n$shown" "Executar template")) { return }
    Update-Status "Template '$($Template.Name)': $($r.Tasks.Count) tarefa(s)."
    Start-Execution -CustomTasks $r.Tasks -Title $Template.Name
}

# ---------- Painel "Este computador" (modelo, serial, usuario, Windows, hardware) ----------
$script:azMachineInfoWork = {
    $ErrorActionPreference = 'SilentlyContinue'
    $cs = Get-CimInstance Win32_ComputerSystem; $bios = Get-CimInstance Win32_BIOS; $os = Get-CimInstance Win32_OperatingSystem
    $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1; $disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
    $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
    $ip = (Get-CimInstance Win32_NetworkAdapterConfiguration -Filter "IPEnabled=true" | Where-Object { $_.DefaultIPGateway } | Select-Object -First 1)
    $bit = $null; try { $bit = (Get-CimInstance -Namespace root/cimv2/Security/MicrosoftVolumeEncryption -ClassName Win32_EncryptableVolume -Filter "DriveLetter='C:'" -ErrorAction Stop | Select-Object -First 1).ProtectionStatus } catch {}
    $tpm = $null; try { $tpm = Get-Tpm -ErrorAction Stop } catch {}
    [pscustomobject]@{
        Manufacturer = "$($cs.Manufacturer)"; Model = "$($cs.Model)"; Serial = "$($bios.SerialNumber)"; Bios = "$($bios.SMBIOSBIOSVersion)"
        Host = "$($cs.Name)"; Domain = $(if ($cs.PartOfDomain) { "$($cs.Domain)" } else { "Grupo: $($cs.Domain)" }); ConsoleUser = "$($cs.UserName)"
        Windows = "$($cv.ProductName -replace 'Windows 10','Windows 11') $($cv.DisplayVersion) (build $($cv.CurrentBuild).$($cv.UBR))"
        Cpu = ("$($cpu.Name)" -replace '\s+', ' ').Trim(); RamGB = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
        DiskFreeGB = [math]::Round($disk.FreeSpace / 1GB, 0); DiskTotalGB = [math]::Round($disk.Size / 1GB, 0)
        Ip = $(if ($ip) { "$(@($ip.IPAddress | Where-Object { $_ -match '^\d+\.\d+\.\d+\.\d+$' })[0])" } else { '' }); Boot = $os.LastBootUpTime
        BitLocker = $(if ($null -eq $bit) { '?' } elseif ([int]$bit -eq 1) { 'ativo' } else { 'desligado' })
        Tpm = $(if ($tpm) { if ($tpm.TpmPresent) { if ($tpm.TpmReady) { 'pronto' } else { 'presente' } } else { 'ausente' } } else { '?' })
    }
}

function Get-AZMachineInfoLines {
    $i = $script:azMachineInfo
    if (-not $i) { return @("Carregando informações do computador...", "", "") }
    $up = if ($i.Boot) { $s = (Get-Date) - [datetime]$i.Boot; "{0}d {1}h" -f [int][math]::Floor($s.TotalDays), $s.Hours } else { '?' }
    $user = if ($env:USERDOMAIN) { "$($env:USERDOMAIN)\$($env:USERNAME)" } else { "$($env:USERNAME)" }
    $c1 = @("Modelo:  $(if ("$($i.Model)" -like "$($i.Manufacturer)*") { $i.Model } else { "$($i.Manufacturer) $($i.Model)" })", "Serial:  $($i.Serial)", "BIOS:  $($i.Bios)", "Nome:  $($i.Host)") -join "`n"
    $c2 = @("Usuário:  $user", "Domínio:  $($i.Domain)", "IP:  $($i.Ip)", "Ligado há:  $up") -join "`n"
    $c3 = @("Windows:  $($i.Windows)", "CPU:  $($i.Cpu)", "RAM:  $($i.RamGB) GB    Disco C:  $($i.DiskFreeGB) livres de $($i.DiskTotalGB) GB", "BitLocker:  $($i.BitLocker)    TPM:  $($i.Tpm)") -join "`n"
    return @($c1, $c2, $c3)
}

function Update-AZMachineInfoPanel {
    $p = $script:homePanel; if (-not $p) { return }
    $card = $p.Controls | Where-Object { $_.Name -eq 'AZHomeInfo' } | Select-Object -First 1
    if (-not $card) { return }
    $cols = @(Get-AZMachineInfoLines)
    $n = 0; foreach ($l in @($card.Controls | Where-Object { $_.Tag -eq 'AZInfoCol' } | Sort-Object Left)) { $l.Text = "$($cols[$n])"; $n++ }
}

function Request-AZMachineInfo([switch]$Force) {
    if ($script:azMachineInfoBusy) { return }
    if ($script:azMachineInfo -and -not $Force) { return }
    $script:azMachineInfoBusy = $true
    Start-AZAsync -Work $script:azMachineInfoWork -OnDone {
        param($r)
        $script:azMachineInfoBusy = $false
        $v = @($r | Where-Object { $_ }) | Select-Object -First 1
        if ($v) { $script:azMachineInfo = $v; Update-AZMachineInfoPanel }
    } -OnError { param($m) $script:azMachineInfoBusy = $false; Update-Status "AVISO: não foi possível ler os dados do computador: $m" }
}

function New-AZMachineInfoCard {
    $card = New-Object System.Windows.Forms.Panel
    $card.Name = 'AZHomeInfo'; $card.Height = 96; $card.Margin = New-Object System.Windows.Forms.Padding(6, 4, 6, 6)
    $card.BorderStyle = 'FixedSingle'; $card.Padding = New-Object System.Windows.Forms.Padding(8, 6, 8, 4)
    $cols = @(Get-AZMachineInfoLines)
    foreach ($k in 0..2) {
        $l = New-Object System.Windows.Forms.Label; $l.Tag = 'AZInfoCol'; $l.AutoSize = $false; $l.AutoEllipsis = $true
        $l.Font = New-Object System.Drawing.Font("Segoe UI", 9); $l.Text = "$($cols[$k])"; $l.Top = 6; $l.Height = 84
        $card.Controls.Add($l)
    }
    $btn = New-Object System.Windows.Forms.Button; $btn.Text = "Copiar"; $btn.Tag = 'AZInfoBtn'; $btn.Size = New-Object System.Drawing.Size(70, 24)
    $btn.Add_Click({
        try {
            $card = $this.Parent
            $txt = (@($card.Controls | Where-Object { $_.Tag -eq 'AZInfoCol' } | Sort-Object Left | ForEach-Object { $_.Text }) -join "`n") -replace '\s{2,}', ' '
            [System.Windows.Forms.Clipboard]::SetText($txt); Update-Status "Dados do computador copiados para a área de transferência."
        } catch { }
    })
    $btn2 = New-Object System.Windows.Forms.Button; $btn2.Text = "Atualizar"; $btn2.Tag = 'AZInfoBtn'; $btn2.Size = New-Object System.Drawing.Size(70, 24)
    $btn2.Add_Click({ Request-AZMachineInfo -Force })
    $card.Controls.AddRange(@($btn, $btn2))
    return $card
}

function Update-AZHomeLayout {
    # Cabecalhos na largura toda e botoes que dividem a linha igualmente (nunca ficam cortados na lateral)
    $p = $script:homePanel
    if (-not $p -or $p.ClientSize.Width -lt 200) { return }
    $avail = $p.ClientSize.Width - $p.Padding.Horizontal
    $groups = @{ AZHomeTpl = @{ Min = 290; H = 88 }; AZHomeQuick = @{ Min = 270; H = 80 }; AZHomeCfg = @{ Min = 290; H = 88 } }
    $p.SuspendLayout()
    try {
        foreach ($c in $p.Controls) {
            if ($c.Tag -eq "AZHeader") { $c.Width = [math]::Max(300, $avail - 12); continue }
            if ($c.Name -eq "AZHomeInfo") {
                $c.Width = [math]::Max(300, $avail - 12)
                $inner = $c.ClientSize.Width - 16 - 84
                $w1 = [int]($inner * 0.28); $w2 = [int]($inner * 0.24); $w3 = $inner - $w1 - $w2
                $x = 8; $n = 0
                foreach ($l in @($c.Controls | Where-Object { $_.Tag -eq 'AZInfoCol' } | Sort-Object Left)) { $l.Left = $x; $l.Width = @($w1, $w2, $w3)[$n]; $x += $l.Width + 6; $n++ }
                $by = 6; foreach ($b in @($c.Controls | Where-Object { $_.Tag -eq 'AZInfoBtn' })) { $b.Left = $c.ClientSize.Width - 78; $b.Top = $by; $by += 30 }
                continue
            }
            if ($c.Name -eq "AZHomeScore") { Update-AZScoreCardLayout $c $avail; continue }
            $g = $groups["$($c.Name)"]
            if ($g) {
                $cols = [math]::Max(1, [math]::Floor($avail / ($g.Min + 12)))
                $c.Width = [int]([math]::Floor($avail / $cols) - 12); $c.Height = $g.H
            }
        }
    } finally { $p.ResumeLayout($true) }
    if ($p.HorizontalScroll.Value -ne 0) { $p.AutoScrollPosition = New-Object System.Drawing.Point(0, [math]::Abs($p.AutoScrollPosition.Y)) }
}

function New-AZHomeButton($Title, $Desc, $Tag, [int]$W = 300, [int]$H = 84, [string]$Icon = "") {
    if ('AZHomeButton' -as [type]) {
        # titulo grande/negrito + subtitulo menor (desenhado pelo proprio botao)
        $b = New-Object AZHomeButton; $b.Title = "$Title"; $b.Subtitle = "$Desc"; $b.Text = ""; $b.AccessibleName = "$Title. $Desc"
    } else {
        $b = New-Object System.Windows.Forms.Button; $b.Text = "$Title`r`n$Desc"; $b.TextAlign = 'MiddleLeft'
    }
    $b.Size = New-Object System.Drawing.Size($W, $H); $b.Margin = New-Object System.Windows.Forms.Padding(6)
    $b.Padding = New-Object System.Windows.Forms.Padding(8, 0, 6, 0)
    if ($Icon) { $b.Image = New-AZEmojiBitmap $Icon 34; $b.ImageAlign = 'MiddleLeft'; $b.TextImageRelation = 'ImageBeforeText' }
    $b.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $b.Tag = $Tag
    return $b
}

function Build-AZHome {
    $p = $script:homePanel
    if (-not $p) { return }
    if (-not $script:homeResizeHooked) {
        $script:homeResizeHooked = $true
        # cabecalhos ocupam a largura toda (acompanham o redimensionamento da janela)
        $p.Add_SizeChanged({ Update-AZHomeLayout })
    }
    $p.SuspendLayout()
    try {
        foreach ($c in @($p.Controls)) { $p.Controls.Remove($c); if ($c -is [System.Windows.Forms.Button] -and $c.Image) { $c.Image.Dispose() }; $c.Dispose() }
        $addHeader = {
            param($text)
            $l = New-Object System.Windows.Forms.Label
            $l.Text = $text; $l.AutoSize = $false; $l.Tag = "AZHeader"; $l.Width = [math]::Max(300, $p.ClientSize.Width - 32); $l.Height = 30
            $l.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
            $l.Margin = New-Object System.Windows.Forms.Padding(6, 10, 6, 2); $l.TextAlign = 'BottomLeft'
            $p.Controls.Add($l)   # largura total: forca a quebra de linha sem SetFlowBreak (que deixava um vao grande)
        }
        & $addHeader "Este computador"
        $p.Controls.Add((New-AZMachineInfoCard))
        Request-AZMachineInfo
        & $addHeader "Conformidade"
        $p.Controls.Add((New-AZScoreCard))
        & $addHeader "Templates de ação  (um clique executa a lista de tarefas)"
        $hidden = @(@($script:settings.HomeHidden) | ForEach-Object { ConvertTo-AZPlain "$_" })
        $anyShown = $false
        foreach ($t in (Get-AZAllTemplates)) {
            if ($hidden -contains (ConvertTo-AZPlain "tpl|$($t.Name)")) { continue }
            $anyShown = $true
            $title = if ($t.Builtin) { $t.Name } else { "$($t.Name)  (meu)" }
            $b = New-AZHomeButton $title $t.Description $t 300 76 (Get-AZHomeIcon "tpl|$($t.Name)" $t.Icon); $b.Name = "AZHomeTpl"
            $b.Add_Click({ Invoke-AZTemplate $this.Tag })
            $p.Controls.Add($b)
        }

        $quickShown = @($script:azQuickButtons | Where-Object { $hidden -notcontains (ConvertTo-AZPlain "quick|$($_.Title)") })
        if ($quickShown.Count -gt 0) { & $addHeader "Instalar / ajustar agora" }
        foreach ($q in $quickShown) {
            $anyShown = $true
            $b = New-AZHomeButton $q.Title $q.Desc @{ Name = $q.Title; Description = $q.Desc; Tasks = @($q.Key); Builtin = $true } 240 66 (Get-AZHomeIcon "quick|$($q.Title)"); $b.Name = "AZHomeQuick"
            $b.Add_Click({ Invoke-AZTemplate $this.Tag })
            $p.Controls.Add($b)
        }

        & $addHeader "Configurar"
        if (-not $anyShown) {
            $info = New-Object System.Windows.Forms.Label
            $info.Text = "Todos os itens da Home estão escondidos. Use 'Personalizar Home...' para escolher o que mostrar."
            $info.AutoSize = $false; $info.Tag = "AZHeader"; $info.Height = 24; $info.Width = [math]::Max(300, $p.ClientSize.Width - 32); $info.Margin = New-Object System.Windows.Forms.Padding(6)
            $p.Controls.Add($info)
        }
        $bMgr = New-AZHomeButton "Configurar templates..." "Criar, editar, duplicar e excluir seus templates" $null 300 74 (ConvertFrom-AZCodePoint 0x1F6E0)
        $bMgr.Name = "AZHomeCfg"; $bMgr.Add_Click({ Show-AZTemplateManager })
        $bHome = New-AZHomeButton "Personalizar Home..." "Escolha o que aparece aqui e troque os ícones" $null 300 74 (ConvertFrom-AZCodePoint 0x1F39B)
        $bHome.Name = "AZHomeCfg"; $bHome.Add_Click({ Show-AZHomeCustomizer })
        $bNew = New-AZHomeButton "Novo template..." "Escolha as tarefas, o ícone e salve com um nome" $null 300 74 (ConvertFrom-AZCodePoint 0x2795)
        $bNew.Name = "AZHomeCfg"; $bNew.Add_Click({ if (Show-AZTemplateEditor $null) { Build-AZHome } })
        $p.Controls.AddRange(@($bHome, $bMgr, $bNew))
    } finally { $p.ResumeLayout($true) }
    Apply-DarkTheme -Control $p
    Update-AZHomeScoreCard
    Update-AZHomeLayout
}

function Save-AZTemplates($list) {
    $prev = $script:settings.ActionTemplates
    $script:settings.ActionTemplates = @($list)
    if (-not (Save-AZSettings)) { $script:settings.ActionTemplates = $prev; return $false }
    return $true
}

function Show-AZTemplateEditor($Template) {
    # Retorna $true se salvou. $Template = $null para criar um novo; hashtable (nao padrao) para editar.
    $isNew = ($null -eq $Template)
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = $(if ($isNew) { "Novo template" } else { "Editar template" }); $dlg.Size = New-Object System.Drawing.Size(680, 600)
    $dlg.StartPosition = "CenterParent"; $dlg.FormBorderStyle = "FixedDialog"; $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false; $dlg.TopMost = $true
    $ui = @{ Dialog = $dlg; Saved = $false; OldName = $(if ($isNew) { "" } else { $Template.Name }) }; $script:tplUi = $ui
    $dlg.Controls.Add((New-AZUiLabel "Nome:" 15 15 80))
    $ui.Name = New-Object System.Windows.Forms.TextBox; $ui.Name.Location = New-Object System.Drawing.Point(100, 15); $ui.Name.Width = 540; $ui.Name.MaxLength = 40
    $dlg.Controls.Add($ui.Name)
    $dlg.Controls.Add((New-AZUiLabel "Descrição:" 15 48 80))
    $ui.Desc = New-Object System.Windows.Forms.TextBox; $ui.Desc.Location = New-Object System.Drawing.Point(100, 48); $ui.Desc.Width = 540; $ui.Desc.MaxLength = 120
    $dlg.Controls.Add($ui.Desc)
    $dlg.Controls.Add((New-AZUiLabel "Ícone (emoji):" 15 81 90))
    $ui.Icon = New-Object System.Windows.Forms.TextBox; $ui.Icon.Location = New-Object System.Drawing.Point(100, 80); $ui.Icon.Width = 60; $ui.Icon.MaxLength = 8
    $ui.Icon.Font = New-Object System.Drawing.Font("Segoe UI Emoji", 12); $ui.Icon.Text = $(if ($isNew) { (ConvertFrom-AZCodePoint 0x1F4CC) } else { "$($Template.Icon)" })
    $bPick = New-AZUiButton "Escolher..." 170 80 110
    $bPick.Add_Click({ $r = Show-AZIconPicker $script:tplUi.Icon.Text "Ícone do template"; if ($null -ne $r) { $script:tplUi.Icon.Text = $r } })
    $dlg.Controls.AddRange(@($ui.Icon, $bPick))
    $dlg.Controls.Add((New-AZUiLabel "Marque as tarefas (executam na ordem da lista; use Subir/Descer):" 15 116 640))

    $ui.List = New-Object System.Windows.Forms.CheckedListBox
    $ui.List.Location = New-Object System.Drawing.Point(15, 142); $ui.List.Size = New-Object System.Drawing.Size(540, 366); $ui.List.CheckOnClick = $true
    $ui.Keys = New-Object System.Collections.ArrayList
    $catalog = @(Get-AZTaskCatalog)
    $byKey = @{}; foreach ($c in $catalog) { $byKey[$c.Key] = $c }
    $ordered = New-Object System.Collections.Generic.List[object]
    $chosenKeys = @(); if (-not $isNew) { $chosenKeys = @($Template.Tasks | Where-Object { $byKey.ContainsKey("$_") }) }
    foreach ($k in $chosenKeys) { $ordered.Add(@{ Item = $byKey["$k"]; Checked = $true }) }
    foreach ($c in $catalog) { if ($chosenKeys -notcontains $c.Key) { $ordered.Add(@{ Item = $c; Checked = $false }) } }
    foreach ($o in $ordered) { [void]$ui.List.Items.Add("[$($o.Item.GroupLabel)] $($o.Item.Name)", $o.Checked); [void]$ui.Keys.Add($o.Item.Key) }
    $dlg.Controls.Add($ui.List)
    $bUp = New-AZUiButton "Subir" 565 142 85; $bDown = New-AZUiButton "Descer" 565 176 85
    $move = {
        param([int]$delta)
        $u = $script:tplUi; $i = $u.List.SelectedIndex; $j = $i + $delta
        if ($i -lt 0 -or $j -lt 0 -or $j -ge $u.List.Items.Count) { return }
        $ti = $u.List.Items[$i]; $ci = $u.List.GetItemChecked($i); $tj = $u.List.Items[$j]; $cj = $u.List.GetItemChecked($j)
        $u.List.Items[$i] = $tj; $u.List.SetItemChecked($i, $cj); $u.List.Items[$j] = $ti; $u.List.SetItemChecked($j, $ci)
        $ki = $u.Keys[$i]; $u.Keys[$i] = $u.Keys[$j]; $u.Keys[$j] = $ki
        $u.List.SelectedIndex = $j
    }
    $script:tplMove = $move
    $bUp.Add_Click({ & $script:tplMove -1 }); $bDown.Add_Click({ & $script:tplMove 1 })
    $dlg.Controls.AddRange(@($bUp, $bDown))
    if (-not $isNew) { $ui.Name.Text = "$($Template.Name)"; $ui.Desc.Text = "$($Template.Description)" }

    $bOk = New-AZUiButton "Salvar" 455 520 95; $bCancel = New-AZUiButton "Cancelar" 560 520 95
    $bCancel.Add_Click({ $script:tplUi.Dialog.Close() })
    $bOk.Add_Click({
        $u = $script:tplUi
        $name = ($u.Name.Text -replace '[\x00-\x1F]', '').Trim(); $desc = ($u.Desc.Text -replace '[\x00-\x1F]', '').Trim()
        if ($name.Length -lt 2) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Informe um nome (mínimo 2 caracteres).", "Template", "OK", "Warning") | Out-Null; return }
        $taken = @(Get-AZAllTemplates | Where-Object { $_.Name -ieq $name -and $_.Name -ine $u.OldName })
        if ($taken.Count -gt 0) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Já existe um template chamado '$name'.", "Template", "OK", "Warning") | Out-Null; return }
        $keys = @(); for ($i = 0; $i -lt $u.List.Items.Count; $i++) { if ($u.List.GetItemChecked($i)) { $keys += "$($u.Keys[$i])" } }
        if ($keys.Count -eq 0) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Marque pelo menos uma tarefa.", "Template", "OK", "Warning") | Out-Null; return }
        $others = @($script:settings.ActionTemplates | Where-Object { $_ -and $_.Name -ine $u.OldName })
        $icon = ($u.Icon.Text -replace '[\x00-\x1F]', '').Trim()
        $mine = @{ Name = $name; Description = $desc; Icon = $icon; Tasks = $keys }
        # na edicao, o template volta para a mesma posicao
        $all = @(); $placed = $false
        foreach ($t in @($script:settings.ActionTemplates)) { if ($t -and $t.Name -ieq $u.OldName -and $u.OldName) { $all += $mine; $placed = $true } elseif ($t) { $all += $t } }
        if (-not $placed) { $all += $mine }
        if (Save-AZTemplates $all) { $u.Saved = $true; Update-Status "Template salvo: $name ($($keys.Count) tarefa(s))."; Build-AZHome; $u.Dialog.Close() }
        else { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Não foi possível salvar as configurações.", "Template", "OK", "Error") | Out-Null }
    })
    $dlg.Controls.AddRange(@($bOk, $bCancel))
    Apply-DarkTheme -Control $dlg
    [void]$dlg.ShowDialog($form)
    $saved = $ui.Saved
    $dlg.Dispose()
    return $saved
}

function Show-AZTemplateManager {
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = "Templates de ação"; $dlg.Size = New-Object System.Drawing.Size(640, 470)
    $dlg.StartPosition = "CenterParent"; $dlg.FormBorderStyle = "FixedDialog"; $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false; $dlg.TopMost = $true
    $ui = @{ Dialog = $dlg }; $script:tplMgr = $ui
    $ui.List = New-Object System.Windows.Forms.ListBox; $ui.List.Location = New-Object System.Drawing.Point(15, 15); $ui.List.Size = New-Object System.Drawing.Size(400, 360)
    $ui.Info = New-AZUiLabel "" 15 380 400; $ui.Info.Height = 45; $ui.Info.TextAlign = "TopLeft"
    $bNew = New-AZUiButton "Novo..." 430 15 180; $bEdit = New-AZUiButton "Editar..." 430 50 180; $bDup = New-AZUiButton "Duplicar" 430 85 180
    $bDel = New-AZUiButton "Excluir" 430 120 180; $bClose = New-AZUiButton "Fechar" 430 390 180
    $dlg.Controls.AddRange(@($ui.List, $ui.Info, $bNew, $bEdit, $bDup, $bDel, $bClose))
    $script:tplMgrRefresh = {
        $u = $script:tplMgr; $u.All = @(Get-AZAllTemplates)
        $u.List.Items.Clear()
        foreach ($t in $u.All) { [void]$u.List.Items.Add($(if ($t.Builtin) { "$($t.Name)   (padrão)" } else { "$($t.Name)   (meu)" })) }
        Build-AZHome
    }
    $ui.List.Add_SelectedIndexChanged({
        $u = $script:tplMgr; $i = $u.List.SelectedIndex
        if ($i -ge 0 -and $i -lt $u.All.Count) { $t = $u.All[$i]; $u.Info.Text = "$($t.Description)`n$(@($t.Tasks).Count) tarefa(s)$(if ($t.Builtin) { ' - padrao: use Duplicar para personalizar.' })" }
    })
    $bNew.Add_Click({ if (Show-AZTemplateEditor $null) { & $script:tplMgrRefresh } })
    $bEdit.Add_Click({
        $u = $script:tplMgr; $i = $u.List.SelectedIndex; if ($i -lt 0) { return }
        $t = $u.All[$i]
        if ($t.Builtin) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Templates padrão não podem ser editados. Use 'Duplicar' para criar uma copia sua.", "Templates", "OK", "Information") | Out-Null; return }
        if (Show-AZTemplateEditor $t) { & $script:tplMgrRefresh }
    })
    $bDup.Add_Click({
        $u = $script:tplMgr; $i = $u.List.SelectedIndex; if ($i -lt 0) { return }
        $t = $u.All[$i]
        $base = "$($t.Name) (copia)"; $n = $base; $k = 2
        while (@(Get-AZAllTemplates | Where-Object { $_.Name -ieq $n }).Count -gt 0) { $n = "$base $k"; $k++ }
        $copy = @{ Name = $n; Description = "$($t.Description)"; Icon = "$($t.Icon)"; Tasks = @($t.Tasks) }
        if (Save-AZTemplates (@($script:settings.ActionTemplates | Where-Object { $_ }) + $copy)) { & $script:tplMgrRefresh }
    })
    $bDel.Add_Click({
        $u = $script:tplMgr; $i = $u.List.SelectedIndex; if ($i -lt 0) { return }
        $t = $u.All[$i]
        if ($t.Builtin) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Templates padrão não podem ser excluidos.", "Templates", "OK", "Information") | Out-Null; return }
        if (-not (Confirm-Action "Excluir o template '$($t.Name)'?")) { return }
        if (Save-AZTemplates @($script:settings.ActionTemplates | Where-Object { $_ -and $_.Name -ine $t.Name })) { & $script:tplMgrRefresh }
    })
    $bClose.Add_Click({ $script:tplMgr.Dialog.Close() })
    & $script:tplMgrRefresh
    Apply-DarkTheme -Control $dlg
    [void]$dlg.ShowDialog($form)
    $dlg.Dispose()
}

function Show-AZHomeCustomizer {
    # Escolhe quais templates e botoes aparecem na Home (marcado = aparece)
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = "Personalizar Home"; $dlg.Size = New-Object System.Drawing.Size(560, 610)
    $dlg.StartPosition = "CenterParent"; $dlg.FormBorderStyle = "FixedDialog"; $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false; $dlg.TopMost = $true
    $ui = @{ Dialog = $dlg }; $script:homeCustUi = $ui
    $dlg.Controls.Add((New-AZUiLabel "Marque o que deve aparecer na Home (os desmarcados ficam escondidos; você pode voltar aqui quando quiser):" 15 12 515))
    $dlg.Controls[0].Height = 40; $dlg.Controls[0].TextAlign = "TopLeft"
    $ui.List = New-Object System.Windows.Forms.CheckedListBox
    $ui.List.Location = New-Object System.Drawing.Point(15, 58); $ui.List.Size = New-Object System.Drawing.Size(515, 400); $ui.List.CheckOnClick = $true
    $ui.Ids = New-Object System.Collections.ArrayList
    $hidden = @(@($script:settings.HomeHidden) | ForEach-Object { ConvertTo-AZPlain "$_" })
    $ui.TplIcons = @{}
    foreach ($t in (Get-AZAllTemplates)) {
        $id = "tpl|$($t.Name)"; $ui.TplIcons[$id] = "$($t.Icon)"
        [void]$ui.List.Items.Add("[Template] $(Get-AZHomeIcon $id $t.Icon) $($t.Name)$(if (-not $t.Builtin) { '  (meu)' })", ($hidden -notcontains (ConvertTo-AZPlain $id))); [void]$ui.Ids.Add($id)
    }
    foreach ($q in $script:azQuickButtons) {
        $id = "quick|$($q.Title)"
        [void]$ui.List.Items.Add("[Botão] $(Get-AZHomeIcon $id) $($q.Title) - $($q.Desc)", ($hidden -notcontains (ConvertTo-AZPlain $id))); [void]$ui.Ids.Add($id)
    }
    $ui.PendingIcons = @{}; foreach ($k in @($script:settings.HomeIcons.Keys)) { $ui.PendingIcons[$k] = $script:settings.HomeIcons[$k] }
    $bIcon = New-AZUiButton "Alterar ícone..." 15 505 140
    $bIcon.Add_Click({
        $u = $script:homeCustUi; $i = $u.List.SelectedIndex
        if ($i -lt 0) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Selecione um item da lista para trocar o ícone.", "Home", "OK", "Information") | Out-Null; return }
        $id = "$($u.Ids[$i])"
        $cur = if ($u.PendingIcons.ContainsKey($id)) { $u.PendingIcons[$id] } else { Get-AZHomeIcon $id "$($u.TplIcons[$id])" }
        $r = Show-AZIconPicker $cur "Ícone de: $($u.List.Items[$i])"
        if ($null -eq $r) { return }
        if ($r -eq "") { [void]$u.PendingIcons.Remove($id) } else { $u.PendingIcons[$id] = $r }
        $u.List.Items[$i] = ($u.List.Items[$i] -replace '^(\[[^\]]+\]) \S+ ', '$1 ')   # remove emoji antigo do texto
        $u.List.Items[$i] = ($u.List.Items[$i] -replace '^(\[[^\]]+\]) ', ("`$1 " + $(if ($r -eq "") { Get-AZHomeIcon $id "$($u.TplIcons[$id])" } else { $r }) + " "))
        $u.List.SetItemChecked($i, $u.List.GetItemChecked($i))
    })
    $bAll = New-AZUiButton "Marcar todos" 15 470 120; $bNone = New-AZUiButton "Desmarcar todos" 145 470 130
    $bOk = New-AZUiButton "Salvar" 330 470 95; $bCancel = New-AZUiButton "Cancelar" 435 470 95
    $bAll.Add_Click({ $l = $script:homeCustUi.List; for ($i = 0; $i -lt $l.Items.Count; $i++) { $l.SetItemChecked($i, $true) } })
    $bNone.Add_Click({ $l = $script:homeCustUi.List; for ($i = 0; $i -lt $l.Items.Count; $i++) { $l.SetItemChecked($i, $false) } })
    $bCancel.Add_Click({ $script:homeCustUi.Dialog.Close() })
    $bOk.Add_Click({
        $u = $script:homeCustUi
        $hide = @(); for ($i = 0; $i -lt $u.List.Items.Count; $i++) { if (-not $u.List.GetItemChecked($i)) { $hide += "$($u.Ids[$i])" } }
        $prev = $script:settings.HomeHidden; $prevIcons = $script:settings.HomeIcons
        $script:settings.HomeHidden = $hide; $script:settings.HomeIcons = $u.PendingIcons
        if (-not (Save-AZSettings)) { $script:settings.HomeHidden = $prev; $script:settings.HomeIcons = $prevIcons; [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Não foi possível salvar as configurações.", "Home", "OK", "Error") | Out-Null; return }
        Update-Status "Home personalizada: $($u.List.Items.Count - $hide.Count) item(ns) visível(is), $($hide.Count) escondido(s)."
        Build-AZHome
        $u.Dialog.Close()
    })
    $dlg.Controls.AddRange(@($ui.List, $bAll, $bNone, $bIcon, $bOk, $bCancel))
    Apply-DarkTheme -Control $dlg
    [void]$dlg.ShowDialog($form)
    $dlg.Dispose()
}