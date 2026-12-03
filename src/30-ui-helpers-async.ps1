# #############################################################################
# ####### INICIO DE TODAS AS DEFINICOES DE FUNCOES #######
# #############################################################################

# --- Funcoes Auxiliares de UI ---
function Add-ListViewColumns {
    param(
        [System.Windows.Forms.ListView]$ListView,
        [string[]]$Columns
    )
    $ListView.Columns.Clear()
    foreach ($col in $Columns) {
        $ListView.Columns.Add($col, -2) | Out-Null
    }
}

function Create-TitledControlPanel {
    param(
        [System.Windows.Forms.Control]$ParentControl,
        [string]$Title,
        [System.Windows.Forms.Control]$Control,
        [string]$ExtraButtonText = "",
        [scriptblock]$ExtraButtonAction = $null
    )
    $group = New-Object System.Windows.Forms.GroupBox; $group.Text = $Title; $group.Dock = "Fill"
    
    $Control.Dock = "Fill"
    $Control.BorderStyle = [System.Windows.Forms.BorderStyle]::None
    
    $buttonPanel = New-Object System.Windows.Forms.Panel; $buttonPanel.Height = 30; $buttonPanel.Dock = "Bottom"
      
    # Botao Marcar Todos
    $selectAllBtn = New-Object System.Windows.Forms.Button
    $selectAllBtn.Text = "Marcar Todos"
    $selectAllBtn.Dock = "Left"
    $selectAllBtn.AutoSize = $true
    $selectAllBtn.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $selectAllBtn.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0) # Espaco interno para beleza

    # Botao Desmarcar Todos
    $deselectAllBtn = New-Object System.Windows.Forms.Button
    $deselectAllBtn.Text = "Desmarcar Todos"
    $deselectAllBtn.Dock = "Left"
    $deselectAllBtn.AutoSize = $true
    $deselectAllBtn.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $deselectAllBtn.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0) # Espaco interno para beleza
    
    # ------------------------------------
    
    $selectAllBtn.Add_Click({ 
        $targetControl = $this.Parent.Parent.Controls | Where-Object { $_ -isnot [System.Windows.Forms.Panel] }
        if ($targetControl) { Set-CheckedStateOnControl -Control $targetControl -State $true }
    })
    $deselectAllBtn.Add_Click({ 
        $targetControl = $this.Parent.Parent.Controls | Where-Object { $_ -isnot [System.Windows.Forms.Panel] }
        if ($targetControl) { Set-CheckedStateOnControl -Control $targetControl -State $false }
    })
    
    # A ordem aqui importa para o Dock=Left. O primeiro adicionado fica na extrema esquerda.
    $buttonPanel.Controls.AddRange(@($deselectAllBtn, $selectAllBtn))

    if (-not [string]::IsNullOrWhiteSpace($ExtraButtonText) -and $ExtraButtonAction) {
        $extraBtn = New-Object System.Windows.Forms.Button
        $extraBtn.Text = $ExtraButtonText
        $extraBtn.Dock = "Right"
        # Aplicamos a mesma logica para o botao extra, caso ele exista
        $extraBtn.AutoSize = $true
        $extraBtn.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
        $extraBtn.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0)
        
        $extraBtn.Add_Click($ExtraButtonAction)
        $buttonPanel.Controls.Add($extraBtn)
    }

    $group.Controls.AddRange(@($Control, $buttonPanel))
    $ParentControl.Controls.Add($group)
    
    return $Control
}

function Create-ListViewManagementPanel {
    param(
        [string]$Title,
        [string]$AnalyzeButtonText,
        [string]$CleanButtonText
    )
    $group = New-Object System.Windows.Forms.GroupBox; $group.Text = $Title; $group.Dock = "Fill"
    $listView = New-Object System.Windows.Forms.ListView; $listView.Dock = "Fill"; $listView.View = "Details"; $listView.CheckBoxes = $true
    
    $buttonPanel = New-Object System.Windows.Forms.Panel; $buttonPanel.Height = 30; $buttonPanel.Dock = "Bottom"
    
    # --- CORREcaO: AutoSize ---
    $analyzeButton = New-Object System.Windows.Forms.Button; $analyzeButton.Text = $AnalyzeButtonText; $analyzeButton.Dock = "Left"
    $analyzeButton.AutoSize = $true; $analyzeButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink; $analyzeButton.Padding = New-Object System.Windows.Forms.Padding(10,0,10,0)
    
    $cleanButton = New-Object System.Windows.Forms.Button; $cleanButton.Text = $CleanButtonText; $cleanButton.Dock = "Right"; $cleanButton.Enabled = $false
    $cleanButton.AutoSize = $true; $cleanButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink; $cleanButton.Padding = New-Object System.Windows.Forms.Padding(10,0,10,0)
    # --------------------------
    
    $buttonPanel.Controls.AddRange(@($analyzeButton, $cleanButton))
    $group.Controls.AddRange(@($listView, $buttonPanel))
    
    return @{
        Group = $group
        Control = $listView
        AnalyzeButton = $analyzeButton
        CleanButton = $cleanButton
    }
}

function Create-TreeViewAnalysisPanel {
    param(
        [string]$Title,
        [string]$AnalyzeButtonText
    )
    $group = New-Object System.Windows.Forms.GroupBox; $group.Text = $Title; $group.Dock = "Fill"
    $treeView = New-Object System.Windows.Forms.TreeView; $treeView.Dock = "Fill"; $treeView.CheckBoxes = $true
    
    $summaryLabel = New-Object System.Windows.Forms.Label; $summaryLabel.Dock = "Bottom"; $summaryLabel.Text = "Total a ser limpo: 0 B"; $summaryLabel.TextAlign = "MiddleRight"
    
    # --- LAYOUT DE BOTOES (TableLayoutPanel) ---
    $buttonPanel = New-Object System.Windows.Forms.TableLayoutPanel
    $buttonPanel.Height = 35; $buttonPanel.Dock = "Bottom"
    # Agora sao 6 colunas para caber o novo botao
    $buttonPanel.ColumnCount = 6
    $buttonPanel.RowCount = 1
    
    # Configuracao das Colunas:
    # 1. Analisar | 2. Filtro | 3. Vazio | 4. Segura (Select) | 5. Total (Select) | 6. Limpar Agora (Acao)
    $buttonPanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::AutoSize)))
    $buttonPanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Absolute, 150)))
    $buttonPanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 100)))
    $buttonPanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::AutoSize)))
    $buttonPanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::AutoSize)))
    $buttonPanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::AutoSize)))

    # 1. Botao Analisar
    $analyzeButton = New-Object System.Windows.Forms.Button; $analyzeButton.Text = $AnalyzeButtonText; $analyzeButton.Dock = "Fill"
    $analyzeButton.AutoSize = $true; $analyzeButton.Padding = New-Object System.Windows.Forms.Padding(5,0,5,0)
    
    # 2. Filtro de Ordenacao
    $cbFiltro = New-Object System.Windows.Forms.ComboBox
    $cbFiltro.Items.AddRange(@("Tamanho (Maior > Menor)", "Nome (A-Z)"))
    $cbFiltro.SelectedIndex = 0 
    $cbFiltro.DropDownStyle = "DropDownList"
    $cbFiltro.Dock = "Fill"
    $cbFiltro.Margin = New-Object System.Windows.Forms.Padding(0, 4, 0, 0)

    # 4. Botao Limpeza Segura (Apenas Seleciona)
    $simpleCleanButton = New-Object System.Windows.Forms.Button; $simpleCleanButton.Text = "Limpeza Segura"; $simpleCleanButton.Dock = "Fill"; $simpleCleanButton.Enabled = $false
    $simpleCleanButton.AutoSize = $true; $simpleCleanButton.Padding = New-Object System.Windows.Forms.Padding(5,0,5,0)
    $toolTip = New-Object System.Windows.Forms.ToolTip
    $toolTip.SetToolTip($simpleCleanButton, "Seleciona apenas itens seguros (cache, temp). Não apaga nada ainda.")

    # 5. Botao Limpeza Total (Apenas Seleciona)
    $deepCleanButton = New-Object System.Windows.Forms.Button; $deepCleanButton.Text = "Limpeza Total"; $deepCleanButton.Dock = "Fill"; $deepCleanButton.Enabled = $false
    $deepCleanButton.AutoSize = $true; $deepCleanButton.Padding = New-Object System.Windows.Forms.Padding(5,0,5,0)
    $deepCleanButton.BackColor = [System.Drawing.Color]::Salmon
    $deepCleanButton.ForeColor = [System.Drawing.Color]::White
    $toolTip.SetToolTip($deepCleanButton, "Seleciona TODOS os itens da lista. Não apaga nada ainda.")

    # 6. NOVO BOTAO: LIMPAR AGORA (Executa)
    $cleanNowButton = New-Object System.Windows.Forms.Button; 
	$cleanNowButton.Name = "CleanNowButton" 
	$cleanNowButton.Text = "Limpar Agora"; 
	$cleanNowButton.Dock = "Fill"; 
	$cleanNowButton.Enabled = $false
    $cleanNowButton.AutoSize = $true; $cleanNowButton.Padding = New-Object System.Windows.Forms.Padding(5,0,5,0)
    # Cor Hex #234f1e (Verde Floresta)
    $cleanNowButton.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#234f1e") 
    $cleanNowButton.ForeColor = [System.Drawing.Color]::White
    $cleanNowButton.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
    $toolTip.SetToolTip($cleanNowButton, "Executa a limpeza dos itens selecionados acima.")

    # Adiciona os controles nas celulas da tabela
    $buttonPanel.Controls.Add($analyzeButton, 0, 0)
    $buttonPanel.Controls.Add($cbFiltro, 1, 0)
    # Coluna 2 e vazia (Espaco flexivel)
    $buttonPanel.Controls.Add($simpleCleanButton, 3, 0)
    $buttonPanel.Controls.Add($deepCleanButton, 4, 0)
    $buttonPanel.Controls.Add($cleanNowButton, 5, 0) # Adiciona o novo botao na ponta
    
    $group.Controls.AddRange(@($treeView, $summaryLabel, $buttonPanel))
    
    return @{
        Group = $group
        Control = $treeView
        AnalyzeButton = $analyzeButton
        DeepCleanButton = $deepCleanButton
        SimpleCleanButton = $simpleCleanButton
        CleanNowButton = $cleanNowButton  # Retorna o novo botao
        SummaryLabel = $summaryLabel
        SortBox = $cbFiltro
    }
}
function Enable-FormDragging {
    param(
        [System.Windows.Forms.Control]$Control,
        [System.Windows.Forms.Form]$Form
    )
    $script:isMouseDown = $false
    $script:mouseOffset = $null

    $Control.add_MouseDown({
        param($sender, $e)
        if ($e.Button -eq 'Left') {
            $script:isMouseDown = $true
            $script:mouseOffset = $e.Location
        }
    })
    $Control.add_MouseMove({
        param($sender, $e)
        if ($script:isMouseDown) {
            $newLocation = New-Object System.Drawing.Point -ArgumentList @(
                ($Form.Location.X + $e.X - $script:mouseOffset.X),
                ($Form.Location.Y + $e.Y - $script:mouseOffset.Y)
            )
            $Form.Location = $newLocation
        }
    })
    $Control.add_MouseUp({
        $script:isMouseDown = $false
    })
}

# --- Barra de progresso principal (percentual geral da execucao) ---
$script:progBase = 0.0; $script:progSpan = 100.0; $script:progIdx = 0; $script:progBgTotal = 1; $script:progSub = 0; $script:progName = ""
$script:progText = ""; $script:progTaskSw = $null
function Get-AZProgCaption([string]$Text) {
    $el = if ($script:progTaskSw) { $script:progTaskSw.Elapsed } else { [TimeSpan]::Zero }
    $t = if ($el.TotalHours -ge 1) { $el.ToString('hh\:mm\:ss') } else { $el.ToString('mm\:ss') }
    return "$Text   |   $t"
}
$script:progAnimTimer = New-Object System.Windows.Forms.Timer
$script:progAnimTimer.Interval = 120
$script:progAnimTimer.Add_Tick({
    # Batimento: anima a faixa e atualiza o tempo da tarefa (prova visual de que nao travou)
    if (-not $script:progressBar -or -not $script:progressBar.Busy) { $script:progAnimTimer.Stop(); return }
    $script:progressBar.Caption = Get-AZProgCaption $script:progText
    $script:progressBar.Animate()
})

function Set-AZProgress {
    param([double]$Percent, [string]$Text = "", [bool]$Failed = $false, [bool]$Busy = $false, [double]$SliceEnd = 0)
    if (-not $script:progressBar) { return }
    try {
        $script:progText = $Text
        $script:progressBar.Failed = $Failed
        $script:progressBar.Busy = $Busy
        $script:progressBar.SliceEnd = [int][math]::Round([math]::Max(0, [math]::Min(100, $SliceEnd)))
        $script:progressBar.Caption = if ($Busy) { Get-AZProgCaption $Text } else { $Text }
        $script:progressBar.Value = [int][math]::Round([math]::Max(0, [math]::Min(100, $Percent)))
        $script:progressBar.Invalidate()
        if ($Busy) { if (-not $script:progAnimTimer.Enabled) { $script:progAnimTimer.Start() } } else { $script:progAnimTimer.Stop() }
    } catch { }
}

# Tarefas executadas na thread da interface (scans, tarefas interativas): bloqueia so os botoes principais
# (restaurando o estado anterior de cada um) e deixa o Update-Status "bombear" mensagens, para a janela repintar.
$script:isUiThread = $true
$script:uiBusyDepth = 0; $script:pumpUi = $false; $script:uiBusyPrev = @()
function Enter-AZUiBusy {
    $script:uiBusyDepth++
    if ($script:uiBusyDepth -eq 1) {
        $script:pumpUi = $true; $script:uiCancel = $false
        if ($script:progCancelButton) { $script:progCancelButton.Enabled = $true }
        $script:uiBusyPrev = @(@($tabControl, $runAllButton, $runCurrentTabButton) | Where-Object { $_ } | ForEach-Object { ,@($_, $_.Enabled) })
        foreach ($c in $script:uiBusyPrev) { try { $c[0].Enabled = $false } catch { } }
    }
}
function Exit-AZUiBusy {
    $script:uiBusyDepth = [math]::Max(0, $script:uiBusyDepth - 1)
    if ($script:uiBusyDepth -eq 0) {
        $script:pumpUi = $false; $script:uiCancel = $false
        if ($script:progCancelButton) { $script:progCancelButton.Enabled = (Test-AZRunsActive) }
        foreach ($c in $script:uiBusyPrev) { try { $c[0].Enabled = $c[1] } catch { } }
        $script:uiBusyPrev = @()
    }
}

function New-AZCheckedList {
    # Lista de tarefas com botao "Executar" na frente de cada item (cai para a lista comum se o tipo nao existir)
    if ('AZRunListBox' -as [type]) { return (New-Object AZRunListBox) }
    return (New-Object System.Windows.Forms.CheckedListBox)
}

function Apply-DarkTheme {
    param(
        [System.Windows.Forms.Control]$Control
    )
    $Control.BackColor = $script:themeColors.FormBackground
    $Control.ForeColor = $script:themeColors.Foreground

if ($Control -is [System.Windows.Forms.Button]) {
        $Control.FlatStyle = 'Flat'
        $Control.ForeColor = $script:themeColors.ForegroundButton
        $Control.FlatAppearance.BorderColor = $script:themeColors.ControlBorder
        $Control.FlatAppearance.BorderSize = 1

        # CORRECAO: Se for o botao verde, mantem a cor dele. Se nao, usa o roxo padrao.
        if ($Control.Name -eq "CleanNowButton") {
            $Control.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#234f1e")
            $Control.ForeColor = [System.Drawing.Color]::White
        } else {
            $Control.BackColor = $script:themeColors.Accent
        }
        # Hover/pressionado: sem isso o Windows usa um cinza-claro fixo que destoa do tema (e some o texto em temas escuros)
        if ($Control.Parent -and $Control.Parent.Name -eq "TitleBarPanel") {
            $Control.BackColor = $script:themeColors.FormBackground
            $Control.ForeColor = $script:themeColors.Foreground
            $Control.FlatAppearance.BorderSize = 0
            if ($Control.Text -eq "X") {
                $Control.FlatAppearance.MouseOverBackColor = [System.Drawing.Color]::FromArgb(232, 17, 35)
                $Control.FlatAppearance.MouseDownBackColor = [System.Drawing.Color]::FromArgb(180, 10, 25)
            } else {
                $Control.FlatAppearance.MouseOverBackColor = $script:themeColors.ControlBackground
                $Control.FlatAppearance.MouseDownBackColor = $script:themeColors.ControlBorder
            }
        } else {
            $base = $Control.BackColor
            $isLightBase = ((0.299 * $base.R + 0.587 * $base.G + 0.114 * $base.B) -gt 140)
            $Control.FlatAppearance.MouseOverBackColor = $(if ($isLightBase) { [System.Windows.Forms.ControlPaint]::Dark($base, 0.05) } else { [System.Windows.Forms.ControlPaint]::Light($base, 0.25) })
            $Control.FlatAppearance.MouseDownBackColor = $(if ($isLightBase) { [System.Windows.Forms.ControlPaint]::Dark($base, 0.15) } else { [System.Windows.Forms.ControlPaint]::Dark($base, 0.1) })
        }
        # Botao desabilitado: o texto cinza do Windows some sobre a cor de destaque (principalmente em temas claros).
        # Usa um fundo neutro enquanto desabilitado e restaura a cor ao habilitar.
        if (-not $Control.Enabled) { $Control.BackColor = $script:themeColors.ControlBackground }
        if (-not $script:azBtnHooked) { $script:azBtnHooked = New-Object System.Collections.Generic.HashSet[int] }
        $hid = [System.Runtime.CompilerServices.RuntimeHelpers]::GetHashCode($Control)
        if ($script:azBtnHooked.Add($hid)) {
            $Control.Add_EnabledChanged({
                if ($this.Name -eq "CleanNowButton") { $on = [System.Drawing.ColorTranslator]::FromHtml("#234f1e") } else { $on = $script:themeColors.Accent }
                $this.BackColor = if ($this.Enabled) { $on } else { $script:themeColors.ControlBackground }
            })
            # Botao desabilitado: o Windows desenha o texto num cinza fixo que some em temas escuros; redesenha com cor legivel do tema
            if ($Control.GetType().Name -eq 'Button') {
                $Control.Add_Paint({
                    param($s, $pe)
                    if ($s.Enabled -or ($s.Parent -and $s.Parent.Name -eq "TitleBarPanel")) { return }
                    try {
                        $c = $script:themeColors
                        $mix = [System.Drawing.Color]::FromArgb([int](($c.Foreground.R * 0.6) + ($c.ControlBackground.R * 0.4)), [int](($c.Foreground.G * 0.6) + ($c.ControlBackground.G * 0.4)), [int](($c.Foreground.B * 0.6) + ($c.ControlBackground.B * 0.4)))
                        $rect = $s.ClientRectangle; $rect.Inflate(-1, -1)
                        $br = New-Object System.Drawing.SolidBrush($s.BackColor); $pe.Graphics.FillRectangle($br, $rect); $br.Dispose()
                        [System.Windows.Forms.TextRenderer]::DrawText($pe.Graphics, $s.Text, $s.Font, $s.ClientRectangle, $mix, ([System.Windows.Forms.TextFormatFlags]::HorizontalCenter -bor [System.Windows.Forms.TextFormatFlags]::VerticalCenter -bor [System.Windows.Forms.TextFormatFlags]::EndEllipsis))
                    } catch { }
                })
            }
        }
    }
    elseif ($Control -is [System.Windows.Forms.TextBox]) {
        $Control.BackColor = $script:themeColors.ControlBackground
        $Control.ForeColor = $script:themeColors.Foreground
        $Control.BorderStyle = 'FixedSingle'
    }
    elseif ($Control -is [System.Windows.Forms.ListView]) {
        $Control.BackColor = $script:themeColors.ControlBackground
        $Control.ForeColor = $script:themeColors.Foreground
    }
    elseif ($Control -is [System.Windows.Forms.TreeView] -or $Control -is [System.Windows.Forms.CheckedListBox]) {
        $Control.BackColor = $script:themeColors.ControlBackground
        $Control.ForeColor = $script:themeColors.Foreground
        $Control.BorderStyle = 'FixedSingle'
    }
    elseif ($Control -is [System.Windows.Forms.GroupBox]) {
        $Control.ForeColor = $script:themeColors.Foreground
    }
    elseif ($Control -is [System.Windows.Forms.TabControl]) {
        if ($Control.GetType().Name -eq 'AZTabControl') { $Control.StripColor = $script:themeColors.FormBackground; $Control.Invalidate() }
        foreach ($tabPage in $Control.TabPages) {
            Apply-DarkTheme -Control $tabPage
        }
    }

    if ($Control.GetType().Name -eq "AZProgressBar") {
        $Control.TrackColor = $script:themeColors.ControlBackground
        $Control.FillColor = $script:themeColors.Accent
        $Control.FillText = $script:themeColors.ForegroundButton
        $Control.BorderColor = $script:themeColors.ControlBorder
        $Control.Invalidate()
    }
    if ($Control.GetType().Name -eq "AZRunListBox") {
        $Control.BtnBack = $script:themeColors.Accent
        $Control.BtnFore = $script:themeColors.ForegroundButton
        $Control.Invalidate()
    }

    if ($Control.Controls.Count -gt 0) {
        foreach ($childControl in $Control.Controls) {
            Apply-DarkTheme -Control $childControl
        }
    }
}

function Set-FormTitleBarColor {
    param(
        [System.Windows.Forms.Form]$Form,
        [System.Drawing.Color]$TitleBarBackgroundColor,
        [System.Drawing.Color]$TitleBarTextColor
    )
    try {
        $darkModeValue = 1
        [DwmApi]::DwmSetWindowAttribute($Form.Handle, 20, [ref]$darkModeValue, 4) | Out-Null
        $bgColorRef = ($TitleBarBackgroundColor.B -shl 16) + ($TitleBarBackgroundColor.G -shl 8) + $TitleBarBackgroundColor.R
        [DwmApi]::DwmSetWindowAttribute($Form.Handle, 35, [ref]$bgColorRef, 4) | Out-Null
        $fgColorRef = ($TitleBarTextColor.B -shl 16) + ($TitleBarTextColor.G -shl 8) + $TitleBarTextColor.R
        [DwmApi]::DwmSetWindowAttribute($Form.Handle, 36, [ref]$fgColorRef, 4) | Out-Null
    } catch {
        Update-Status "AVISO: Não foi possível definir a cor da barra de título."
    }
}

# --- Cache local (%LOCALAPPDATA%\AZTools\cache): a tela abre na hora com os ultimos dados e so atualiza quando precisa ---
$script:cacheDir = Join-Path $env:LOCALAPPDATA "AZTools\cache"
function Get-AZCache([string]$Name) {
    try {
        $f = Join-Path $script:cacheDir "$Name.json"
        if (-not (Test-Path -LiteralPath $f)) { return $null }
        $o = [System.IO.File]::ReadAllText($f) | ConvertFrom-Json
        $t = [datetime]::Parse("$($o.Time)", [System.Globalization.CultureInfo]::InvariantCulture, [System.Globalization.DateTimeStyles]::RoundtripKind)
        return @{ Time = $t; Data = $o.Data; AgeMinutes = ((Get-Date) - $t).TotalMinutes }
    } catch { return $null }
}
function Set-AZCache([string]$Name, $Data) {
    try {
        if (-not (Test-Path -LiteralPath $script:cacheDir)) { New-Item -Path $script:cacheDir -ItemType Directory -Force | Out-Null }
        $json = [pscustomobject]@{ Time = (Get-Date).ToString('o'); Data = $Data } | ConvertTo-Json -Depth 6 -Compress
        $f = Join-Path $script:cacheDir "$Name.json"; $tmp = "$f.tmp"
        [System.IO.File]::WriteAllText($tmp, $json, (New-Object System.Text.UTF8Encoding($false)))
        Move-Item -LiteralPath $tmp -Destination $f -Force
    } catch { }
}
function Clear-AZCache { try { if (Test-Path -LiteralPath $script:cacheDir) { Remove-Item -LiteralPath (Join-Path $script:cacheDir '*.json') -Force -ErrorAction SilentlyContinue } } catch { } }
function Format-AZCacheTime($t) { return ([datetime]$t).ToString('dd/MM HH:mm') }

$script:consoleMirror = [bool]$env:AZTOOLS_DEBUG

# --- Execucoes em paralelo: cada execucao (template, item, aba) roda no proprio runspace e aparece na lista "Execucoes" ---
$script:runs = New-Object System.Collections.ArrayList
$script:runSeq = 0
$script:jobComplete = $false; $script:jobReboot = $false

function Test-AZRunsActive { return (@($script:runs | Where-Object { -not $_.Done }).Count -gt 0) }

function Read-AZRunQueue($run) {
    # Passa as mensagens da execucao (ConcurrentQueue) para a fila local da execucao
    $q = $run.Job.Queue; if (-not $q) { return }
    $m = $null
    while ($q.TryDequeue([ref]$m)) { $run.Msgs.Enqueue("$m") }
}

function Stop-AZRun($run) {
    $j = $run.Job; if (-not $j) { return }
    try { if (-not $j.Handle.IsCompleted) { [void]$j.Ps.BeginStop($null, $null) } else { $j.Ps.Dispose(); $j.Runspace.Dispose() } } catch { }
}

function Stop-AZAllRuns {
    foreach ($r in @($script:runs)) { Stop-AZRun $r }
    $script:runs.Clear()
}

function Get-AZTaskLocks($task) {
    # recursos que nao toleram duas execucoes simultaneas (Chocolatey tem trava propria; manutencao do Windows usa o mesmo servico)
    $def = $task.Definition
    $txt = "$($task.Name) " + $(if ($def -is [hashtable]) { "$($def.Action)" } else { "$def" })
    $l = @()
    if ($txt -match 'choco|Install-App|Install-DirectX|Install-VCRedist|Install-DotNet|Install-CustomUrlApp') { $l += 'Chocolatey/instaladores' }
    if ($txt -match 'WindowsUpdate|Force-WindowsUpdates|Run-DISM|Run-SFC|DISM|sfc\.exe|OptionalFeature') { $l += 'Windows Update / DISM / SFC' }
    return $l
}

function Get-AZRunConflicts($tasks) {
    # recursos que a nova execucao usa e que alguma execucao ativa ja esta usando
    $new = @(@($tasks) | ForEach-Object { Get-AZTaskLocks $_ } | Select-Object -Unique)
    if ($new.Count -eq 0) { return @() }
    $busy = @(@($script:runs | Where-Object { -not $_.Done } | ForEach-Object { $_.Locks }) | Select-Object -Unique)
    return @($new | Where-Object { $busy -contains $_ })
}

function Set-AZRunsPanelHeight {
    if (-not $script:runsPanel) { return }
    $n = $script:runs.Count
    if ($n -eq 0) { $script:runsPanel.Visible = $false; $script:runsPanel.Height = 0; return }
    $script:runsPanel.Height = [math]::Min(5, $n) * 19 + 28
    $script:runsPanel.Visible = $true
}

function Update-AZRunPercent($run) {
    $tot = [math]::Max(1, [int]$run.BgTotal)
    $f = ([math]::Max(0, $run.Idx - 1) + ($run.Sub / 100.0)) / $tot
    $run.Percent = $run.Base + $run.Span * $f
    $sub = if ($run.Sub -gt 0) { " ($($run.Sub)% da tarefa)" } else { "" }
    $run.StageText = "Tarefa $($run.Idx) de ${tot}: $($run.TaskName)$sub"
}

# --- Historico de duracao por tarefa (base da previsao de termino) ---
$script:taskTimes = $null
$script:uiCancel = $false; $script:uiCancelledNow = $false
function Get-AZTaskTimes {
    if ($null -eq $script:taskTimes) {
        $script:taskTimes = @{}
        $c = Get-AZCache 'taskTimes'
        if ($c -and $c.Data) { foreach ($p in $c.Data.PSObject.Properties) { try { $script:taskTimes[$p.Name] = [double]$p.Value } catch { } } }
    }
    return $script:taskTimes
}

function Add-AZTaskTime([string]$Name, [double]$Seconds) {
    # media movel: a duracao mais recente pesa 40%
    if (-not $Name -or $Seconds -lt 1) { return }
    $t = Get-AZTaskTimes
    $t[$Name] = if ($t.ContainsKey($Name)) { [math]::Round(0.6 * $t[$Name] + 0.4 * $Seconds, 1) } else { [math]::Round($Seconds, 1) }
    Set-AZCache 'taskTimes' $t
}

function Format-AZDuration([double]$Sec) {
    if ($Sec -lt 60) { return "{0} s" -f ([int]([math]::Ceiling($Sec / 5.0)) * 5) }
    $m = [int][math]::Round($Sec / 60)
    if ($m -lt 60) { return "$m min" }
    return "{0} h {1:00} min" -f [int][math]::Floor($m / 60), ($m % 60)
}

function Get-AZRunEta($run) {
    # segundos restantes, ou $null enquanto nao ha base para calcular. Usa o historico de cada tarefa;
    # sem historico, extrapola pelo andamento ja feito.
    if ($run.Done) { return 0 }
    $hist = Get-AZTaskTimes
    $names = @($run.TaskNames); $tot = $names.Count
    if ($run.Idx -ge 1 -and $tot -gt 0) {
        $curIdx = [math]::Min($tot, [math]::Max(1, $run.Idx))
        $known = @($names | Where-Object { $hist.ContainsKey($_) } | ForEach-Object { $hist[$_] })
        $avg = if ($known.Count -gt 0) { ($known | Measure-Object -Average).Average } else { $null }
        $rem = 0.0; $ok = $true
        $cn = $names[$curIdx - 1]; $te = if ($run.TaskSw) { $run.TaskSw.Elapsed.TotalSeconds } else { 0 }
        if ($run.Sub -gt 3) { $rem += $te * (100 - $run.Sub) / $run.Sub }
        elseif ($hist.ContainsKey($cn)) { $rem += [math]::Max($hist[$cn] - $te, [math]::Min(10, $hist[$cn] * 0.15)) }
        elseif ($null -ne $avg) { $rem += [math]::Max($avg - $te, 5) }
        else { $ok = $false }
        for ($i = $curIdx; $i -lt $tot; $i++) {
            if ($hist.ContainsKey($names[$i])) { $rem += $hist[$names[$i]] } elseif ($null -ne $avg) { $rem += $avg } else { $ok = $false }
        }
        if ($ok) { return $rem }
    }
    $elapsed = $run.Sw.Elapsed.TotalSeconds
    if ($run.Percent -ge 5 -and $elapsed -ge 10) { return ($elapsed * (100 - $run.Percent) / $run.Percent) }
    return $null
}

function Cancel-AZRun($run) {
    if (-not $run -or $run.Done) { return }
    Stop-AZRun $run
    $run.Done = $true; $run.DoneAt = Get-Date; $run.Failed = $true; $run.Sw.Stop(); $run.StageText = "Cancelada pelo usuário"; $run.StateText = "Cancelada"; $run.EtaText = ""
    Update-Status "Execução '$($run.Title)' cancelada pelo usuário."
    if (-not (Test-AZRunsActive)) { Set-AZProgress 100 "Cancelada" $true; $script:uiBeat.Activity = "" }
    Update-AZRunsUi
}

function Request-AZCancel {
    # botao "Cancelar" ao lado da barra de progresso (e na lista Execucoes)
    if ($script:pumpUi) {
        if (Confirm-Action "Cancelar a tarefa em andamento?`n`nEla é interrompida no próximo ponto seguro." "Cancelar") { Update-Status "Cancelamento solicitado..."; $script:uiCancel = $true }   # o aviso vem ANTES da bandeira (senao o proprio aviso consome o cancelamento)
        return
    }
    $active = @($script:runs | Where-Object { -not $_.Done })
    if ($active.Count -eq 0) { return }
    $sel = $script:runsList.SelectedItems | Select-Object -First 1
    $target = if ($sel) { $active | Where-Object { $_.Id -eq $sel.Tag } | Select-Object -First 1 } else { $null }
    if (-not $target -and $active.Count -eq 1) { $target = $active[0] }
    if ($target) {
        if (Confirm-Action "Cancelar a execução '$($target.Title)'?`n`nA tarefa em andamento é interrompida (um programa externo já iniciado, como um instalador, pode terminar sozinho)." "Cancelar execução") { Cancel-AZRun $target }
    } else {
        if (Confirm-Action "Cancelar TODAS as $($active.Count) execuções em andamento?`n`n(Para cancelar só uma, selecione-a na lista Execuções.)" "Cancelar execuções") { foreach ($r in $active) { Cancel-AZRun $r } }
    }
}

function Update-AZRunsUi {
    # lista de execucoes + barra geral (media das execucoes ativas) + previsao de termino
    $maxEta = $null; $anyUnknown = $false
    foreach ($r in @($script:runs)) {
        if (-not $r.Item) { continue }
        $el = $r.Sw.Elapsed
        $t = if ($el.TotalHours -ge 1) { $el.ToString('hh\:mm\:ss') } else { $el.ToString('mm\:ss') }
        if ($r.Done) { $r.EtaText = "" }
        else {
            $e = Get-AZRunEta $r
            if ($null -eq $e) { $r.EtaText = "calculando..."; $anyUnknown = $true } else { $r.EtaText = "~$(Format-AZDuration $e)"; if ($null -eq $maxEta -or $e -gt $maxEta) { $maxEta = $e } }
        }
        $si = $r.Item.SubItems
        $si[1].Text = "$($r.StageText)"; $si[2].Text = "$([int][math]::Round($r.Percent))%"; $si[3].Text = $t; $si[4].Text = "$($r.EtaText)"; $si[5].Text = "$($r.StateText)"
    }
    $active = @($script:runs | Where-Object { -not $_.Done })
    if ($script:progCancelButton) { $script:progCancelButton.Enabled = ($active.Count -gt 0 -or [bool]$script:pumpUi) }
    if ($active.Count -eq 0 -or $script:pumpUi) { return }
    $oldest = ($active | Sort-Object { $_.Sw.Elapsed } -Descending | Select-Object -First 1)
    $script:progTaskSw = $oldest.Sw
    $etaCaption = if ($anyUnknown -or $null -eq $maxEta) { "calculando previsão" } else { "restam ~$(Format-AZDuration $maxEta)" }
    if ($active.Count -eq 1) {
        $r = $active[0]
        Set-AZProgress $r.Percent "$($r.Title): $($r.StageText)  -  $etaCaption" $false $true ($r.Base + $r.Span * ([math]::Min($r.Idx, $r.BgTotal) / [math]::Max(1, $r.BgTotal)))
    } else {
        $avg = ($active | ForEach-Object { $_.Percent } | Measure-Object -Average).Average
        Set-AZProgress $avg "$($active.Count) execuções em andamento  -  $etaCaption" $false $true 0
    }
}

# --- Vigia da janela: registra em ui-stalls.log quando a interface fica sem responder (para diagnosticar travamentos) ---
$script:uiBeat = [hashtable]::Synchronized(@{ Beat = [DateTime]::UtcNow.Ticks; Activity = ""; Quit = $false })
$script:uiBeatTimer = New-Object System.Windows.Forms.Timer
$script:uiBeatTimer.Interval = 500
$script:uiBeatTimer.Add_Tick({ $script:uiBeat.Beat = [DateTime]::UtcNow.Ticks })
$script:uiWatchdog = $null
function Start-AZUiWatchdog {
    try {
        $logDir = Join-Path $env:LOCALAPPDATA "AZTools\Logs"
        New-Item -Path $logDir -ItemType Directory -Force -ErrorAction SilentlyContinue | Out-Null
        $script:uiBeatTimer.Start()
        $ps = [powershell]::Create()
        [void]$ps.AddScript({
            param($beat, $logFile, $procId)
            $reported = $false; $since = $null
            while (-not $beat.Quit) {
                Start-Sleep -Milliseconds 1000
                $age = ([DateTime]::UtcNow.Ticks - $beat.Beat) / 1e7
                if ($age -gt 4 -and -not $reported) {
                    $reported = $true; $since = Get-Date
                    $p = Get-Process -Id $procId -ErrorAction SilentlyContinue
                    $kids = @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$procId" -ErrorAction SilentlyContinue | ForEach-Object { $_.Name }) -join ','
                    $line = "{0:yyyy-MM-dd HH:mm:ss}  JANELA SEM RESPOSTA ha {1:N1}s | atividade: {2} | CPU {3:N0}s | memoria {4:N0} MB | processos filhos: {5}" -f (Get-Date), $age, $beat.Activity, $p.CPU, ($p.WorkingSet64 / 1MB), $kids
                    try { Add-Content -Path $logFile -Value $line -Encoding UTF8 } catch { }
                } elseif ($age -lt 1.5 -and $reported) {
                    $reported = $false
                    try { Add-Content -Path $logFile -Value ("{0:yyyy-MM-dd HH:mm:ss}  janela voltou a responder apos ~{1:N0}s (atividade: {2})" -f (Get-Date), ((Get-Date) - $since).TotalSeconds, $beat.Activity) -Encoding UTF8 } catch { }
                }
            }
        }).AddArgument($script:uiBeat).AddArgument((Join-Path $logDir "ui-stalls.log")).AddArgument($PID)
        [void]$ps.BeginInvoke()
        $script:uiWatchdog = $ps
    } catch { }
}

function Add-AZLogBatch([string[]]$Messages) {
    # Grava varias linhas de uma vez (um AppendText e um ScrollToCaret) - evita travar a janela com rajadas de log
    if (-not $Messages -or $Messages.Count -eq 0) { return }
    $ts = Get-Date -Format 'HH:mm:ss'
    $sbLog = New-Object System.Text.StringBuilder
    foreach ($m in $Messages) {
        if ([string]::IsNullOrWhiteSpace($m)) { continue }
        $line = "[$ts] $m"
        [void]$sbLog.Append($line).Append("`r`n")
        if ($script:logWriter) { try { $script:logWriter.WriteLine($line) } catch { } }
    }
    try {
        if ($form -and $form.IsHandleCreated -and -not $form.IsDisposed -and $sbLog.Length -gt 0) {
            if ($statusBox.TextLength -gt 60000) {
                $statusBox.Select(0, $statusBox.GetFirstCharIndexFromLine($statusBox.GetLineFromCharIndex(30000) + 1))
                $statusBox.SelectedText = ""
            }
            $statusBox.AppendText($sbLog.ToString()); $statusBox.ScrollToCaret()
        }
    } catch { }
}

function Update-Status($message) {
    if ([string]::IsNullOrWhiteSpace($message)) { return }
    $logLine = "[$(Get-Date -Format 'HH:mm:ss')] $message"
    
    # O espelho no console so liga com AZTOOLS_DEBUG=1: Write-Host em console oculto/pausado (selecao do mouse)
    # BLOQUEIA a thread da janela e o Windows mostra "nao esta respondendo".
    if ($script:consoleMirror) { Write-Host $logLine -ForegroundColor Cyan }

    try {
        if ($form -and $form.IsHandleCreated -and -not $form.IsDisposed) {
            $append = [Action]{
                # TextLength e O(1); Lines.Count percorre o texto inteiro a cada mensagem
                if ($statusBox.TextLength -gt 60000) {
                    $statusBox.Select(0, $statusBox.GetFirstCharIndexFromLine($statusBox.GetLineFromCharIndex(30000) + 1))
                    $statusBox.SelectedText = ""
                }
                $statusBox.AppendText("$logLine`r`n")
                $statusBox.ScrollToCaret()
            }
            # ($append e um delegate [Action]: invoca com .Invoke(); "& $append" nao funciona com delegate e o erro era engolido pelo catch)
            if ($form.InvokeRequired) { [void]$form.Invoke($append) } else { $append.Invoke() }
        }
    } catch { }   # janela fechando: nao deve derrubar a tarefa
    if ($script:logWriter) { try { $script:logWriter.WriteLine($logLine) } catch { } }
    if ($script:pumpUi) {
        try { [System.Windows.Forms.Application]::DoEvents() } catch { }   # repinta a janela/barra durante tarefas longas
        # botao Cancelar: interrompe a tarefa da janela no proximo log
        if ($script:uiCancel) { $script:uiCancel = $false; $script:uiCancelledNow = $true; throw "Cancelado pelo usuário." }
    }
}

# --- Versao do AZTools: confere se ha versao nova publicada (a cada abertura) e atualiza ---
$script:selfHash = ""; $script:updateAvailable = $false; $script:updateRemoteHash = ""
function Get-AZSelfPath { if ($PSCommandPath) { return $PSCommandPath } return $MyInvocation.MyCommand.Definition }

function Start-AZUpdateCheck {
    try {
        $p = Get-AZSelfPath
        if ($p -and (Test-Path -LiteralPath $p)) { $script:selfHash = (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash.ToLower() }
    } catch { }
    # versao local imediata (sem rede) na barra de titulo; o commit exato vem do GitHub logo depois
    if ($script:selfHash) { $script:azVersionTag = "build $($script:selfHash.Substring(0, 7))"; try { Set-AZGreeting $script:userInfo $false } catch { } }
    Start-AZAsync -ArgumentList @($script:config.UpdateBaseUrl, $script:selfHash) -Work {
        param($base, $self)
        try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}
        $get = {
            param($url)
            $r = [System.Net.HttpWebRequest]::Create($url)
            $r.Timeout = 8000; $r.ReadWriteTimeout = 8000; $r.UserAgent = "AZTools-UpdateCheck"
            $resp = $r.GetResponse()
            try { return (New-Object System.IO.StreamReader($resp.GetResponseStream())).ReadToEnd() } finally { $resp.Close() }
        }
        $txt = & $get "$base/AZTools-main.ps1.sha256?v=$(Get-Random)"
        $h = ($txt.TrimStart([char]0xFEFF) -split '\s+')[0].Trim().ToLower()
        if ($h -notmatch '^[0-9a-f]{64}$') { throw "arquivo de hash publicado inválido" }
        $info = @{ Hash = $h; Cur = $null; Newer = @(); Unknown = $false }
        # Descobre QUAL commit e a versao em uso e quantos commits novos existem, lendo versions.txt (hash do script|commit|data|assunto, mais novo primeiro)
        try {
            if ($self) {
                $vt = & $get "$base/versions.txt?v=$(Get-Random)"
                $fmt = {
                    param($line)
                    $p = $line.TrimStart([char]0xFEFF).Split('|', 4)
                    $when = ''; try { $when = ([datetimeoffset]::Parse($p[2], [Globalization.CultureInfo]::InvariantCulture)).LocalDateTime.ToString('dd/MM/yyyy HH:mm') } catch { }
                    @{ Hash = $p[0].Trim().ToLower(); Sha = $p[1]; When = $when; Subject = $p[3] }
                }
                $newer = New-Object System.Collections.ArrayList
                $found = $false
                foreach ($line in @($vt -split "`r?`n" | Where-Object { $_ -match '^﻿?[0-9a-fA-F]{64}\|' })) {
                    $e = & $fmt $line
                    if ($e.Hash -eq $self) { $info.Cur = $e; $found = $true; break }
                    [void]$newer.Add($e)
                }
                $info.Newer = @($newer); $info.Unknown = (-not $found)
            }
        } catch { }
        return $info
    } -OnDone {
        param($r)
        $o = @($r | Where-Object { $_ -is [hashtable] -and $_.ContainsKey('Hash') }) | Select-Object -First 1
        if (-not $o) { return }
        $remote = "$($o.Hash)"
        $script:updateRemoteHash = $remote
        $short = if ($script:selfHash) { $script:selfHash.Substring(0, 8) } else { "?" }
        if ($o.Cur) { $script:azVersionTag = "commit $($o.Cur.Sha)"; try { Set-AZGreeting $script:userInfo $false } catch { } }
        $curTxt = if ($o.Cur) { "commit $($o.Cur.Sha) de $($o.Cur.When) - $($o.Cur.Subject)" } else { "build $short" }
        if ($script:selfHash -and $remote -ne $script:selfHash) {
            $script:updateAvailable = $true
            $n = @($o.Newer).Count
            Update-Status "NOVA VERSÃO do AZTools disponível. Em uso: $curTxt. Publicada: build $($remote.Substring(0, 8)). Clique em 'Atualizar' na barra de título."
            foreach ($c in @($o.Newer | Select-Object -First 5)) { Update-Status "   + novo: commit $($c.Sha) ($($c.When)) - $($c.Subject)" }
            if ($updateButton) {
                $updateButton.Visible = $true
                if (-not $o.Unknown -and $n -gt 0) { $updateButton.Text = "Atualizar ($n)" }
                try { $toolTipAccess.SetToolTip($updateButton, "Há uma versão nova do AZTools.`n" + ((@($o.Newer | Select-Object -First 8) | ForEach-Object { "$($_.Sha) - $($_.Subject)" }) -join "`n")) } catch { }
            }
        } else {
            $script:updateAvailable = $false
            Update-Status "AZTools atualizado ($curTxt)."
            if ($updateButton) { $updateButton.Visible = $false }
        }
    } -OnError { param($m) Update-Status "AVISO: não foi possível verificar se há versão nova ($m)." }
}

# --- Atualiza o proprio AZTools.exe (ex.: icone novo) em instalacoes antigas, a partir do GitHub ---
# O launcher antigo so atualiza o script; por isso o script (que ele executa) troca o .exe: baixa launcher/AZTools.exe,
# confere o SHA256 publicado (fail closed) e troca o arquivo (o .exe em uso pode ser renomeado; vale na proxima abertura).
function Start-AZLauncherRefresh {
    if ("$env:AZTOOLS_LAUNCHER" -ne 'exe') { return }
    $exe = "$env:AZTOOLS_EXE"
    if (-not $exe -or -not (Test-Path -LiteralPath $exe)) { return }
    Start-AZAsync -ArgumentList @($script:config.UpdateBaseUrl, $exe) -Work {
        param($base, $exe)
        try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}
        try { if (Test-Path -LiteralPath "$exe.old") { Remove-Item -LiteralPath "$exe.old" -Force -ErrorAction Stop } } catch { }
        $get = {
            param($url, $max)
            $r = [System.Net.HttpWebRequest]::Create("${url}?v=$(Get-Random)"); $r.Timeout = 15000; $r.ReadWriteTimeout = 30000; $r.UserAgent = "AZTools-LauncherRefresh"
            $resp = $r.GetResponse()
            try { $ms = New-Object System.IO.MemoryStream; $resp.GetResponseStream().CopyTo($ms) } finally { $resp.Close() }
            if ($ms.Length -le 0 -or $ms.Length -gt $max) { throw "tamanho inesperado ($($ms.Length) bytes)" }
            return , $ms.ToArray()
        }
        $txt = [System.Text.Encoding]::UTF8.GetString((& $get "$base/launcher/AZTools.exe.sha256" 4096))
        $want = ($txt.TrimStart([char]0xFEFF) -split '\s+')[0].Trim().ToLower()
        if ($want -notmatch '^[0-9a-f]{64}$') { throw "hash do launcher publicado inválido" }
        $have = (Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash.ToLower()
        if ($have -eq $want) { return 'igual' }
        $bytes = & $get "$base/launcher/AZTools.exe" 3MB
        $got = ([BitConverter]::ToString([System.Security.Cryptography.SHA256]::Create().ComputeHash($bytes)) -replace '-', '').ToLower()
        if ($got -ne $want) { throw "o launcher baixado não confere com o hash publicado" }
        if ($bytes.Length -lt 1024 -or $bytes[0] -ne 0x4D -or $bytes[1] -ne 0x5A) { throw "o arquivo baixado não é um executável" }
        $new = "$exe.new"; $old = "$exe.old"
        [System.IO.File]::WriteAllBytes($new, $bytes)
        try {
            Move-Item -LiteralPath $exe -Destination $old -Force -ErrorAction Stop
            try { Move-Item -LiteralPath $new -Destination $exe -Force -ErrorAction Stop }
            catch { Move-Item -LiteralPath $old -Destination $exe -Force -ErrorAction SilentlyContinue; throw }
        } finally { if (Test-Path -LiteralPath $new) { Remove-Item -LiteralPath $new -Force -ErrorAction SilentlyContinue } }
        return 'atualizado'
    } -OnDone {
        param($r)
        if (@($r) -contains 'atualizado') {
            Update-Status "AZTools.exe (atualizador/ícone) atualizado a partir do GitHub; vale na próxima abertura."
            try { Start-Process -FilePath "$env:SystemRoot\System32\ie4uinit.exe" -ArgumentList '-show' -WindowStyle Hidden } catch { }
        }
    } -OnError { param($m) Update-Status "AVISO: não foi possível conferir o AZTools.exe ($m)." }
}

function Invoke-AZSelfUpdate {
    $mode = "$env:AZTOOLS_LAUNCHER"
    if ($mode -eq 'exe' -or $mode -eq 'ps1') {
        # Aberto pelo launcher: ele baixa/valida a versao nova a cada abertura; basta reiniciar
        if (-not (Confirm-Action "Há uma versão nova do AZTools.`n`nO AZTools será fechado e aberto de novo (o launcher baixa e valida a versão nova na abertura).`nSalve o que estiver fazendo. Continuar?" "Atualizar AZTools")) { return }
        try {
            if ($mode -eq 'exe' -and $env:AZTOOLS_EXE -and (Test-Path -LiteralPath $env:AZTOOLS_EXE)) {
                Start-Process -FilePath $env:AZTOOLS_EXE
            } else {
                [System.Windows.Forms.MessageBox]::Show($form, "Feche o AZTools e abra de novo pelo launcher para receber a versão nova.", "Atualizar AZTools", "OK", "Information") | Out-Null
                return
            }
        } catch { Update-Status "ERRO ao reabrir: $($_.Exception.Message)"; return }
        $form.Close(); return
    }
    # Aberto direto de um arquivo (ex.: pasta WinTools): baixa, confere o hash e troca o arquivo (com backup)
    $self = Get-AZSelfPath
    if (-not $self -or -not (Test-Path -LiteralPath $self)) { [System.Windows.Forms.MessageBox]::Show($form, "Não consegui localizar o arquivo do AZTools em uso.", "Atualizar AZTools", "OK", "Warning") | Out-Null; return }
    if (-not (Confirm-Action "Há uma versão nova do AZTools.`n`nSera baixada (com conferência SHA256), o arquivo atual vai para um backup na pasta 'Old' e o AZTools será reaberto.`n`nArquivo: $self`nContinuar?" "Atualizar AZTools")) { return }
    $form.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
    Start-AZAsync -ArgumentList @($script:config.UpdateBaseUrl, $script:updateRemoteHash) -Work {
        param($base, $expected)
        try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}
        $r = [System.Net.HttpWebRequest]::Create("$base/AZTools-main.ps1?v=$(Get-Random)"); $r.Timeout = 60000; $r.ReadWriteTimeout = 60000; $r.UserAgent = "AZTools-Update"
        $resp = $r.GetResponse()
        try { $ms = New-Object System.IO.MemoryStream; $resp.GetResponseStream().CopyTo($ms) } finally { $resp.Close() }
        $bytes = $ms.ToArray()
        $actual = ([BitConverter]::ToString([System.Security.Cryptography.SHA256]::Create().ComputeHash($bytes)) -replace '-', '').ToLower()
        if ($actual -ne $expected) { throw "o hash do arquivo baixado não confere (esperado $($expected.Substring(0,12)), obtido $($actual.Substring(0,12)))." }
        $tmp = Join-Path $env:TEMP ("AZTools-main-" + [guid]::NewGuid().ToString("N") + ".ps1")
        [System.IO.File]::WriteAllBytes($tmp, $bytes)
        return $tmp
    } -OnDone {
        param($r)
        $form.Cursor = [System.Windows.Forms.Cursors]::Default
        $tmp = "$($r[0])"; $self = Get-AZSelfPath
        try {
            $dir = Split-Path -Parent $self; $oldDir = Join-Path $dir "Old"
            New-Item -Path $oldDir -ItemType Directory -Force | Out-Null
            Copy-Item -LiteralPath $self -Destination (Join-Path $oldDir ("{0} ({1} - antes da atualização).ps1" -f [System.IO.Path]::GetFileNameWithoutExtension($self), (Get-Date -Format 'yyyyMMdd-HHmm'))) -Force
            Copy-Item -LiteralPath $tmp -Destination $self -Force
            $shaFile = "$self.sha256"; if (Test-Path -LiteralPath $shaFile) { [System.IO.File]::WriteAllText($shaFile, "$($script:updateRemoteHash)`n", (New-Object System.Text.UTF8Encoding($false))) }
            Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
            Update-Status "AZTools atualizado em $self. Reabrindo..."
            Start-Process -FilePath "powershell.exe" -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$self`""
            $form.Close()
        } catch {
            Update-Status "ERRO ao aplicar a atualização: $($_.Exception.Message)"
            [System.Windows.Forms.MessageBox]::Show($form, "Não foi possível aplicar a atualização: $($_.Exception.Message)", "Atualizar AZTools", "OK", "Error") | Out-Null
        }
    } -OnError {
        param($m)
        $form.Cursor = [System.Windows.Forms.Cursors]::Default
        Update-Status "ERRO ao baixar a atualização: $m"
        [System.Windows.Forms.MessageBox]::Show($form, "Não foi possível baixar a atualização: $m", "Atualizar AZTools", "OK", "Error") | Out-Null
    }
}

# --- Execucao assincrona (runspace separado): trabalho pesado fora da thread da interface ---
# $Work deve ser AUTOSSUFICIENTE (roda em outro runspace: nao enxerga funcoes/variaveis do script).
# $OnDone/$OnError rodam na thread da interface (timer), entao podem mexer nos controles.
$script:asyncJobs  = New-Object System.Collections.ArrayList
$script:asyncTimer = New-Object System.Windows.Forms.Timer
$script:asyncTimer.Interval = 150
$script:asyncTimer.Add_Tick({
    foreach ($j in @($script:asyncJobs)) {
        if (-not $j.Handle.IsCompleted) { continue }
        [void]$script:asyncJobs.Remove($j)
        try {
            $res = $j.Ps.EndInvoke($j.Handle)
            if ($j.OnDone) { & $j.OnDone $res }
        } catch {
            $msg = $_.Exception.Message
            if ($j.OnError) { try { & $j.OnError $msg } catch { } } else { Update-Status "ERRO em tarefa de fundo: $msg" }
        } finally {
            try { $j.Ps.Dispose() } catch { }
        }
    }
    if ($script:asyncJobs.Count -eq 0) { $script:asyncTimer.Stop() }
})

function Start-AZAsync {
    param([scriptblock]$Work, [object[]]$ArgumentList = @(), [scriptblock]$OnDone, [scriptblock]$OnError)
    $ps = [powershell]::Create()
    [void]$ps.AddScript($Work.ToString())
    foreach ($a in $ArgumentList) { [void]$ps.AddArgument($a) }
    $job = @{ Ps = $ps; Handle = $ps.BeginInvoke(); OnDone = $OnDone; OnError = $OnError }
    [void]$script:asyncJobs.Add($job)
    if (-not $script:asyncTimer.Enabled) { $script:asyncTimer.Start() }
}

function Show-LoadingOverlay {
    param([string]$Message = "Processando...")
    
    # Evita criar duplicados
    if ($script:loadingOverlay -and $script:loadingOverlay.IsHandleCreated) { return }

    $script:loadingOverlay = New-Object System.Windows.Forms.Form
    $script:loadingOverlay.FormBorderStyle = 'None'
    $script:loadingOverlay.Size = New-Object System.Drawing.Size(450, 100)
    $script:loadingOverlay.BackColor = $script:themeColors.Accent
    $script:loadingOverlay.StartPosition = 'CenterParent'
    $script:loadingOverlay.Padding = New-Object System.Windows.Forms.Padding(2)

    $container = New-Object System.Windows.Forms.Panel
    $container.Dock = 'Fill'
    $container.BackColor = $script:themeColors.FormBackground
    
    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Name = "LoadingLabel"
    $lbl.Text = $Message
    $lbl.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
    $lbl.ForeColor = $script:themeColors.Foreground
    $lbl.Dock = 'Top'
    $lbl.Height = 45
    $lbl.TextAlign = 'BottomCenter'
    
    $pb = New-Object System.Windows.Forms.ProgressBar
    $pb.Style = 'Marquee'
    $pb.MarqueeAnimationSpeed = 30
    $pb.Width = 350
    $pb.Height = 12
    $pb.Location = New-Object System.Drawing.Point(50, 65)
    $pb.ForeColor = $script:themeColors.Accent

    $container.Controls.AddRange(@($lbl, $pb))
    $script:loadingOverlay.Controls.Add($container)
    
    # Exibe o overlay vinculado ao formulario principal
    $script:loadingOverlay.Show($form)
    [System.Windows.Forms.Application]::DoEvents()
}

function Hide-LoadingOverlay {
    if ($script:loadingOverlay) {
        $script:loadingOverlay.Close()
        $script:loadingOverlay.Dispose()
        $script:loadingOverlay = $null
    }
    [System.Windows.Forms.Application]::DoEvents()
}

function Run-Task($description, $action) {
    $uiBusy = [bool]$script:isUiThread     # false dentro dos jobs (nao ha janela)
    if ($uiBusy) { Enter-AZUiBusy; $script:uiBeat.Activity = "tarefa na janela: $description" }
    try {
        Update-Status ">> Iniciando: $description..."
        try {
            # CORRECAO: Garante que a acao e executavel, limpando espacos que
            # podem ter sido adicionados durante a passagem para o processo de fundo.
            if ($action -is [string]) {
                $action = [scriptblock]::Create($action.Trim())
            }
            # Em tarefas de fundo, Update-Status emite "LOG:..." na saida. Antes tudo isso era capturado em $result e
            # PERDIDO (so apareciam "Iniciando" e "OK"). Agora as linhas LOG: seguem para o log e o resto vira o resultado.
            $result = $null
            & $action | ForEach-Object { if ($_ -is [string] -and $_.StartsWith('LOG:')) { $_ } else { $result = $_ } }
            if ($result -is [string] -and $result -eq "CANCELADO") {
                $script:taskResults[$description] = "CANCELADO"
                Update-Status "AVISO: A tarefa '$description' foi cancelada pelo usuário."
            }
            elseif ($result -is [string]) {
                $script:taskResults[$description] = $result.ToUpper()
                Update-Status "$($result.ToUpper()): $description."
            } else {
                $script:taskResults[$description] = "SUCESSO"
                Update-Status "OK: $description."
            }
        } catch {
            $script:taskResults[$description] = "FALHA"
            if ($script:uiCancelledNow) { Update-Status "Tarefa '$description' cancelada pelo usuário."; throw }   # cancelamento pedido no botao: sem o dump de erro
            $errorMessage = "ERRO em '$description': $($_.Exception.Message.Trim())"
            Update-Status $errorMessage
            
            # Este bloco garante o log maximo de detalhes para QUALQUER erro
            $errorDetails = "--- ERRO DETALHADO ---`n" + ($_ | Out-String) + "--- FIM DO ERRO ---`n"
            Update-Status $errorDetails
            throw
        }
    } finally { if ($uiBusy) { Exit-AZUiBusy; $script:uiBeat.Activity = "" } }
}

function Confirm-Action($message, $title = "Confirmação") {
    $result = [System.Windows.Forms.MessageBox]::Show($message, $title, [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Warning)
    return $result -eq [System.Windows.Forms.DialogResult]::Yes
}

function Stop-Process-AndWait {
    param([string]$processName, [int]$timeoutSeconds = 10)
    $allProcesses = Get-Process -Name $processName -ErrorAction SilentlyContinue
    if (-not $allProcesses) { return }
    Update-Status "... Tentando finalizar o(s) processo(s) '$processName'..."
    $allProcesses | Stop-Process -ErrorAction SilentlyContinue
    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    while ($stopwatch.Elapsed.TotalSeconds -lt $timeoutSeconds) {
        if (-not (Get-Process -Name $processName -ErrorAction SilentlyContinue)) {
            $stopwatch.Stop()
            Update-Status "... Processo(s) '$processName' finalizado(s)."
            return
        }
        Start-Sleep -Seconds 1
    }
    Update-Status "AVISO: '$processName' não finalizou a tempo. Forçando o encerramento..."
    Get-Process -Name $processName -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2
    if (Get-Process -Name $processName -ErrorAction SilentlyContinue) {
        Update-Status "ERRO CRÍTICO: Não foi possível finalizar '$processName' mesmo forçando."
    } else {
        Update-Status "... Processo(s) '$processName' forçado(s) a fechar com sucesso."
    }
}

