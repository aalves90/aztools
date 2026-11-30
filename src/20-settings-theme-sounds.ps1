# ===================================================================================
# CONFIGURADOR: configuracoes persistentes (tema, cores, logo, favicon, inicio com o
# Windows e sons). Arquivo: %APPDATA%\AZTools\settings.json
# ===================================================================================
$script:settingsDir  = Join-Path $env:APPDATA "AZTools"
$script:settingsFile = Join-Path $script:settingsDir "settings.json"
$script:startupTaskName = "AZTools"
$script:startupDir      = Join-Path $env:ProgramData "AZTools"

$script:themePresets = [ordered]@{
    "Roxo (Padrão)"   = @{ FormBackground = "#2D2D30"; ControlBackground = "#3E3E42"; ControlBorder = "#555555"; Foreground = "#F1F1F1"; Accent = "#6D00EF" }
    "Azul Escuro"     = @{ FormBackground = "#1B2430"; ControlBackground = "#273244"; ControlBorder = "#3D4B63"; Foreground = "#EAF0F8"; Accent = "#1E6FD9" }
    "Verde Escuro"    = @{ FormBackground = "#1E2A24"; ControlBackground = "#2B3B33"; ControlBorder = "#46594F"; Foreground = "#ECF5EF"; Accent = "#1F9D55" }
    "Vermelho Escuro" = @{ FormBackground = "#2B1F21"; ControlBackground = "#3D2C2F"; ControlBorder = "#5C4246"; Foreground = "#F7EDEE"; Accent = "#C62839" }
    "Claro"           = @{ FormBackground = "#F3F3F3"; ControlBackground = "#FFFFFF"; ControlBorder = "#BDBDBD"; Foreground = "#1F1F1F"; Accent = "#0067C0" }
    "Alto Contraste"  = @{ FormBackground = "#000000"; ControlBackground = "#111111"; ControlBorder = "#FFFFFF"; Foreground = "#FFFFFF"; Accent = "#FFD600" }
}

function Get-AZDefaultSettings {
    $d = $script:themePresets["Roxo (Padrão)"]
    return @{
        Theme = "Roxo (Padrão)"
        FormBackground = $d.FormBackground; ControlBackground = $d.ControlBackground; ControlBorder = $d.ControlBorder
        Foreground = $d.Foreground; Accent = $d.Accent
        LogoPath = ""; FaviconPath = ""
        StartWithWindows = $false
        SoundsEnabled = $true
        SoundOpen = "None"; SoundStart = "System:Asterisk"; SoundSuccess = "System:Asterisk"; SoundError = "System:Hand"
        Layout = "Clássico"
        AutoAnalyze = $false
        RepoPath = ""
        AlwaysOnTop = $true
        WindowW = 0; WindowH = 0; WindowMax = $false           # tamanho da janela lembrado entre aberturas (0 = padrao)
        # Compartilhamento via git (editaveis em Configuracoes > Repositorio Git)
        SharedBaseUrl = ""                                     # vazio = usa o endereco de atualizacao padrao
        GitRemoteUrl = "git@github.com:aalves90/aztools.git"
        GitBranch = "main"
        GitSshKeyPath = ""                                     # so o CAMINHO do arquivo da chave; nunca o conteudo
        GitAuthorName = ""
        GitAuthorEmail = ""
        ActionTemplates = @()                                  # templates de acao do usuario (aba Home)
        HomeIcons = @{}                                        # icone (emoji) escolhido por item da Home ("tpl|Nome" / "quick|Titulo")
        HomeHidden = @()                                       # itens da Home que o usuario escondeu ("tpl|Nome" / "quick|Titulo")
        ComplianceLists = @()                                  # checklists de conformidade do usuario (aba Conformidade)
        ComplianceActive = ""                                  # checklist selecionado
        CustomApps = @()
    }
}

# Modelos de layout disponiveis (nome -> descricao exibida no Configurador)
$script:layoutModels = [ordered]@{
    "Clássico"                 = "Abas no topo e log de execução embaixo (layout original)."
    "Log Lateral"              = "Abas ocupam a área principal e o log fica em uma coluna a direita."
    "Log Compacto"             = "Abas ocupam quase toda a janela; o log vira uma faixa baixa embaixo."
    "Abas Laterais"            = "Menu de abas na lateral esquerda, com o log em faixa embaixo."
}

function ConvertTo-AZPlain([string]$s) {
    # texto sem acentos e em minusculas: compara nomes de itens/temas/layouts independente de acentuacao
    if ($null -eq $s) { return "" }
    return ([regex]::Replace($s.Normalize([System.Text.NormalizationForm]::FormD), '\p{M}', '')).ToLowerInvariant()
}

function Load-AZSettings {
    $s = Get-AZDefaultSettings
    try {
        if (Test-Path -LiteralPath $script:settingsFile) {
            $json = Get-Content -LiteralPath $script:settingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
            foreach ($k in @($s.Keys)) {
                if ($null -ne $json.PSObject.Properties[$k]) { $s[$k] = $json.$k }
            }
        }
    } catch {
        Write-Host "AVISO: não foi possível ler settings.json: $($_.Exception.Message)" -ForegroundColor Yellow
        # Arquivo corrompido: guarda uma copia para diagnostico e segue com os padroes
        try { Copy-Item -LiteralPath $script:settingsFile -Destination "$($script:settingsFile).corrompido" -Force -ErrorAction SilentlyContinue } catch {}
    }
    # Normaliza CustomApps (JSON -> lista de hashtables validadas)
    $normalized = New-Object System.Collections.Generic.List[object]
    foreach ($ca in @($s.CustomApps)) {
        if ($null -eq $ca) { continue }
        $h = @{}
        foreach ($p in $ca.PSObject.Properties) { $h[$p.Name] = $p.Value }
        if ($h.Name -and $h.Kind -in @('choco', 'url', 'web')) { $normalized.Add($h) }
    }
    $s.CustomApps = $normalized.ToArray()
    # Normaliza ActionTemplates (JSON -> lista de hashtables validadas)
    $tpls = New-Object System.Collections.Generic.List[object]
    foreach ($t in @($s.ActionTemplates)) {
        if ($null -eq $t) { continue }
        $h = @{}; foreach ($p in $t.PSObject.Properties) { $h[$p.Name] = $p.Value }
        $nm = ("$($h.Name)" -replace '[\x00-\x1F]', '').Trim()
        $tk = @(@($h.Tasks) | Where-Object { "$_" -match '^[a-z]+\|.{1,200}$' } | ForEach-Object { "$_" } | Select-Object -First 80)
        if ($nm.Length -ge 2 -and $nm.Length -le 40 -and $tk.Count -gt 0) {
            $ic = "$($h.Icon)"; if ($ic.Length -gt 8 -or $ic -match '[\x00-\x1F]') { $ic = '' }
            $tpls.Add(@{ Name = $nm; Description = (("$($h.Description)" -replace '[\x00-\x1F]', '').Trim()); Icon = $ic; Tasks = $tk })
        }
    }
    $s.ActionTemplates = $tpls.ToArray()
    # Normaliza checklists de conformidade (JSON -> hashtables validadas)
    $cl = New-Object System.Collections.Generic.List[object]
    foreach ($l in @($s.ComplianceLists)) {
        if ($null -eq $l) { continue }
        $nm = ("$($l.Name)" -replace '[\x00-\x1F]', '').Trim()
        if ($nm.Length -lt 2 -or $nm.Length -gt 40) { continue }
        $ids = @(@($l.Items) | Where-Object { "$_" -match '^(app|sys):[a-z0-9]+$' } | ForEach-Object { "$_" })
        $cus = @(@($l.Custom) | Where-Object { $_ -and "$($_.Name)" } | Select-Object -First 100 | ForEach-Object { @{ Name = "$($_.Name)"; Match = "$($_.Match)"; MinVersion = "$($_.MinVersion)"; Choco = "$($_.Choco)" } })
        $cl.Add(@{ Name = $nm; Items = $ids; Custom = $cus })
    }
    $s.ComplianceLists = $cl.ToArray()
    $hi = @{}
    $rawIcons = $s.HomeIcons
    $pairs = if ($rawIcons -is [System.Collections.IDictionary]) { $rawIcons.Keys | ForEach-Object { @{ N = "$_"; V = $rawIcons[$_] } } } elseif ($rawIcons) { $rawIcons.PSObject.Properties | ForEach-Object { @{ N = $_.Name; V = $_.Value } } } else { @() }
    foreach ($pr in $pairs) { $v = "$($pr.V)"; if ($pr.N -match '^(tpl|quick)\|.{1,60}$' -and $v.Length -ge 1 -and $v.Length -le 8 -and $v -notmatch '[\x00-\x1F]') { $hi[$pr.N] = $v } }
    $s.HomeIcons = $hi
    $s.HomeHidden = @(@($s.HomeHidden) | Where-Object { "$_" -match '^(tpl|quick)\|.{1,60}$' } | ForEach-Object { "$_" } | Select-Object -First 200)
    # nomes salvos antes da revisao de portugues (sem acento) continuam valendo
    foreach ($pair in @(@('Layout', $script:layoutModels), @('Theme', $script:themePresets))) {
        $cur = "$($s[$pair[0]])"
        if ($cur -and -not $pair[1].Contains($cur)) { foreach ($k in $pair[1].Keys) { if ((ConvertTo-AZPlain $k) -eq (ConvertTo-AZPlain $cur)) { $s[$pair[0]] = $k; break } } }
    }
    if (-not $script:layoutModels.Contains("$($s.Layout)")) { $s.Layout = "Clássico" }
    # Valida cores (hex #RRGGBB); valor invalido volta ao padrao
    $def = Get-AZDefaultSettings
    foreach ($c in 'FormBackground','ControlBackground','ControlBorder','Foreground','Accent') {
        if ("$($s[$c])" -notmatch '^#[0-9A-Fa-f]{6}$') { $s[$c] = $def[$c] }
    }
    $script:settings = $s
}

function Save-AZSettings {
    try {
        if (-not (Test-Path -LiteralPath $script:settingsDir)) { New-Item -Path $script:settingsDir -ItemType Directory -Force | Out-Null }
        $json = ([pscustomobject]$script:settings) | ConvertTo-Json -Depth 6
        # Escrita atomica: grava em arquivo temporario e troca, evitando settings.json truncado se o processo for interrompido
        $tmp = "$($script:settingsFile).tmp"
        [System.IO.File]::WriteAllText($tmp, $json, (New-Object System.Text.UTF8Encoding($false)))
        if (Test-Path -LiteralPath $script:settingsFile) {
            $bak = "$($script:settingsFile).bak"
            [System.IO.File]::Replace($tmp, $script:settingsFile, $bak)   # backup nao pode ser $null (vira caminho vazio e falha)
            Remove-Item -LiteralPath $bak -Force -ErrorAction SilentlyContinue
        } else { [System.IO.File]::Move($tmp, $script:settingsFile) }
        return $true
    } catch {
        Update-Status "ERRO ao salvar configurações: $($_.Exception.Message)"
        return $false
    }
}

function Get-ContrastTextColor([System.Drawing.Color]$bg) {
    $lum = (0.299 * $bg.R + 0.587 * $bg.G + 0.114 * $bg.B)
    if ($lum -gt 150) { return [System.Drawing.Color]::Black } else { return [System.Drawing.Color]::White }
}

function Test-AZLightTheme {
    $bg = $script:themeColors.ControlBackground
    return ((0.299 * $bg.R + 0.587 * $bg.G + 0.114 * $bg.B) -gt 150)
}

function Get-AZSemanticColor([string]$Kind) {
    # Cores de status que continuam legiveis em temas claros E escuros.
    # (LightGreen/Khaki/Salmon/White sobre fundo claro simplesmente somem.)
    $light = Test-AZLightTheme
    switch ($Kind) {
        'Ok'    { if ($light) { return [System.Drawing.Color]::FromArgb(20, 120, 50) }  else { return [System.Drawing.Color]::LightGreen } }
        'Warn'  { if ($light) { return [System.Drawing.Color]::FromArgb(190, 90, 0) }   else { return [System.Drawing.Color]::Orange } }
        'Bad'   { if ($light) { return [System.Drawing.Color]::FromArgb(176, 32, 32) }  else { return [System.Drawing.Color]::Salmon } }
        'Info'  { if ($light) { return [System.Drawing.Color]::FromArgb(120, 90, 0) }   else { return [System.Drawing.Color]::Khaki } }
        'Muted' { if ($light) { return [System.Drawing.Color]::FromArgb(100, 100, 100) } else { return [System.Drawing.Color]::DarkGray } }
        default { return $script:themeColors.Foreground }
    }
}

function Set-AZThemeColorsFromSettings {
    $conv = [System.Drawing.ColorTranslator]
    $script:themeColors.FormBackground    = $conv::FromHtml($script:settings.FormBackground)
    $script:themeColors.ControlBackground = $conv::FromHtml($script:settings.ControlBackground)
    $script:themeColors.ControlBorder     = $conv::FromHtml($script:settings.ControlBorder)
    $script:themeColors.Foreground        = $conv::FromHtml($script:settings.Foreground)
    $script:themeColors.Accent            = $conv::FromHtml($script:settings.Accent)
    $script:themeColors.ForegroundButton  = Get-ContrastTextColor $script:themeColors.Accent
}

function Import-AZImage([string]$SourcePath, [string]$Kind) {
    # Copia o arquivo escolhido para a pasta de configuracoes e retorna o caminho da copia.
    if (-not (Test-Path -LiteralPath $SourcePath)) { throw "Arquivo não encontrado: $SourcePath" }
    $ext = [System.IO.Path]::GetExtension($SourcePath).ToLower()
    if ($ext -notin @('.png', '.jpg', '.jpeg', '.bmp', '.gif', '.ico')) { throw "Formato não suportado ($ext). Use PNG, JPG, BMP, GIF ou ICO." }
    if ((Get-Item -LiteralPath $SourcePath).Length -gt 5MB) { throw "Arquivo muito grande (máximo 5 MB)." }
    # Valida que o arquivo e realmente uma imagem
    if ($ext -eq '.ico') { $t = New-Object System.Drawing.Icon($SourcePath); $t.Dispose() }
    else { $img = [System.Drawing.Image]::FromFile($SourcePath); $img.Dispose() }
    if (-not (Test-Path -LiteralPath $script:settingsDir)) { New-Item -Path $script:settingsDir -ItemType Directory -Force | Out-Null }
    $dest = Join-Path $script:settingsDir ("$Kind$ext")
    Get-ChildItem -LiteralPath $script:settingsDir -Filter "$Kind.*" -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
    Copy-Item -LiteralPath $SourcePath -Destination $dest -Force
    return $dest
}

function Get-AZImageFromFile([string]$Path) {
    # Le o arquivo para a memoria (nao deixa o arquivo bloqueado)
    $bytes = [System.IO.File]::ReadAllBytes($Path)
    $ms = New-Object System.IO.MemoryStream(, $bytes)
    return [System.Drawing.Image]::FromStream($ms)
}

function Set-AZLogo {
    # Logo da barra de titulo: personalizada (arquivo) ou padrao (URL)
    try {
        if ($script:settings.LogoPath -and (Test-Path -LiteralPath $script:settings.LogoPath)) {
            $ext = [System.IO.Path]::GetExtension($script:settings.LogoPath).ToLower()
            if ($ext -eq '.ico') { $titleIcon.Image = (New-Object System.Drawing.Icon($script:settings.LogoPath, 32, 32)).ToBitmap() }
            else { $titleIcon.Image = Get-AZImageFromFile $script:settings.LogoPath }
            return
        }
        # Logo padrao: usa copia em cache (abertura instantanea). Sem cache, baixa em SEGUNDO PLANO
        # (antes o download sincrono, sem timeout, travava a abertura da janela em rede lenta).
        $cache = Join-Path $script:settingsDir "logo-default.img"
        if (Test-Path -LiteralPath $cache) {
            $titleIcon.Image = Get-AZImageFromFile $cache
            return
        }
        Start-AZAsync -ArgumentList @($script:config.LogoUrl, $cache, $script:settingsDir) -Work {
            param($url, $cachePath, $dir)
            try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}
            $req = [System.Net.HttpWebRequest]::Create($url)
            $req.UserAgent = "Mozilla/5.0"; $req.Timeout = 8000; $req.ReadWriteTimeout = 8000
            $resp = $req.GetResponse()
            try {
                $ms = New-Object System.IO.MemoryStream
                $resp.GetResponseStream().CopyTo($ms)
                if ($ms.Length -gt 0 -and $ms.Length -lt 2MB) {
                    if (-not (Test-Path -LiteralPath $dir)) { New-Item -Path $dir -ItemType Directory -Force | Out-Null }
                    [System.IO.File]::WriteAllBytes($cachePath, $ms.ToArray())
                    return $cachePath
                }
            } finally { $resp.Close() }
        } -OnDone {
            param($r)
            try { if ($r -and $r.Count -gt 0 -and (Test-Path -LiteralPath "$($r[0])")) { $titleIcon.Image = Get-AZImageFromFile "$($r[0])" } } catch { }
        } -OnError { param($m) }
    } catch { }  # falha no logo e aceitavel
}

function Set-AZFavicon {
    # Icone da janela / barra de tarefas
    try {
        if ($script:settings.FaviconPath -and (Test-Path -LiteralPath $script:settings.FaviconPath)) {
            $ext = [System.IO.Path]::GetExtension($script:settings.FaviconPath).ToLower()
            if ($ext -eq '.ico') { $form.Icon = New-Object System.Drawing.Icon($script:settings.FaviconPath) }
            else {
                $bmp = New-Object System.Drawing.Bitmap((Get-AZImageFromFile $script:settings.FaviconPath), 32, 32)
                $form.Icon = [System.Drawing.Icon]::FromHandle($bmp.GetHicon())
            }
        } elseif ($script:defaultFormIcon) {
            $form.Icon = $script:defaultFormIcon
        }
    } catch { Update-Status "AVISO: não foi possível aplicar o favicon: $($_.Exception.Message)" }
}

# --- Fixar janela na frente (TopMost) ou tratar como janela normal ---
function Update-AZPinButton {
    if (-not $pinButton) { return }
    if ($null -eq $script:hasMdl2) {
        $script:hasMdl2 = [bool]((New-Object System.Drawing.Text.InstalledFontCollection).Families | Where-Object { $_.Name -eq 'Segoe MDL2 Assets' })
    }
    $on = [bool]$form.TopMost
    if ($script:hasMdl2) {
        $pinButton.Font = New-Object System.Drawing.Font("Segoe MDL2 Assets", 11)
        $pinButton.Text = if ($on) { [string][char]0xE718 } else { [string][char]0xE77A }   # Pin / UnPin
        $pinButton.Width = 40
    } else {
        $pinButton.Font = New-Object System.Drawing.Font("Segoe UI", 8, [System.Drawing.FontStyle]::Bold)
        $pinButton.Text = if ($on) { "Fixa" } else { "Livre" }
        $pinButton.Width = 48
    }
    $toolTipAccess.SetToolTip($pinButton, $(if ($on) { "Janela FIXA na frente das outras. Clique para tratar como janela normal." } else { "Janela normal. Clique para fixar na frente das outras." }))
}

function Set-AZTopMost([bool]$On, [bool]$Save = $true) {
    $form.TopMost = $On
    $script:settings.AlwaysOnTop = $On
    Update-AZPinButton
    if ($Save) { [void](Save-AZSettings) }
    Update-Status $(if ($On) { "Janela fixada na frente das outras." } else { "Janela tratada como normal (pode ficar atrás de outras)." })
}

# --- Icones das abas (glifos Segoe MDL2 Assets desenhados em bitmaps; sem arquivos externos) ---
function Set-AZTabIcons {
    if (-not $tabControl -or $tabControl.TabPages.Count -eq 0) { return }
    try {
        $fonts = (New-Object System.Drawing.Text.InstalledFontCollection).Families | ForEach-Object { $_.Name }
        $useMdl2 = $fonts -contains 'Segoe MDL2 Assets'
        $fontName = if ($useMdl2) { 'Segoe MDL2 Assets' } else { 'Segoe UI Symbol' }
        # Ordem = ordem das abas. (MDL2 / alternativa Unicode caso a fonte nao exista)
        $mdl2 = @(0xE80F, 0xE713, 0xE74D, 0xE71D, 0xE772, 0xE73E, 0xE945, 0xEA18, 0xE734, 0xE712, 0xE771, 0xE8FD)
        $uni  = @(0x2302, 0x2699, 0x2702, 0x25A3, 0x2328, 0x2714, 0x26A1, 0x26E8, 0x2605, 0x22EE, 0x270E, 0x2630)
        $codes = if ($useMdl2) { $mdl2 } else { $uni }
        $script:tabGlyphs = @($codes | ForEach-Object { [string][char]$_ })
        $script:tabGlyphFontName = $fontName

        # No modo normal o cabecalho da aba e desenhado pelo Windows (fundo claro): usa o destaque, escurecido se for claro demais
        $c = $script:themeColors.Accent
        if ((0.299 * $c.R + 0.587 * $c.G + 0.114 * $c.B) -gt 170) { $c = [System.Windows.Forms.ControlPaint]::Dark($c) }
        $il = New-Object System.Windows.Forms.ImageList
        $il.ColorDepth = [System.Windows.Forms.ColorDepth]::Depth32Bit
        $il.ImageSize = New-Object System.Drawing.Size(20, 20)
        $font = New-Object System.Drawing.Font($fontName, 12, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
        $brush = New-Object System.Drawing.SolidBrush($c)
        $sf = New-Object System.Drawing.StringFormat
        $sf.Alignment = [System.Drawing.StringAlignment]::Center; $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
        foreach ($g in $script:tabGlyphs) {
            $bmp = New-Object System.Drawing.Bitmap(20, 20, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
            $gfx = [System.Drawing.Graphics]::FromImage($bmp)
            $gfx.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAlias
            $gfx.DrawString($g, $font, $brush, (New-Object System.Drawing.RectangleF(0, 0, 20, 20)), $sf)
            $gfx.Dispose()
            [void]$il.Images.Add($bmp)
        }
        $font.Dispose(); $brush.Dispose(); $sf.Dispose()
        $old = $tabControl.ImageList
        $tabControl.ImageList = $il
        for ($i = 0; $i -lt $tabControl.TabPages.Count -and $i -lt $il.Images.Count; $i++) { $tabControl.TabPages[$i].ImageIndex = $(if ($tabControl.TabPages[$i].Tag -eq "AZSep") { -1 } else { $i }) }
        if ($old) { $old.Dispose() }
    } catch { Write-Host "AVISO: ícones das abas indisponíveis: $($_.Exception.Message)" -ForegroundColor Yellow }
}

function Apply-AZTheme {
    # Reaplica o tema a interface inteira, ao vivo
    Set-AZThemeColorsFromSettings
    $form.SuspendLayout()
    try { Apply-DarkTheme -Control $form } finally { $form.ResumeLayout($true) }
    Set-AZTabIcons
    Set-AZTreeRunIcons
    try { Build-AZHome } catch { }   # recolore os icones da Home
    try { if ($script:drvInstalled.Count -gt 0) { Update-AZDriversList } } catch { }
    # Cores de status (instalado/atualizacao) dependem do tema: reaplica nas listas ja carregadas
    try {
        $warn = Get-AZSemanticColor 'Warn'
        foreach ($it in $chocoUpdatesListView.Items) { $it.ForeColor = $warn }
        if ($script:softwaresTabHasBeenAnalyzed) { Populate-AppsTreeView }
    } catch { }
    try { Set-FormTitleBarColor -Form $form -TitleBarBackgroundColor $script:themeColors.Accent -TitleBarTextColor $script:themeColors.ForegroundButton } catch {}
    $form.Refresh()
}

function Apply-AZLayout {
    # Aplica o modelo de layout escolhido (reposiciona abas e log) sem recriar controles
    if (-not $form -or -not $tabControl -or -not $statusGroup -or -not $mainAreaPanel) { return }
    $name = "$($script:settings.Layout)"
    $form.SuspendLayout(); $mainAreaPanel.SuspendLayout()
    try {
        # Estado base (Classico)
        $tabControl.Alignment = 'Top'
        $tabControl.SizeMode = 'Normal'
        $tabControl.DrawMode = 'Normal'
        $tabControl.ItemSize = New-Object System.Drawing.Size(0, 0)
        switch ($name) {
            "Log Lateral" {
                $tabControl.Dock = 'Fill'
                $statusGroup.Dock = 'Right'; $statusGroup.Width = 380
                $mainAreaPanel.Controls.SetChildIndex($tabControl, 0)   # controle Fill precisa ser o ultimo a ser encaixado
            }
            "Log Compacto" {
                $tabControl.Dock = 'Fill'
                $statusGroup.Dock = 'Bottom'; $statusGroup.Height = 130
                $mainAreaPanel.Controls.SetChildIndex($tabControl, 0)
            }
            "Abas Laterais" {
                $tabControl.Alignment = 'Left'
                $tabControl.SizeMode = 'Fixed'
                $tabControl.ItemSize = New-Object System.Drawing.Size(42, 190)
                $tabControl.DrawMode = 'OwnerDrawFixed'
                $tabControl.Dock = 'Fill'
                $statusGroup.Dock = 'Bottom'; $statusGroup.Height = 150
                $mainAreaPanel.Controls.SetChildIndex($tabControl, 0)
            }
            default {
                # Classico: abas ocupam o espaco todo (antes: altura fixa de 400 px, que cortava a Home em tela cheia) e o log fica embaixo
                $tabControl.Dock = 'Fill'
                $statusGroup.Dock = 'Bottom'; $statusGroup.Height = 230
                $mainAreaPanel.Controls.SetChildIndex($tabControl, 0)
            }
        }
    } finally {
        $mainAreaPanel.ResumeLayout($true); $form.ResumeLayout($true)
    }
    $tabControl.Invalidate()
}

# --- Sons de execucao ---
function Play-AZSound([string]$EventName, [string]$SpecOverride = "", [switch]$Force) {
    # EventName: Open | Start | Success | Error. -SpecOverride/-Force: usados pelo botao "Testar" do configurador
    try {
        if (-not $Force -and (-not $script:settings -or -not $script:settings.SoundsEnabled)) { return }
        $spec = if ($SpecOverride) { $SpecOverride } else { "$($script:settings["Sound$EventName"])" }
        if ([string]::IsNullOrWhiteSpace($spec) -or $spec -eq "None") { return }
        if ($spec.StartsWith("System:")) {
            # Toca o WAV direto de Windows\Media (nao depende do esquema de sons do usuario, que muitas vezes esta mudo/igual para todos os eventos)
            $kind = $spec.Substring(7)
            $wavName = switch ($kind) {
                "Asterisk"    { "Windows Notify System Generic.wav" }
                "Beep"        { "Windows Ding.wav" }
                "Exclamation" { "Windows Exclamation.wav" }
                "Hand"        { "Windows Critical Stop.wav" }
                "Question"    { "Windows Notify.wav" }
                default       { "" }
            }
            $wavPath = if ($wavName) { Join-Path $env:windir "Media\$wavName" } else { "" }
            if ($wavPath -and (Test-Path -LiteralPath $wavPath)) {
                $script:soundPlayer = New-Object System.Media.SoundPlayer($wavPath)
                $script:soundPlayer.Play()
            } else {
                switch ($kind) {
                    "Asterisk"    { [System.Media.SystemSounds]::Asterisk.Play() }
                    "Beep"        { [System.Media.SystemSounds]::Beep.Play() }
                    "Exclamation" { [System.Media.SystemSounds]::Exclamation.Play() }
                    "Hand"        { [System.Media.SystemSounds]::Hand.Play() }
                    "Question"    { [System.Media.SystemSounds]::Question.Play() }
                }
            }
        } elseif ($spec.StartsWith("File:")) {
            $f = $spec.Substring(5)
            if ((Test-Path -LiteralPath $f) -and [System.IO.Path]::GetExtension($f).ToLower() -eq ".wav") {
                $script:soundPlayer = New-Object System.Media.SoundPlayer($f)
                $script:soundPlayer.Play()   # assincrono: nao trava a interface
            }
        }
    } catch { }
}

# --- Iniciar junto com o Windows (Tarefa Agendada com privilegios elevados) ---
function Test-AZStartupEnabled {
    try { return [bool](Get-ScheduledTask -TaskName $script:startupTaskName -ErrorAction SilentlyContinue) } catch { return $false }
}

function Set-AZStartup([bool]$Enable) {
    if (-not $Enable) {
        if (Test-AZStartupEnabled) { Unregister-ScheduledTask -TaskName $script:startupTaskName -Confirm:$false -ErrorAction Stop }
        return
    }
    # Pasta protegida (so SYSTEM e Administradores): guarda a copia local e o stub de inicializacao
    if (-not (Test-Path -LiteralPath $script:startupDir)) { New-Item -Path $script:startupDir -ItemType Directory -Force | Out-Null }
    & icacls.exe $script:startupDir /inheritance:r /grant:r "*S-1-5-18:(OI)(CI)F" "*S-1-5-32-544:(OI)(CI)F" | Out-Null

    $localCopy = Join-Path $script:startupDir "AZTools-main.ps1"
    if ($PSCommandPath -and (Test-Path -LiteralPath $PSCommandPath)) { Copy-Item -LiteralPath $PSCommandPath -Destination $localCopy -Force }

    # Stub: baixa a versao mais recente e confere o SHA256; se offline/invalido, usa a copia local
    $stub = @'
# AZTools - stub de inicializacao (gerado pelo AZTools)
$base  = '__BASE__'
$local = '__LOCAL__'
$ProgressPreference = 'SilentlyContinue'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}
$run = $local
$dir = Join-Path $env:ProgramData ('AZTools\run\' + [guid]::NewGuid().ToString('N'))
try {
    New-Item -Path $dir -ItemType Directory -Force | Out-Null
    & icacls.exe $dir /inheritance:r /grant:r '*S-1-5-18:(OI)(CI)F' '*S-1-5-32-544:(OI)(CI)F' | Out-Null
    $f = Join-Path $dir 'AZTools-main.ps1'
    Invoke-WebRequest -Uri "$base/AZTools-main.ps1?v=$(Get-Random)" -OutFile $f -UseBasicParsing
    Invoke-WebRequest -Uri "$base/AZTools-main.ps1.sha256?v=$(Get-Random)" -OutFile "$f.sha256" -UseBasicParsing
    $exp = ((Get-Content -LiteralPath "$f.sha256" -Raw) -split '\s+')[0].Trim().ToLower()
    if ($exp -match '^[0-9a-f]{64}$' -and $exp -eq (Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash.ToLower()) { $run = $f }
} catch {}
if (Test-Path -LiteralPath $run) {
    Start-Process powershell.exe -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -File "' + $run + '"') -Wait
}
if (Test-Path -LiteralPath $dir) { Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue }
'@
    $stub = $stub.Replace('__BASE__', $script:config.UpdateBaseUrl).Replace('__LOCAL__', $localCopy)
    $stubPath = Join-Path $script:startupDir "startup.ps1"
    [System.IO.File]::WriteAllText($stubPath, $stub, (New-Object System.Text.UTF8Encoding($true)))

    $user = "$env:USERDOMAIN\$env:USERNAME"
    $action    = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-WindowStyle Hidden -NoProfile -ExecutionPolicy Bypass -File `"$stubPath`""
    $trigger   = New-ScheduledTaskTrigger -AtLogOn -User $user
    $trigger.Delay = "PT30S"
    $principal = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Highest
    $settings  = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero)
    Register-ScheduledTask -TaskName $script:startupTaskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Description "Inicia o AZTools (AZCorp Tech) ao entrar no Windows" -Force | Out-Null
}

Load-AZSettings
Set-AZThemeColorsFromSettings

$script:logQueue = New-Object System.Collections.Concurrent.ConcurrentQueue[string]
$script:logJob = $null
$script:stopLogJob = $false
$script:taskResults = [ordered]@{}
$script:rebootRequired = $false
$script:hostname = [System.Net.Dns]::GetHostName()
$script:foundCaches = @{}
$script:isUpdatingChecks = $false
$script:dismRepairSuggested = $false
$script:cleanupTabHasBeenAnalyzed = $false   # Para a aba de Limpeza
$script:softwaresTabHasBeenAnalyzed = $false # Para a aba de Softwares
$script:debloatTabHasBeenAnalyzed = $false   # Para a aba de Bloatware
$script:initialScanTimer = New-Object System.Windows.Forms.Timer

$script:executionJob = $null
$script:loadingOverlay = $null
$script:progressTimer = New-Object System.Windows.Forms.Timer
$script:progressTimer.Interval = 250 # Verifica o progresso 4 vezes por segundo

# Cache para a lista de aplicativos instalados, para evitar re-scans desnecessarios
$script:cachedInstalledApps = $null

# NOVO: Cache para a lista de Recursos do Windows
$script:cachedWindowsFeatures = $null

# Variavel para armazenar o estado da ordenacao das tabelas
$script:listViewSortState = @{}

# --- Configuracao do Log ---
# O log fica em %LOCALAPPDATA%\AZTools\Logs (a pasta do script pode ser temporaria e apagada pelo launcher).
# Escrita direta e em-processo (StreamWriter com AutoFlush): o antigo Start-Job nao recebia as mensagens
# (a fila era serializada para outro processo) e custava um powershell.exe a mais. Falha de log nao encerra o app.
$script:logWriter = $null
$logDir  = Join-Path $env:LOCALAPPDATA "AZTools\Logs"
$logFile = Join-Path $logDir "AZTools-Install-Log_$($script:hostname).txt"
try {
    if (-not (Test-Path -LiteralPath $logDir)) { New-Item -Path $logDir -ItemType Directory -Force | Out-Null }
    # Rotacao simples: acima de 2 MB guarda uma copia .old e recomeca
    if ((Test-Path -LiteralPath $logFile) -and ((Get-Item -LiteralPath $logFile).Length -gt 2MB)) {
        Move-Item -LiteralPath $logFile -Destination "$logFile.old" -Force -ErrorAction SilentlyContinue
    }
    $fs = New-Object System.IO.FileStream($logFile, [System.IO.FileMode]::Append, [System.IO.FileAccess]::Write, [System.IO.FileShare]::ReadWrite)
    $script:logWriter = New-Object System.IO.StreamWriter($fs, (New-Object System.Text.UTF8Encoding($false)))
    $script:logWriter.AutoFlush = $true
    $script:logWriter.WriteLine("--- Log de Execução AZTools - $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') ---")
} catch {
    Write-Host "AVISO: log em arquivo desativado ($($_.Exception.Message))." -ForegroundColor Yellow
    $script:logWriter = $null
}


