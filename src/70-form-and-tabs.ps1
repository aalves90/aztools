# --- CRIAcaO DO FORMULARiO (continuacao) ---
$form = if ('AZForm' -as [type]) { New-Object AZForm } else { New-Object System.Windows.Forms.Form }
$form.Text = 'AZTools || CDW'
$script:appVersionInfo = 'AZTools 2.2 - Build 27112026'
$script:defaultFormIcon = $form.Icon
# Tamanho: o salvo pelo usuario, ou um padrao maior (1360x820) limitado a area util da tela
$script:workArea = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$form.MinimumSize = New-Object System.Drawing.Size([math]::Min(960, $script:workArea.Width), [math]::Min(620, $script:workArea.Height))
try { $form.SetMax($script:workArea) } catch { }
$wantW = if ([int]$script:settings.WindowW -ge 600) { [int]$script:settings.WindowW } else { 1360 }
$wantH = if ([int]$script:settings.WindowH -ge 400) { [int]$script:settings.WindowH } else { 820 }
$form.Size = New-Object System.Drawing.Size([math]::Min($wantW, $script:workArea.Width), [math]::Min($wantH, $script:workArea.Height))
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = 'None'
$form.Padding = New-Object System.Windows.Forms.Padding(1)
$form.BackColor = $script:themeColors.Accent

# -- Barra de Titulo Personalizada --
$titleBar = New-Object System.Windows.Forms.Panel
$titleBar.Height = 32
$titleBar.Name = "TitleBarPanel"
$titleBar.Dock = "Top"
$titleBar.BackColor = $script:themeColors.FormBackground

$titleIcon = New-Object System.Windows.Forms.PictureBox
$titleIcon.Size = New-Object System.Drawing.Size(16, 16)
$titleIcon.Location = New-Object System.Drawing.Point(8, 8)
$titleIcon.SizeMode = 'StretchImage'

$titleLabel = New-Object System.Windows.Forms.Label
$titleLabel.Text = $form.Text
$titleLabel.Location = New-Object System.Drawing.Point(32, 8)
$titleLabel.AutoSize = $true
$titleLabel.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)

$closeButtonTitle = New-Object System.Windows.Forms.Button
$closeButtonTitle.Text = "X"
$closeButtonTitle.Size = New-Object System.Drawing.Size(45, $titleBar.Height)
$closeButtonTitle.Dock = "Right"

$maximizeButton = New-Object System.Windows.Forms.Button
$maximizeButton.Text = "[ ]"
$maximizeButton.Size = New-Object System.Drawing.Size(45, $titleBar.Height)
$maximizeButton.Dock = "Right"

$minimizeButton = New-Object System.Windows.Forms.Button
$minimizeButton.Text = "_"
$minimizeButton.Size = New-Object System.Drawing.Size(45, $titleBar.Height)
$minimizeButton.Dock = "Right"

$settingsButton = New-Object System.Windows.Forms.Button
$settingsButton.Text = [string][char]0x2699   # engrenagem
$settingsButton.Size = New-Object System.Drawing.Size(45, $titleBar.Height)
$settingsButton.Dock = "Right"
$settingsButton.Name = "SettingsButton"

$pinButton = New-Object System.Windows.Forms.Button
$pinButton.Text = ""
$pinButton.Size = New-Object System.Drawing.Size(40, $titleBar.Height)
$pinButton.Dock = "Right"
$pinButton.Name = "PinButton"

$updateButton = New-Object System.Windows.Forms.Button
$updateButton.Text = "Atualizar"; $updateButton.Size = New-Object System.Drawing.Size(86, $titleBar.Height); $updateButton.Dock = "Right"; $updateButton.Name = "UpdateButton"; $updateButton.Visible = $false

$accessButton = New-Object System.Windows.Forms.Button
$accessButton.Text = "Entrar"
$accessButton.Size = New-Object System.Drawing.Size(110, $titleBar.Height)
$accessButton.Dock = "Right"
$accessButton.Name = "AccessButton"
$toolTipAccess = New-Object System.Windows.Forms.ToolTip

@($closeButtonTitle, $maximizeButton, $minimizeButton, $settingsButton, $accessButton, $pinButton, $updateButton) | ForEach-Object {
    $_.FlatStyle = 'Flat'
    $_.ForeColor = $script:themeColors.Foreground
    $_.FlatAppearance.BorderSize = 0
    $_.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
}
$closeButtonTitle.add_Click({ $form.Close() })
$minimizeButton.add_Click({ $form.WindowState = 'Minimized' })
$maximizeButton.add_Click({ if ($form.WindowState -eq 'Normal') { $form.WindowState = 'Maximized' } else { $form.WindowState = 'Normal' } })
$titleBar.add_DoubleClick({ if ($form.WindowState -eq 'Normal') { $form.WindowState = 'Maximized' } else { $form.WindowState = 'Normal' } })
$form.add_Shown({ if ($script:settings.WindowMax) { $form.WindowState = 'Maximized' } })
# Hover dos botoes da barra de titulo: tratado em Apply-DarkTheme via FlatAppearance (sem handlers que trocam BackColor)

$settingsButton.Font = New-Object System.Drawing.Font("Segoe UI Symbol", 11)
$settingsButton.add_Click({ Show-AZConfigurator })

$accessButton.Add_Click({
    if (Test-AZIsAdmin) {
        $m = New-Object System.Windows.Forms.ContextMenuStrip
        [void]$m.Items.Add("Administração (configuração compartilhada)...", $null, { Show-AZAdmin })
        [void]$m.Items.Add("Sair (voltar ao perfil Usuário)", $null, { Invoke-AZLogout })
        $m.Show($accessButton, (New-Object System.Drawing.Point(0, $accessButton.Height)))
    } else { Invoke-AZLogin }
})
$pinButton.Add_Click({ Set-AZTopMost (-not $form.TopMost) $true })
$updateButton.Add_Click({ Invoke-AZSelfUpdate })
$toolTipAccess.SetToolTip($updateButton, "Há uma versão nova do AZTools. Clique para atualizar.")
$titleBar.Controls.AddRange(@($updateButton, $pinButton, $accessButton, $settingsButton, $minimizeButton, $maximizeButton, $closeButtonTitle, $titleIcon, $titleLabel))

Enable-FormDragging -Control $titleBar -Form $form
Enable-FormDragging -Control $titleLabel -Form $form

# --- Criacao das Abas ---
$tabControl = New-Object System.Windows.Forms.TabControl
$tabControl.Multiline = $true
# Desenho manual das abas (usado apenas no layout "Abas Laterais": texto na horizontal, cores do tema)
$tabControl.Add_DrawItem({
    param($sender, $e)
    try {
        $sel = ($e.Index -eq $sender.SelectedIndex)
        $bg = if ($sel) { $script:themeColors.Accent } else { $script:themeColors.ControlBackground }
        $fg = if ($sel) { $script:themeColors.ForegroundButton } else { $script:themeColors.Foreground }
        $bgBrush = New-Object System.Drawing.SolidBrush($bg); $fgBrush = New-Object System.Drawing.SolidBrush($fg)
        $sf = New-Object System.Drawing.StringFormat
        $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
        $sf.Trimming = [System.Drawing.StringTrimming]::EllipsisCharacter
        $e.Graphics.FillRectangle($bgBrush, $e.Bounds)
        $textX = $e.Bounds.X + 10
        $pageTag = $sender.TabPages[$e.Index].Tag
        if ($pageTag -eq "AZSep") {
            $e.Graphics.FillRectangle($bgBrush, $e.Bounds)
            $penSep = New-Object System.Drawing.Pen($script:themeColors.ControlBorder)
            $e.Graphics.DrawLine($penSep, $e.Bounds.X + 8, $e.Bounds.Y + [int]($e.Bounds.Height / 2), $e.Bounds.X + 50, $e.Bounds.Y + [int]($e.Bounds.Height / 2))
            $e.Graphics.DrawString("BETA", $sender.Font, $fgBrush, (New-Object System.Drawing.RectangleF(($e.Bounds.X + 58), $e.Bounds.Y, 100, $e.Bounds.Height)), $sf)
            $penSep.Dispose(); $bgBrush.Dispose(); $fgBrush.Dispose(); $sf.Dispose(); return
        }
        if ($script:tabGlyphs -and $e.Index -lt $script:tabGlyphs.Count) {
            $gf = New-Object System.Drawing.Font($script:tabGlyphFontName, 14, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
            $e.Graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAlias
            $e.Graphics.DrawString($script:tabGlyphs[$e.Index], $gf, $fgBrush, (New-Object System.Drawing.RectangleF(($e.Bounds.X + 8), $e.Bounds.Y, 24, $e.Bounds.Height)), $sf)
            $gf.Dispose(); $textX = $e.Bounds.X + 36
        }
        $rect = New-Object System.Drawing.RectangleF($textX, $e.Bounds.Y, ($e.Bounds.Width - ($textX - $e.Bounds.X) - 4), $e.Bounds.Height)
        $e.Graphics.DrawString($sender.TabPages[$e.Index].Text, $sender.Font, $fgBrush, $rect, $sf)
        $bgBrush.Dispose(); $fgBrush.Dispose(); $sf.Dispose()
    } catch { }
})
$homeTabPage = New-Object System.Windows.Forms.TabPage; $homeTabPage.Text = "Home"
$script:homePanel = New-Object System.Windows.Forms.FlowLayoutPanel
$script:homePanel.Dock = "Fill"; $script:homePanel.WrapContents = $true; $script:homePanel.FlowDirection = "LeftToRight"
# so rolagem vertical (a horizontal deixava a Home deslocada/cortada ao redimensionar)
$script:homePanel.AutoScroll = $false; $script:homePanel.HorizontalScroll.Enabled = $false; $script:homePanel.HorizontalScroll.Visible = $false; $script:homePanel.HorizontalScroll.Maximum = 0; $script:homePanel.AutoScroll = $true
$script:homePanel.Padding = New-Object System.Windows.Forms.Padding(10)
$homeTabPage.Controls.Add($script:homePanel)
$driversTabPage = New-Object System.Windows.Forms.TabPage; $driversTabPage.Text = "Drivers"
$script:driversTabPage = $driversTabPage
$complianceTabPage = New-Object System.Windows.Forms.TabPage; $complianceTabPage.Text = "Conformidade"
$script:complianceTabPage = $complianceTabPage
$systemTabPage = New-Object System.Windows.Forms.TabPage; $systemTabPage.Text = "Sistema e Manutenção"
$filesTabPage = New-Object System.Windows.Forms.TabPage; $filesTabPage.Text = "Limpeza de Arquivos e Registros"
$personalizationTabPage = New-Object System.Windows.Forms.TabPage; $personalizationTabPage.Text = "Personalização (Beta)"
$softwaresTabPage = New-Object System.Windows.Forms.TabPage; $softwaresTabPage.Text = "Softwares"
$debloatTabPage = New-Object System.Windows.Forms.TabPage; $debloatTabPage.Text = "Otimização e Bloatware"
$endpointSecurityTabPage = New-Object System.Windows.Forms.TabPage; $endpointSecurityTabPage.Text = "Endpoint Security"
$godModeTabPage = New-Object System.Windows.Forms.TabPage; $godModeTabPage.Text = "God Mode"
$windowsFeaturesTabPage = New-Object System.Windows.Forms.TabPage; $windowsFeaturesTabPage.Text = "Recursos do Windows (Beta)"

# Abas estaveis primeiro; as Beta ficam juntas no fim, depois de um separador (que nao pode ser selecionado)
$sepTabPage = New-Object System.Windows.Forms.TabPage; $sepTabPage.Text = "- BETA -"; $sepTabPage.Tag = "AZSep"
$tabControl.TabPages.AddRange(@($homeTabPage, $systemTabPage, $filesTabPage, $softwaresTabPage, $driversTabPage, $complianceTabPage, $debloatTabPage, $endpointSecurityTabPage, $godModeTabPage, $sepTabPage, $personalizationTabPage, $windowsFeaturesTabPage))
$tabControl.Add_Selecting({ param($s, $e) if ($e.TabPage -and $e.TabPage.Tag -eq "AZSep") { $e.Cancel = $true } })
Set-AZTabIcons

# --- Criacao e Populacao dos Controles das Abas ---

# Aba Sistema e Manutencao
$systemMaintenanceTablePanel = New-Object System.Windows.Forms.TableLayoutPanel; $systemMaintenanceTablePanel.Dock = "Fill"; $systemMaintenanceTablePanel.ColumnCount = 2; $systemMaintenanceTablePanel.RowCount = 1
$systemMaintenanceTablePanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 50))) | Out-Null
$systemMaintenanceTablePanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 50))) | Out-Null
$systemTabPage.Controls.Add($systemMaintenanceTablePanel)

#Aba de recursos do Windows
$featuresContainerPanel = New-Object System.Windows.Forms.TableLayoutPanel
$featuresContainerPanel.Dock = "Fill"
$featuresContainerPanel.ColumnCount = 1
$featuresContainerPanel.RowCount = 3 
$featuresContainerPanel.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::AutoSize))) | Out-Null
$featuresContainerPanel.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::AutoSize))) | Out-Null
$featuresContainerPanel.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::Percent, 100))) | Out-Null

$featuresInfoLabel = New-Object System.Windows.Forms.Label
$featuresInfoLabel.Text = "Nota: A instalação de recursos depende da saude do sistema. Em caso de erros, utilize as tarefas de reparo neste na aba Sistemas e Manutenção."
$featuresInfoLabel.Dock = "Top"; $featuresInfoLabel.AutoSize = $true; $featuresInfoLabel.Padding = New-Object System.Windows.Forms.Padding(5); $featuresInfoLabel.ForeColor = (Get-AZSemanticColor 'Info')
$featuresContainerPanel.Controls.Add($featuresInfoLabel, 0, 0)

# NOVA CAIXA DE PESQUISA
$featuresSearchBox = New-Object System.Windows.Forms.TextBox
$featuresSearchBox.Dock = "Fill"
$featuresSearchBox.Margin = New-Object System.Windows.Forms.Padding(5,0,5,5)
$featuresContainerPanel.Controls.Add($featuresSearchBox, 0, 1)

$windowsFeaturesListView = New-Object System.Windows.Forms.ListView; $windowsFeaturesListView.View = 'Details'; $windowsFeaturesListView.CheckBoxes = $true; $windowsFeaturesListView.FullRowSelect = $true
$windowsFeaturesListView.Name = "featuresListView" 
$windowsFeaturesListView.Add_ColumnClick({ Sort-ListView @args }) 
$windowsFeaturesListView.Columns.Add("Nome Técnico", 350) | Out-Null
$windowsFeaturesListView.Columns.Add("Status", 100) | Out-Null
$featuresMainPanelGroup = (Create-TitledControlPanel $featuresContainerPanel "Recursos Opcionais do Windows" $windowsFeaturesListView -ExtraButtonText "Analisar Recursos" -ExtraButtonAction { Check-WindowsFeaturesStatus }).Parent

$featuresContainerPanel.Controls.Add($featuresMainPanelGroup, 0, 2)

$windowsFeaturesTabPage.Controls.Add($featuresContainerPanel)

$systemCheckedListBox = Create-TitledControlPanel $systemMaintenanceTablePanel "Tarefas de Sistema e Configuração" (New-AZCheckedList)
$maintenanceCheckedListBox = Create-TitledControlPanel $systemMaintenanceTablePanel "Tarefas de Manutenção e Reparação" (New-AZCheckedList)

# Aba Personalizacao
$personalizationCheckedListBox = Create-TitledControlPanel $personalizationTabPage "Tarefas de Personalização" (New-AZCheckedList)

# Aba Otimizacao e Bloatware
$debloatTablePanel = New-Object System.Windows.Forms.TableLayoutPanel; $debloatTablePanel.Dock = "Fill"; $debloatTablePanel.ColumnCount = 2
$debloatTablePanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 50))) | Out-Null
$debloatTablePanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 50))) | Out-Null

$debloatTablePanel.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::Percent, 50))) | Out-Null

$debloatTabPage.Controls.Add($debloatTablePanel)
$debloatCheckedListBox = Create-TitledControlPanel $debloatTablePanel "Tarefas de Otimização" (New-AZCheckedList)
$bloatwarePanel = Create-ListViewManagementPanel "Gerenciar apps nativos" "Verificar Status" "Aplicar Ações"
$bloatwarePanel.Control.Name = 'bloatwareListView'
$bloatwarePanel.Control.Add_ColumnClick({ Sort-ListView @args })
$debloatTablePanel.Controls.Add($bloatwarePanel.Group, 1, 0)

# --- Aba Limpeza de Arquivos e Registros ---
$filesAndRegTablePanel = New-Object System.Windows.Forms.TableLayoutPanel; $filesAndRegTablePanel.Dock = "Fill"; $filesAndRegTablePanel.ColumnCount = 2
$filesAndRegTablePanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 65))) | Out-Null
$filesAndRegTablePanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 35))) | Out-Null
$filesTabPage.Controls.Add($filesAndRegTablePanel)

# Lado Esquerdo (Arquivos)
$filesPanel = Create-TreeViewAnalysisPanel "Limpeza de Arquivos" "Analisar Arquivos" "Limpar Selecionados"
$filesAndRegTablePanel.Controls.Add($filesPanel.Group, 0, 0)

# Lado Direito (Registro) - INICIO DA CORREcaO
$regCleanerGroup = New-Object System.Windows.Forms.GroupBox; $regCleanerGroup.Text = "Limpeza de Registro"; $regCleanerGroup.Dock = "Fill"

# ... (continua o código igual ao original ate o Endpoint Security)

$regCleanerListView = New-Object System.Windows.Forms.ListView; $regCleanerListView.Dock = "Fill"; $regCleanerListView.View = "Details"; $regCleanerListView.CheckBoxes = $true
$regCleanerListView.Name = 'registryCleanerListView' 
$regCleanerListView.Add_ColumnClick({ Sort-ListView @args }) 
Add-ListViewColumns $regCleanerListView @("(#)", "Tipo", "Registro", "Localização")

$regCleanerSummaryLabel = New-Object System.Windows.Forms.Label
$regCleanerSummaryLabel.Dock = "Bottom"
$regCleanerSummaryLabel.Text = "Total de itens selecionados: 0"
$regCleanerSummaryLabel.TextAlign = "MiddleRight"
$regCleanerSummaryLabel.Padding = New-Object System.Windows.Forms.Padding(0,0,5,5)

$regCleanerButtonPanel = New-Object System.Windows.Forms.Panel; $regCleanerButtonPanel.Height = 30; $regCleanerButtonPanel.Dock = "Bottom"

# Botoes Corrigidos com AutoSize
$analyzeRegButton = New-Object System.Windows.Forms.Button; $analyzeRegButton.Text = "Analisar"; $analyzeRegButton.Dock = "Left"
$analyzeRegButton.AutoSize = $true; $analyzeRegButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink; $analyzeRegButton.Padding = New-Object System.Windows.Forms.Padding(10,0,10,0)

$backupRegButton = New-Object System.Windows.Forms.Button; $backupRegButton.Text = "Fazer Backup"; $backupRegButton.Dock = "Left"; $backupRegButton.Enabled = $false
$backupRegButton.AutoSize = $true; $backupRegButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink; $backupRegButton.Padding = New-Object System.Windows.Forms.Padding(10,0,10,0)

$cleanRegButton = New-Object System.Windows.Forms.Button; $cleanRegButton.Text = "Limpar Selecionados"; $cleanRegButton.Dock = "Right"; $cleanRegButton.Enabled = $false
$cleanRegButton.AutoSize = $true; $cleanRegButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink; $cleanRegButton.Padding = New-Object System.Windows.Forms.Padding(10,0,10,0)

# 1. Adiciona botoes ao painel de botoes
$regCleanerButtonPanel.Controls.AddRange(@($analyzeRegButton, $backupRegButton, $cleanRegButton))

# 2. Adiciona Lista, Label e Botoes ao Grupo (GroupBox)
$regCleanerGroup.Controls.AddRange(@($regCleanerListView, $regCleanerSummaryLabel, $regCleanerButtonPanel))

# 3. Adiciona o Grupo ao Painel Principal (Lado Direito - Coluna 1)
$filesAndRegTablePanel.Controls.Add($regCleanerGroup, 1, 0)
# --- FIM DA CORREcaO ---
# Endpoint Security
# CRIA UM PAINEL DE LAYOUT PARA ABRIGAR O AVISO E A LISTA
$endpointContainerPanel = New-Object System.Windows.Forms.TableLayoutPanel
$endpointContainerPanel.Dock = "Fill"
$endpointContainerPanel.ColumnCount = 1
$endpointContainerPanel.RowCount = 2 # Duas linhas: uma para o aviso, uma para o conteudo
$endpointContainerPanel.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::AutoSize))) # A primeira linha se ajusta ao tamanho do texto
$endpointContainerPanel.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::Percent, 100))) # A segunda linha ocupa o resto do espaco
$endpointSecurityTabPage.Controls.Add($endpointContainerPanel)

# CRIA O LABEL DE AVISO
$endpointInfoLabel = New-Object System.Windows.Forms.Label
$endpointInfoLabel.Text = "Nota: A instalação requer que a página de download do agente seja aberta no navegador. Siga as instruções que aparecerão na tela.
Se não souber qual versão instalar, pergunte ao System Team"
$endpointInfoLabel.Dock = "Top"
$endpointInfoLabel.AutoSize = $true
$endpointInfoLabel.Padding = New-Object System.Windows.Forms.Padding(5)
$endpointInfoLabel.ForeColor = (Get-AZSemanticColor 'Info')
$endpointContainerPanel.Controls.Add($endpointInfoLabel) # Adiciona o label na primeira linha

$endpointSecurityCheckedListBox = Create-TitledControlPanel $endpointContainerPanel "Instalação de Agente de Segurança" (New-AZCheckedList)

# Aba Softwares
$softwaresTablePanel = New-Object System.Windows.Forms.TableLayoutPanel; $softwaresTablePanel.Dock = "Fill"; $softwaresTablePanel.ColumnCount = 2
$softwaresTablePanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 40)))
$softwaresTablePanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 60)))
$softwaresTabPage.Controls.Add($softwaresTablePanel)

$treeViewForApps = New-Object System.Windows.Forms.TreeView
$treeViewForApps.CheckBoxes = $true

$appsTreeView = Create-TitledControlPanel $softwaresTablePanel "Instalação de Aplicativos e Atalhos" $treeViewForApps

$appsTreeGroup = $appsTreeView.Parent
$appsTreeButtonPanel = $appsTreeGroup.Controls | Where-Object { $_ -is [System.Windows.Forms.Panel] }

$cleanChocoCacheButton = New-Object System.Windows.Forms.Button
$cleanChocoCacheButton.Text = "Limpar Cache Choco"
$cleanChocoCacheButton.Dock = "Left"
$cleanChocoCacheButton.AutoSize = $true
$cleanChocoCacheButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
$cleanChocoCacheButton.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0)
$cleanChocoCacheButton.BringToFront() 

$appsTreeButtonPanel.Controls.Add($cleanChocoCacheButton)

# Segunda linha de botoes: softwares e links personalizados
$customBtnPanel = New-Object System.Windows.Forms.Panel; $customBtnPanel.Height = 30; $customBtnPanel.Dock = "Bottom"
$addCustomButton = New-Object System.Windows.Forms.Button
$addCustomButton.Text = "Adicionar Software / Link..."
$addCustomButton.Dock = "Left"; $addCustomButton.AutoSize = $true
$addCustomButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
$addCustomButton.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0)
$removeCustomButton = New-Object System.Windows.Forms.Button
$removeCustomButton.Text = "Remover Personalizado"
$removeCustomButton.Dock = "Left"; $removeCustomButton.AutoSize = $true
$removeCustomButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
$removeCustomButton.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0)
$customBtnPanel.Controls.AddRange(@($removeCustomButton, $addCustomButton))
$appsTreeGroup.Controls.Add($customBtnPanel)
$addCustomButton.Add_Click({ Show-AZAddSoftware })
$removeCustomButton.Add_Click({ Remove-AZCustomSoftware })

$managementSplitContainer = New-Object System.Windows.Forms.SplitContainer; $managementSplitContainer.Dock = "Fill"; $managementSplitContainer.Orientation = "Horizontal"
$softwaresTablePanel.Controls.Add($managementSplitContainer, 1, 0)

$managementSplitContainer.Panel1.Controls.Add($chocoUpdatesGroup)
$chocoUpdatesGroup = New-Object System.Windows.Forms.GroupBox; $chocoUpdatesGroup.Text = "Aplicativos Gerenciados (Chocolatey)"; $chocoUpdatesGroup.Dock = "Fill"
$chocoUpdatesListView = New-Object System.Windows.Forms.ListView; $chocoUpdatesListView.Dock = "Fill"; $chocoUpdatesListView.View = "Details"; $chocoUpdatesListView.CheckBoxes = $true
$chocoUpdatesListView.Name = 'chocoUpdatesListView' # Atribui um nome para o estado da ordenacao
$chocoUpdatesListView.Add_ColumnClick({ Sort-ListView @args }) # Adiciona o evento de ordenacao
Add-ListViewColumns $chocoUpdatesListView @("(#)", "Nome", "Versão Atual", "Nova Versão")
$chocoUpdatesButtonPanel = New-Object System.Windows.Forms.Panel; $chocoUpdatesButtonPanel.Height = 30; $chocoUpdatesButtonPanel.Dock = "Bottom"

# Botao Scanner Choco
$scanChocoButton = New-Object System.Windows.Forms.Button
$scanChocoButton.Text = "Scanner Choco"
$scanChocoButton.Dock = "Left"
$scanChocoButton.AutoSize = $true
$scanChocoButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
$scanChocoButton.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0)

# Botao Atualizar Selecionados
$updateChocoButton = New-Object System.Windows.Forms.Button
$updateChocoButton.Text = "Atualizar Selecionados"
$updateChocoButton.Dock = "Right"
$updateChocoButton.Enabled = $false
$updateChocoButton.AutoSize = $true
$updateChocoButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
$updateChocoButton.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0)

# Botao Atualizar Todos (choco upgrade all)
$updateAllChocoButton = New-Object System.Windows.Forms.Button
$updateAllChocoButton.Text = "Atualizar Todos"
$updateAllChocoButton.Dock = "Right"
$updateAllChocoButton.Enabled = $false
$updateAllChocoButton.AutoSize = $true
$updateAllChocoButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
$updateAllChocoButton.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0)

$chocoUpdatesButtonPanel.Controls.AddRange(@($scanChocoButton, $updateAllChocoButton, $updateChocoButton))
$chocoUpdatesGroup.Controls.AddRange(@($chocoUpdatesListView, $chocoUpdatesButtonPanel))

$managementSplitContainer.Panel1.Controls.Add($chocoUpdatesGroup)
$regUpdatesGroup = New-Object System.Windows.Forms.GroupBox; $regUpdatesGroup.Text = "Todos os aplicativos instalados"; $regUpdatesGroup.Dock = "Fill"

$regSearchBox = New-Object System.Windows.Forms.TextBox
$regSearchBox.Dock = "Top" # Define que ela ficara no topo do GroupBox


$regUpdatesListView = New-Object System.Windows.Forms.ListView; $regUpdatesListView.Dock = "Fill"; $regUpdatesListView.View = "Details"; $regUpdatesListView.CheckBoxes = $true;
$regUpdatesListView.Name = 'registeredAppsListView' # Atribui um nome para o estado da ordenacao
$regUpdatesListView.Add_ColumnClick({ Sort-ListView @args }) # Adiciona o evento de ordenacao
Add-ListViewColumns $regUpdatesListView @("Origem", "(#)", "Nome", "Versão", "Desenvolvedor")
$regButtonPanel = New-Object System.Windows.Forms.Panel; $regButtonPanel.Height = 30; $regButtonPanel.Dock = "Bottom"

# Botao Scanner Registro
$scanRegButton = New-Object System.Windows.Forms.Button
$scanRegButton.Text = "Scanner Registro"
$scanRegButton.Dock = "Left"
$scanRegButton.AutoSize = $true
$scanRegButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
$scanRegButton.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0)

# Botao Pesquisar Att.
$searchForUpdateButton = New-Object System.Windows.Forms.Button
$searchForUpdateButton.Text = "Pesquisar Att."
$searchForUpdateButton.Dock = "Right"
$searchForUpdateButton.Enabled = $false
$searchForUpdateButton.AutoSize = $true
$searchForUpdateButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
$searchForUpdateButton.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0)

# Botao Desinstalar Selecionados
$uninstallRegButton = New-Object System.Windows.Forms.Button
$uninstallRegButton.Text = "Desinstalar Selecionados"
$uninstallRegButton.Dock = "Right"
$uninstallRegButton.Enabled = $false
$uninstallRegButton.AutoSize = $true
$uninstallRegButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
$uninstallRegButton.Padding = New-Object System.Windows.Forms.Padding(10, 0, 10, 0)

# A ordem aqui define quem fica mais a direita. 
# O primeiro adicionado com Dock=Right fica na extrema direita.
$regButtonPanel.Controls.AddRange(@($scanRegButton, $searchForUpdateButton, $uninstallRegButton))
$regUpdatesGroup.Controls.AddRange(@($regUpdatesListView, $regButtonPanel, $regSearchBox))
$managementSplitContainer.Panel2.Controls.Add($regUpdatesGroup)

# Aba God Mode
$godModeGroup = New-Object System.Windows.Forms.GroupBox; $godModeGroup.Text = "Atalhos do Painel de Controle (Duplo Clique para Abrir)"; $godModeGroup.Dock = "Fill"
$godModeSearchBox = New-Object System.Windows.Forms.TextBox; $godModeSearchBox.Dock = "Top"
$godModeListView = New-Object System.Windows.Forms.ListView; $godModeListView.Dock = "Fill"; $godModeListView.View = "Details"; $godModeListView.FullRowSelect = $true
$godModeListView.Name = 'godModeListView' # Atribui um nome para o estado da ordenacao
$godModeListView.Add_ColumnClick({ Sort-ListView @args }) # Adiciona o evento de ordenacao
Add-ListViewColumns $godModeListView @("Nome da Configuração", "Comando")
$godModeGroup.Controls.AddRange(@($godModeListView, $godModeSearchBox))
$godModeTabPage.Controls.Add($godModeGroup)

# --- Controles Principais (Log, Botoes, Progresso) ---
$statusGroup = New-Object System.Windows.Forms.GroupBox; $statusGroup.Text = "Log de Execução";
$statusBox = New-Object System.Windows.Forms.TextBox; $statusBox.Multiline = $true; $statusBox.Dock = "Fill"; $statusBox.ScrollBars = "Vertical"; $statusBox.Font = "Consolas, 8"; $statusBox.ReadOnly = $true; $statusGroup.Controls.Add($statusBox)
# Barra de progresso geral (percentual + tarefa atual), abaixo do log
if ('AZProgressBar' -as [type]) {
    $script:progressBar = New-Object AZProgressBar
    $script:progressBar.Dock = "Bottom"; $script:progressBar.Height = 24
    $script:progressBar.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
    $script:progressBar.Caption = "Pronto"
    $statusGroup.Controls.Add($script:progressBar)
}
# Painel "Execucoes": uma linha por execucao em andamento (varias podem rodar ao mesmo tempo; a janela fica livre)
$script:runsPanel = New-Object System.Windows.Forms.Panel
$script:runsPanel.Dock = "Top"; $script:runsPanel.Height = 0; $script:runsPanel.Visible = $false; $script:runsPanel.Name = "RunsPanel"
$script:runsList = New-Object System.Windows.Forms.ListView
$script:runsList.Dock = "Fill"; $script:runsList.View = "Details"; $script:runsList.FullRowSelect = $true; $script:runsList.HideSelection = $false; $script:runsList.MultiSelect = $false
foreach ($c in @(@('Execução', 220), @('Etapa atual', 420), @('%', 50), @('Tempo', 65), @('Estado', 80))) { [void]$script:runsList.Columns.Add($c[0], $c[1]) }
$script:runsCancelButton = New-Object System.Windows.Forms.Button
$script:runsCancelButton.Text = "Cancelar execução"; $script:runsCancelButton.Dock = "Right"; $script:runsCancelButton.Width = 140
$script:runsCancelButton.Add_Click({
    $sel = $script:runsList.SelectedItems | Select-Object -First 1
    if (-not $sel) { Update-Status "Selecione uma execução na lista para cancelar."; return }
    $run = $script:runs | Where-Object { $_.Id -eq $sel.Tag } | Select-Object -First 1
    if (-not $run -or $run.Done) { return }
    if (-not (Confirm-Action "Cancelar a execução '$($run.Title)'?`n`nA tarefa em andamento é interrompida (um programa externo já iniciado, como um instalador, pode terminar sozinho).")) { return }
    Stop-AZRun $run
    $run.Done = $true; $run.DoneAt = Get-Date; $run.Failed = $true; $run.Sw.Stop(); $run.StageText = "Cancelada pelo usuário"; $run.StateText = "Cancelada"
    Update-Status "Execução '$($run.Title)' cancelada pelo usuário."
    if (-not (Test-AZRunsActive)) { Set-AZProgress 100 "Concluído com falhas" $true; $script:uiBeat.Activity = "" }
    Update-AZRunsUi
})
$script:runsPanel.Controls.Add($script:runsList); $script:runsPanel.Controls.Add($script:runsCancelButton)
$statusGroup.Controls.Add($script:runsPanel)

$mainButtonPanel = New-Object System.Windows.Forms.Panel; $mainButtonPanel.Height = 40; $mainButtonPanel.Dock = "Bottom"

# Botoes Esquerda (Executar) - AutoSize e Padding maior para destaque
$runCurrentTabButton = New-Object System.Windows.Forms.Button; $runCurrentTabButton.Text = "Executar Aba Atual"; $runCurrentTabButton.Dock = "Left"
$runCurrentTabButton.AutoSize = $true; $runCurrentTabButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink; $runCurrentTabButton.Padding = New-Object System.Windows.Forms.Padding(15,0,15,0)

$runAllButton = New-Object System.Windows.Forms.Button; $runAllButton.Text = "Executar Tudo"; $runAllButton.Dock = "Left"
$runAllButton.AutoSize = $true; $runAllButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink; $runAllButton.Padding = New-Object System.Windows.Forms.Padding(15,0,15,0)

$copyLogButton = New-Object System.Windows.Forms.Button; $copyLogButton.Text = "Copiar Log"; $copyLogButton.Dock = "Right"
$copyLogButton.AutoSize = $true; $copyLogButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink; $copyLogButton.Padding = New-Object System.Windows.Forms.Padding(10,0,10,0)
$copyLogButton.Add_Click({
    if (-not [string]::IsNullOrWhiteSpace($statusBox.Text)) {
        try { [System.Windows.Forms.Clipboard]::SetText($statusBox.Text); Update-Status "INFO: Log copiado para a área de transferência." } catch { Update-Status "ERRO ao copiar: $($_.Exception.Message)" }
    } else { [System.Windows.Forms.MessageBox]::Show("O log esta vazio.", "Aviso", "OK", "Warning") }
})

# Botoes Direita (Fechar/Log)
$clearLogButton = New-Object System.Windows.Forms.Button; $clearLogButton.Text = "Limpar Log"; $clearLogButton.Dock = "Right"
$clearLogButton.AutoSize = $true; $clearLogButton.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink; $clearLogButton.Padding = New-Object System.Windows.Forms.Padding(10,0,10,0)

$closeButtonMain = New-Object System.Windows.Forms.Button; $closeButtonMain.Text = "Fechar"; $closeButtonMain.Dock = "Right"
$closeButtonMain.AutoSize = $true; $closeButtonMain.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink; $closeButtonMain.Padding = New-Object System.Windows.Forms.Padding(10,0,10,0)

# O restante do codigo do timer/label permanece igual...
$shutdownLabel = New-Object System.Windows.Forms.Label
$shutdownLabel.Name = 'shutdownLabel' # Damos um nome para encontra-lo depois
$shutdownLabel.Text = "15:00"
$shutdownLabel.Dock = "Right"
$shutdownLabel.Width = 60
$shutdownLabel.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
$shutdownLabel.TextAlign = "MiddleCenter"

# Adicionamos o contador ao painel
$mainButtonPanel.Controls.Add($shutdownLabel)

$mainButtonPanel.Controls.AddRange(@($runAllButton, $runCurrentTabButton, $copyLogButton, $clearLogButton, $closeButtonMain))
$stopOnFailCheckBox = New-Object System.Windows.Forms.CheckBox
$stopOnFailCheckBox.Text = "Parar na primeira falha"
$stopOnFailCheckBox.Dock = "Right"
$stopOnFailCheckBox.Width = 180
$stopOnFailCheckBox.Padding = New-Object System.Windows.Forms.Padding(0, 5, 0, 0)
$mainButtonPanel.Controls.Add($stopOnFailCheckBox)

$mainAreaPanel = New-Object System.Windows.Forms.Panel; $mainAreaPanel.Dock = "Fill"
$tabControl.Dock = "Top"; $tabControl.Height = 400 
$statusGroup.Dock = "Fill"
$mainAreaPanel.Controls.AddRange(@($statusGroup, $tabControl))
$form.Controls.AddRange(@($mainAreaPanel, $titleBar, $mainButtonPanel))

$script:controlsToToggle = @($tabControl, $runAllButton, $runCurrentTabButton, $copyLogButton, $scanChocoButton, $updateChocoButton, $scanRegButton, $searchForUpdateButton, $uninstallRegButton, $clearLogButton, $analyzeRegButton, $backupRegButton, $windowsFeaturesListView, $cleanRegButton)
