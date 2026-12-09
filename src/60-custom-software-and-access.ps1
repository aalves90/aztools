# ===================================================================================
# SOFTWARES PERSONALIZADOS: pacote Chocolatey, instalador por URL e atalho web
# (salvos em settings.json > CustomApps; aparecem na arvore e rodam como os demais)
# ===================================================================================
function ConvertTo-PSLiteral([string]$s) { return "'" + ("$s" -replace "'", "''") + "'" }

function Merge-AZCustomApps {
    # Recria os itens personalizados (do usuario) e compartilhados (do repositorio) dentro de $script:config
    $cfg = $script:config
    foreach ($k in @('RecommendedApps', 'OptionalApps', 'RemoteAccessApps', 'WebShortcuts')) {
        $cfg[$k] = @(@($cfg[$k]) | Where-Object { -not $_.Custom })
    }
    $names = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($k in @('RecommendedApps', 'OptionalApps', 'RemoteAccessApps')) { foreach ($a in @($cfg[$k])) { [void]$names.Add("A|$($a.Name)") } }
    foreach ($a in @($cfg.WebShortcuts)) { [void]$names.Add("W|$($a.Name)") }
    $sharedList = @((Get-AZEffectiveShared).SharedApps | ForEach-Object { @{ Item = $_; Shared = $true } })
    $personalList = @($script:settings.CustomApps | ForEach-Object { @{ Item = $_; Shared = $false } })
    foreach ($w in @($sharedList) + @($personalList)) {
        $ca = $w.Item
        if ($null -eq $ca) { continue }
        $isWeb = ($ca.Kind -eq 'web')
        $dupKey = $(if ($isWeb) { "W|$($ca.Name)" } else { "A|$($ca.Name)" })
        if (-not $names.Add($dupKey)) { continue }   # nome ja usado (padrao, compartilhado ou pessoal): ignora o repetido
        if ($isWeb) {
            $cfg.WebShortcuts += @{ Name = "$($ca.Name)"; Url = "$($ca.Url)"; Custom = $true; Shared = $w.Shared }
        } else {
            $entry = @{ Name = "$($ca.Name)"; ChocoPackage = "$($ca.ChocoPackage)"; Executable = "$($ca.Executable)"; Kind = "$($ca.Kind)"
                        Url = "$($ca.Url)"; SilentArgs = "$($ca.SilentArgs)"; Sha256 = "$($ca.Sha256)"; Custom = $true; Shared = $w.Shared }
            $key = switch ("$($ca.Category)") { 'Recommended' { 'RecommendedApps' } 'Remote' { 'RemoteAccessApps' } default { 'OptionalApps' } }
            $cfg[$key] += $entry
        }
    }
}
function Build-AppTasks {
    # (Re)constroi as tarefas de instalacao/atalho a partir de $script:config.
    # Valores de usuario entram no scriptblock como literais escapados (sem injecao de codigo).
    $script:appTasks = [ordered]@{ "Instalar OneDrive" = { Install-OneDrive } }
    $script:shortcutTasks = [ordered]@{ }
    $defs = @($script:config.RecommendedApps) + @($script:config.OptionalApps) + @($script:config.RemoteAccessApps)
    foreach ($app in $defs) {
        $taskName = "$($app.Name)"
        if ($script:appTasks.Contains($taskName)) { continue }
        if ($app.ChocoPackage -eq "softphone-interno") {
            $action = { Install-Softphone }
        } elseif ($app.Kind -eq 'url') {
            $action = [scriptblock]::Create("Install-CustomUrlApp -Name $(ConvertTo-PSLiteral $app.Name) -Url $(ConvertTo-PSLiteral $app.Url) -SilentArgs $(ConvertTo-PSLiteral $app.SilentArgs) -Sha256 $(ConvertTo-PSLiteral $app.Sha256) -Executable $(ConvertTo-PSLiteral $app.Executable)")
        } else {
            $exe = if ([string]::IsNullOrEmpty($app.Executable)) { "" } else { "$($app.Executable)" }
            $action = [scriptblock]::Create("Install-App -appInfo @{Name=$(ConvertTo-PSLiteral $app.Name); ChocoPackage=$(ConvertTo-PSLiteral $app.ChocoPackage); Executable=$(ConvertTo-PSLiteral $exe)}")
        }
        $script:appTasks.Add($taskName, $action)
    }
    foreach ($sc in @($script:config.WebShortcuts)) {
        $taskName = "Criar Atalho: $($sc.Name)"
        if ($script:shortcutTasks.Contains($taskName)) { continue }
        $script:shortcutTasks.Add($taskName, [scriptblock]::Create("Create-SingleWebShortcut -ShortcutName $(ConvertTo-PSLiteral $sc.Name)"))
    }
}

function Initialize-AZSoftwareData {
    # Usa os dados do cache (instantaneo) e so consulta de novo se estiverem velhos; os botoes de scan sempre atualizam.
    $resetFlag = { $script:softwaresTabHasBeenAnalyzed = $false }   # falhou: tenta de novo ao reabrir a aba
    $apps = Get-AZCache 'installedApps'
    if ($apps -and $apps.AgeMinutes -lt 360 -and @($apps.Data).Count -gt 0) {
        Set-InstalledAppsData @(@($apps.Data) | ForEach-Object { [pscustomobject]@{ Name = "$($_.Name)"; Version = "$($_.Version)"; Publisher = "$($_.Publisher)"; UninstallString = "$($_.UninstallString)"; Origin = "$($_.Origin)" } })
        Update-Status "Softwares instalados: dados do cache de $(Format-AZCacheTime $apps.Time) (use 'Escanear' para atualizar)."
    } else { Update-RegisteredAppsListAsync -OnDone { Populate-AppsTreeView } -OnError $resetFlag }
    $ch = Get-AZCache 'choco'
    if ($ch -and $ch.AgeMinutes -lt 120 -and $ch.Data) {
        $map = @{}; if ($ch.Data.Installed) { foreach ($p in $ch.Data.Installed.PSObject.Properties) { $map[$p.Name] = "$($p.Value)" } }
        $out = @(@($ch.Data.Outdated) | Where-Object { $_ } | ForEach-Object { [pscustomobject]@{ Name = "$($_.Name)"; Current = "$($_.Current)"; Available = "$($_.Available)" } })
        Set-ChocoScanResult $map $out
        Update-Status "Chocolatey: dados do cache de $(Format-AZCacheTime $ch.Time) (use 'Scanner' para atualizar)."
    } else { Scan-OutdatedChocoAppsAsync -OnDone { Populate-AppsTreeView } -OnError $resetFlag }
    Populate-AppsTreeView
}

function Refresh-AZSoftwareList {
    Save-AZDraft
    Merge-AZCustomApps
    Build-AppTasks
    Populate-AppsTreeView
}

function Install-CustomUrlApp {
    # Instalador (.exe/.msi) baixado de uma URL https, com SHA256 opcional e instalacao silenciosa.
    param([string]$Name, [string]$Url, [string]$SilentArgs = "", [string]$Sha256 = "", [string]$Executable = "")
    $uri = $null
    if (-not [System.Uri]::TryCreate($Url, [System.UriKind]::Absolute, [ref]$uri) -or $uri.Scheme -ne 'https') { throw "URL inválida (somente https): $Url" }
    $fileName = [System.IO.Path]::GetFileName($uri.AbsolutePath)
    if ($fileName -notmatch '^[\w\-. ()]+\.(exe|msi)$') { throw "A URL deve apontar diretamente para um arquivo .exe ou .msi." }
    Test-NetConnectionSafe
    $dir = Join-Path $env:TEMP ("AZTools_" + [guid]::NewGuid().ToString("N"))
    New-Item -Path $dir -ItemType Directory -Force | Out-Null
    $wc = $null
    try {
        $installer = Join-Path $dir $fileName
        Update-Status "--> Baixando $Name..."
        $wc = New-Object System.Net.WebClient
        $wc.Headers.Add("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64)")
        $wc.DownloadFile($Url, $installer)
        if ($Sha256) {
            $actual = (Get-FileHash -LiteralPath $installer -Algorithm SHA256).Hash.ToLower()
            if ($actual -ne $Sha256.ToLower()) { throw "SHA256 do instalador não confere (esperado $Sha256, obtido $actual). Instalação cancelada." }
            Update-Status "--> Integridade verificada (SHA256 OK)."
        } else {
            Update-Status "AVISO: nenhum SHA256 informado; a integridade do instalador não foi verificada."
        }
        Update-Status "--> Instalando $Name (silencioso)..."
        if ($fileName -like '*.msi') {
            $p = Start-Process -FilePath "msiexec.exe" -ArgumentList "/i `"$installer`" /qn /norestart $SilentArgs" -Wait -PassThru
        } elseif ($SilentArgs) {
            $p = Start-Process -FilePath $installer -ArgumentList $SilentArgs -Wait -PassThru
        } else {
            Update-Status "AVISO: sem argumentos silenciosos; o instalador pode exibir a interface."
            $p = Start-Process -FilePath $installer -Wait -PassThru
        }
        if ($p.ExitCode -in @(1641, 3010)) { $script:rebootRequired = $true }
        elseif ($p.ExitCode -ne 0) { throw "O instalador de '$Name' retornou o código $($p.ExitCode)." }
        Update-Status "--> $Name instalado."
        if ($Executable) {
            $exePath = Find-ExecutablePath -ExecutableName $Executable | Select-Object -First 1
            if ($exePath) { Start-Process -FilePath $exePath }
        }
    } finally {
        if ($wc) { $wc.Dispose() }
        Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue
    }
}

function New-AZUiLabel($text, $x, $y, $w = 150) { $l = New-Object System.Windows.Forms.Label; $l.Text = $text; $l.Location = New-Object System.Drawing.Point($x, $y); $l.Size = New-Object System.Drawing.Size($w, 22); $l.TextAlign = "MiddleLeft"; return $l }
function New-AZUiButton($text, $x, $y, $w = 90) { $b = New-Object System.Windows.Forms.Button; $b.Text = $text; $b.Location = New-Object System.Drawing.Point($x, $y); $b.Size = New-Object System.Drawing.Size($w, 26); return $b }

function Show-AZAddSoftware {
    param([switch]$ForceShared)
    if ($ForceShared -and -not (Test-AZIsAdmin)) { return }
    if (-not (Test-AZCanEditPersonal)) { [System.Windows.Forms.MessageBox]::Show($form, "O administrador desativou a inclusão de itens pessoais. Peca a um administrador para compartilhar o item.", "Adicionar", "OK", "Information") | Out-Null; return }
    $ui = @{}
    $script:addUi = $ui
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = "Adicionar Software / Link"
    $dlg.Size = New-Object System.Drawing.Size(580, 520)
    $dlg.StartPosition = "CenterParent"; $dlg.FormBorderStyle = "FixedDialog"
    $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false; $dlg.TopMost = $true
    $ui.Dialog = $dlg

    $dlg.Controls.Add((New-AZUiLabel "Tipo:" 15 15 110))
    $ui.Kind = New-Object System.Windows.Forms.ComboBox; $ui.Kind.DropDownStyle = "DropDownList"; $ui.Kind.Location = New-Object System.Drawing.Point(130, 15); $ui.Kind.Width = 410
    foreach ($i in @("Pacote Chocolatey", "Instalador por URL (.exe/.msi)", "Atalho Web (link)")) { [void]$ui.Kind.Items.Add($i) }
    $dlg.Controls.Add($ui.Kind)

    $dlg.Controls.Add((New-AZUiLabel "Nome:" 15 50 110))
    $ui.Name = New-Object System.Windows.Forms.TextBox; $ui.Name.Location = New-Object System.Drawing.Point(130, 50); $ui.Name.Width = 410; $ui.Name.MaxLength = 60
    $dlg.Controls.Add($ui.Name)

    $ui.CatLabel = New-AZUiLabel "Categoria:" 15 85 110
    $ui.Cat = New-Object System.Windows.Forms.ComboBox; $ui.Cat.DropDownStyle = "DropDownList"; $ui.Cat.Location = New-Object System.Drawing.Point(130, 85); $ui.Cat.Width = 410
    foreach ($i in @("Aplicativos Recomendados", "Aplicativos Opcionais", "Acessos Remotos")) { [void]$ui.Cat.Items.Add($i) }
    $dlg.Controls.AddRange(@($ui.CatLabel, $ui.Cat))

    # --- Painel Chocolatey ---
    $pChoco = New-Object System.Windows.Forms.Panel; $pChoco.Location = New-Object System.Drawing.Point(0, 120); $pChoco.Size = New-Object System.Drawing.Size(565, 190)
    $pChoco.Controls.Add((New-AZUiLabel "ID do pacote:" 15 5 110))
    $ui.ChocoId = New-Object System.Windows.Forms.TextBox; $ui.ChocoId.Location = New-Object System.Drawing.Point(130, 5); $ui.ChocoId.Width = 300; $ui.ChocoId.MaxLength = 100
    $btnSearch = New-AZUiButton "Buscar..." 440 3 100
    $ui.Results = New-Object System.Windows.Forms.ListBox; $ui.Results.Location = New-Object System.Drawing.Point(130, 38); $ui.Results.Size = New-Object System.Drawing.Size(410, 110)
    $pChoco.Controls.Add((New-AZUiLabel "Resultados:" 15 38 110))
    $lblHint = New-AZUiLabel "Digite o nome (ou parte) e clique em Buscar; selecione um resultado para preencher o ID." 130 152 410
    $lblHint.Height = 34; $lblHint.TextAlign = "TopLeft"
    $pChoco.Controls.AddRange(@($ui.ChocoId, $btnSearch, $ui.Results, $lblHint))

    # --- Painel URL ---
    $pUrl = New-Object System.Windows.Forms.Panel; $pUrl.Location = New-Object System.Drawing.Point(0, 120); $pUrl.Size = New-Object System.Drawing.Size(565, 190)
    $pUrl.Controls.Add((New-AZUiLabel "URL (https):" 15 5 110))
    $ui.Url = New-Object System.Windows.Forms.TextBox; $ui.Url.Location = New-Object System.Drawing.Point(130, 5); $ui.Url.Width = 410
    $pUrl.Controls.Add((New-AZUiLabel "Args silenciosos:" 15 40 110))
    $ui.Args = New-Object System.Windows.Forms.TextBox; $ui.Args.Location = New-Object System.Drawing.Point(130, 40); $ui.Args.Width = 410
    $pUrl.Controls.Add((New-AZUiLabel "SHA256 (opcional):" 15 75 115))
    $ui.Sha = New-Object System.Windows.Forms.TextBox; $ui.Sha.Location = New-Object System.Drawing.Point(130, 75); $ui.Sha.Width = 410; $ui.Sha.MaxLength = 64
    $lblUrlHint = New-AZUiLabel "A URL deve apontar direto para um .exe ou .msi. Ex. de args: /S, /silent, /VERYSILENT. Para .msi, /qn e adicionado automaticamente. Informar o SHA256 é recomendado." 130 108 410
    $lblUrlHint.Height = 60; $lblUrlHint.TextAlign = "TopLeft"
    $pUrl.Controls.AddRange(@($ui.Url, $ui.Args, $ui.Sha, $lblUrlHint))

    # --- Painel Web ---
    $pWeb = New-Object System.Windows.Forms.Panel; $pWeb.Location = New-Object System.Drawing.Point(0, 120); $pWeb.Size = New-Object System.Drawing.Size(565, 190)
    $pWeb.Controls.Add((New-AZUiLabel "Link (http/https):" 15 5 115))
    $ui.WebUrl = New-Object System.Windows.Forms.TextBox; $ui.WebUrl.Location = New-Object System.Drawing.Point(130, 5); $ui.WebUrl.Width = 410
    $lblWebHint = New-AZUiLabel "Cria um atalho na Área de Trabalho que abre o link no Microsoft Edge como aplicativo." 130 38 410
    $lblWebHint.Height = 40; $lblWebHint.TextAlign = "TopLeft"
    $pWeb.Controls.AddRange(@($ui.WebUrl, $lblWebHint))
    $ui.PChoco = $pChoco; $ui.PUrl = $pUrl; $ui.PWeb = $pWeb
    $dlg.Controls.AddRange(@($pChoco, $pUrl, $pWeb))

    $ui.ExeLabel = New-AZUiLabel "Executável (opcional):" 15 318 125
    $ui.Exe = New-Object System.Windows.Forms.TextBox; $ui.Exe.Location = New-Object System.Drawing.Point(145, 318); $ui.Exe.Width = 395; $ui.Exe.MaxLength = 100
    $ui.ExeHint = New-AZUiLabel "Se informado (ex.: app.exe), o programa e aberto após a instalação." 145 346 395
    $dlg.Controls.AddRange(@($ui.ExeLabel, $ui.Exe, $ui.ExeHint))
    $ui.Shared = New-Object System.Windows.Forms.CheckBox; $ui.Shared.Text = "Compartilhar com TODOS os usuários (só vale após Publicar no repositório)"; $ui.Shared.Location = New-Object System.Drawing.Point(15, 404); $ui.Shared.Width = 530
    $ui.Shared.Visible = (Test-AZIsAdmin); $ui.Shared.Checked = [bool]$ForceShared; if ($ForceShared) { $ui.Shared.Enabled = $false }
    $dlg.Controls.Add($ui.Shared)

    $ui.Kind.Add_SelectedIndexChanged({
        $k = "$($script:addUi.Kind.SelectedItem)"
        $script:addUi.PChoco.Visible = ($k -eq "Pacote Chocolatey")
        $script:addUi.PUrl.Visible   = ($k -like "Instalador*")
        $script:addUi.PWeb.Visible   = ($k -like "Atalho*")
        $isApp = -not ($k -like "Atalho*")
        foreach ($c in @($script:addUi.Cat, $script:addUi.CatLabel, $script:addUi.Exe, $script:addUi.ExeLabel, $script:addUi.ExeHint)) { $c.Visible = $isApp }
    })
    $btnSearch.Add_Click({
        $term = $script:addUi.Name.Text.Trim(); if ($term.Length -lt 2) { $term = $script:addUi.ChocoId.Text.Trim() }
        $script:addUi.Results.Items.Clear()
        $script:addUi.Dialog.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
        try {
            foreach ($r in @(Search-ChocoPackages -Term $term)) { [void]$script:addUi.Results.Items.Add("$($r.Id)  |  v$($r.Version)") }
            if ($script:addUi.Results.Items.Count -eq 0) { [void]$script:addUi.Results.Items.Add("(nenhum resultado)") }
        } catch { [System.Windows.Forms.MessageBox]::Show($script:addUi.Dialog, $_.Exception.Message, "Busca no Chocolatey", "OK", "Warning") | Out-Null }
        finally { $script:addUi.Dialog.Cursor = [System.Windows.Forms.Cursors]::Default }
    })
    $ui.Results.Add_SelectedIndexChanged({
        $sel = "$($script:addUi.Results.SelectedItem)"
        if ($sel -and $sel -notlike '(nenhum*') {
            $id = ($sel -split '\s+\|\s+')[0].Trim()
            $script:addUi.ChocoId.Text = $id
            if (-not $script:addUi.Name.Text.Trim()) { $script:addUi.Name.Text = $id }
        }
    })

    $btnAdd = New-AZUiButton "Adicionar" 330 440 100
    $btnCancel = New-AZUiButton "Cancelar" 440 440 100
    $btnCancel.Add_Click({ $script:addUi.Dialog.Close() })
    $btnAdd.Add_Click({
        $u = $script:addUi
        try {
            $kindText = "$($u.Kind.SelectedItem)"
            $kind = if ($kindText -eq "Pacote Chocolatey") { 'choco' } elseif ($kindText -like "Instalador*") { 'url' } else { 'web' }
            $name = ($u.Name.Text -replace '[\x00-\x1F]', '').Trim()
            if ($name.Length -lt 2) { throw "Informe um nome (mínimo 2 caracteres)." }

            # Nome unico entre apps (ou entre atalhos)
            $existing = if ($kind -eq 'web') { @($script:config.WebShortcuts | ForEach-Object { $_.Name }) }
                        else { @(@($script:config.RecommendedApps) + @($script:config.OptionalApps) + @($script:config.RemoteAccessApps) | ForEach-Object { $_.Name }) }
            if ($existing -contains $name) { throw "Já existe um item chamado '$name'. Escolha outro nome." }

            $entry = @{ Kind = $kind; Name = $name }
            if ($kind -eq 'web') {
                $uri = $null
                $link = $u.WebUrl.Text.Trim()
                if (-not [System.Uri]::TryCreate($link, [System.UriKind]::Absolute, [ref]$uri) -or $uri.Scheme -notin @('http', 'https')) { throw "Link invalido. Use http:// ou https://." }
                $entry.Url = $link
            } else {
                $entry.Category = switch ("$($u.Cat.SelectedItem)") { 'Aplicativos Recomendados' { 'Recommended' } 'Acessos Remotos' { 'Remote' } default { 'Optional' } }
                $exe = $u.Exe.Text.Trim()
                if ($exe -and $exe -notmatch '^[\w\-. ()+]+\.exe$') { throw "Executável inválido (use apenas o nome do arquivo, ex.: app.exe)." }
                $entry.Executable = $exe
                if ($kind -eq 'choco') {
                    $id = $u.ChocoId.Text.Trim()
                    if ($id -notmatch '^[A-Za-z0-9][A-Za-z0-9._\-]{0,99}$') { throw "ID de pacote Chocolatey inválido." }
                    $entry.ChocoPackage = $id
                } else {
                    $uri = $null
                    $link = $u.Url.Text.Trim()
                    if (-not [System.Uri]::TryCreate($link, [System.UriKind]::Absolute, [ref]$uri) -or $uri.Scheme -ne 'https') { throw "URL invalida. O instalador deve usar https://." }
                    if ([System.IO.Path]::GetFileName($uri.AbsolutePath) -notmatch '^[\w\-. ()]+\.(exe|msi)$') { throw "A URL deve apontar direto para um arquivo .exe ou .msi." }
                    $sha = $u.Sha.Text.Trim()
                    if ($sha -and $sha -notmatch '^[0-9A-Fa-f]{64}$') { throw "SHA256 inválido (64 caracteres hexadecimais)." }
                    $entry.Url = $link; $entry.SilentArgs = $u.Args.Text.Trim(); $entry.Sha256 = $sha
                }
            }
            if ($u.Shared.Checked -and (Test-AZIsAdmin)) {
                $norm = ConvertTo-AZSharedEntry $entry
                if (-not $norm) { throw "Item inválido para compartilhar. Instaladores por URL exigem SHA256 (64 caracteres hexadecimais)." }
                $d = Get-AZDraft; $d.SharedApps = @(@($d.SharedApps) + $norm)
                Refresh-AZSoftwareList
                Update-Status "Item COMPARTILHADO adicionado: $name ($kind) - pendente de publicação (menu Admin > Administração > Publicar)."
            } else {
                if (-not (Test-AZCanEditPersonal)) { throw "O administrador desativou a inclusão de itens pessoais." }
                $previousCustom = $script:settings.CustomApps
                $script:settings.CustomApps = @(@($script:settings.CustomApps) + $entry)
                if (-not (Save-AZSettings)) { $script:settings.CustomApps = $previousCustom; throw "Não foi possível salvar as configurações." }
                Refresh-AZSoftwareList
                Update-Status "Item personalizado adicionado: $name ($kind)."
            }
            $u.Dialog.Close()
        } catch {
            [System.Windows.Forms.MessageBox]::Show($u.Dialog, $_.Exception.Message, "Adicionar", "OK", "Warning") | Out-Null
        }
    })
    $dlg.Controls.AddRange(@($btnAdd, $btnCancel))

    $ui.Kind.SelectedIndex = 0; $ui.Cat.SelectedIndex = 1
    Apply-DarkTheme -Control $dlg
    [void]$dlg.ShowDialog($form)
    $dlg.Dispose()
}

function Remove-AZCustomSoftware {
    $node = $appsTreeView.SelectedNode
    if (-not $node -or -not $node.Tag) { [System.Windows.Forms.MessageBox]::Show("Selecione na arvore um item personalizado para remover.", "Remover", "OK", "Information") | Out-Null; return }
    $name = ([string]$node.Tag) -replace '^Criar Atalho: ', ''
    if (-not (Test-AZCanEditPersonal)) { [System.Windows.Forms.MessageBox]::Show("O administrador desativou a remoção de itens pessoais.", "Remover", "OK", "Information") | Out-Null; return }
    $shared = @((Get-AZEffectiveShared).SharedApps | Where-Object { $_.Name -eq $name }) | Select-Object -First 1
    if ($shared) {
        if (-not (Test-AZIsAdmin)) { [System.Windows.Forms.MessageBox]::Show("'$name' e um item compartilhado: somente administradores podem remove-lo.", "Remover", "OK", "Information") | Out-Null; return }
        if (-not (Confirm-Action "Remover '$name' dos itens COMPARTILHADOS (vale para todos após publicar)?`n(Isto não desinstala o programa.)")) { return }
        $d = Get-AZDraft; $d.SharedApps = @(@($d.SharedApps) | Where-Object { $_.Name -ne $name })
        Refresh-AZSoftwareList; Update-Status "Item compartilhado removido: $name (pendente de publicação)."
        return
    }
    $target = @($script:settings.CustomApps | Where-Object { $_.Name -eq $name }) | Select-Object -First 1
    if (-not $target) { [System.Windows.Forms.MessageBox]::Show("'$name' não é um item personalizado (itens padrão não podem ser removidos).", "Remover", "OK", "Information") | Out-Null; return }
    if (-not (Confirm-Action "Remover '$name' da lista de softwares personalizados?`n(Isto não desinstala o programa.)")) { return }
    $previousCustom = $script:settings.CustomApps
    $script:settings.CustomApps = @(@($script:settings.CustomApps) | Where-Object { $_.Name -ne $name })
    if (Save-AZSettings) { Refresh-AZSoftwareList; Update-Status "Item personalizado removido: $name." }
    else { $script:settings.CustomApps = $previousCustom }
}

# ===================================================================================
# ACESSO (login / perfis) E CONFIGURACAO COMPARTILHADA VIA GITHUB
#   Perfis: Usuario (padrao, sem login) e Admin.
#   Arquivo compartilhado no repositorio: shared-config.json (+ .sha256), com:
#     Policy (regras), Admins (usuario + hash PBKDF2 da senha) e SharedApps (softwares/links de todos).
#   Todos baixam o arquivo ao abrir (hash SHA256 conferido; sem rede usa o ultimo cache).
#   O Admin edita localmente e usa "Publicar" (grava os arquivos na pasta do repositorio e, se
#   confirmar, faz git add/commit/push). Quem controla a escrita de verdade e o acesso ao repositorio.
# ===================================================================================
$script:session = @{ Role = 'Usuário'; User = '' }
$script:sharedConfig = $null     # configuracao efetiva (repositorio ou cache)
$script:sharedDraft  = $null     # alteracoes do admin ainda NAO publicadas
$script:sharedCacheFile = Join-Path $script:settingsDir "shared-config.cache.json"
$script:loginFails = 0
$script:loginLockUntil = [datetime]::MinValue

function New-AZSharedConfig {
    return @{ SchemaVersion = 1; UpdatedAt = ""; UpdatedBy = ""; Policy = @{ AllowUserCustomApps = $true }; Admins = @(); SharedApps = @() }
}

function Copy-AZHashtable($o) {
    $h = @{}
    if ($null -eq $o) { return $h }
    if ($o -is [System.Collections.IDictionary]) { foreach ($k in $o.Keys) { $h["$k"] = $o[$k] } }
    else { foreach ($p in $o.PSObject.Properties) { $h[$p.Name] = $p.Value } }
    return $h
}

function ConvertTo-AZSharedEntry($o) {
    # Valida e normaliza um item vindo do repositorio (dado nao confiavel). Retorna $null se invalido.
    if ($null -eq $o) { return $null }
    $h = Copy-AZHashtable $o
    $name = ("$($h.Name)" -replace '[\x00-\x1F]', '').Trim()
    if ($name.Length -lt 2 -or $name.Length -gt 60) { return $null }
    $kind = "$($h.Kind)"
    if ($kind -notin @('choco', 'url', 'web')) { return $null }
    $e = @{ Kind = $kind; Name = $name }
    $uri = $null
    if ($kind -eq 'web') {
        $link = "$($h.Url)".Trim()
        if (-not [System.Uri]::TryCreate($link, [System.UriKind]::Absolute, [ref]$uri) -or $uri.Scheme -notin @('http', 'https')) { return $null }
        $e.Url = $link
        return $e
    }
    $e.Category = switch ("$($h.Category)") { 'Recommended' { 'Recommended' } 'Remote' { 'Remote' } default { 'Optional' } }
    $exe = "$($h.Executable)".Trim()
    if ($exe -and $exe -notmatch '^[\w\-. ()+]+\.exe$') { return $null }
    $e.Executable = $exe
    if ($kind -eq 'choco') {
        $id = "$($h.ChocoPackage)".Trim()
        if ($id -notmatch '^[A-Za-z0-9][A-Za-z0-9._\-]{0,99}$') { return $null }
        $e.ChocoPackage = $id
    } else {
        $link = "$($h.Url)".Trim()
        if (-not [System.Uri]::TryCreate($link, [System.UriKind]::Absolute, [ref]$uri) -or $uri.Scheme -ne 'https') { return $null }
        if ([System.IO.Path]::GetFileName($uri.AbsolutePath) -notmatch '^[\w\-. ()]+\.(exe|msi)$') { return $null }
        # Item compartilhado por URL EXIGE SHA256 (executa em todas as maquinas)
        $sha = "$($h.Sha256)".Trim()
        if ($sha -notmatch '^[0-9A-Fa-f]{64}$') { return $null }
        $sa = "$($h.SilentArgs)" -replace '[\x00-\x1F]', ''
        if ($sa.Length -gt 200) { return $null }
        $e.Url = $link; $e.Sha256 = $sha; $e.SilentArgs = $sa.Trim()
    }
    return $e
}

function ConvertFrom-AZSharedJson([string]$text) {
    # Retorna a configuracao normalizada (hashtable) ou $null se o JSON for invalido
    try {
        $j = ($text.TrimStart([char]0xFEFF)) | ConvertFrom-Json -ErrorAction Stop
        $c = New-AZSharedConfig
        $c.UpdatedAt = "$($j.UpdatedAt)"; $c.UpdatedBy = "$($j.UpdatedBy)"
        if ($null -ne $j.Policy -and $null -ne $j.Policy.AllowUserCustomApps) { $c.Policy.AllowUserCustomApps = [bool]$j.Policy.AllowUserCustomApps }
        $admins = New-Object System.Collections.Generic.List[object]
        foreach ($a in @($j.Admins)) {
            if ($null -eq $a) { continue }
            $h = Copy-AZHashtable $a
            $it = 0; [void][int]::TryParse("$($h.Iterations)", [ref]$it)
            if ("$($h.User)" -match '^[\w.\-@]{2,40}$' -and "$($h.Salt)" -match '^[A-Za-z0-9+/=]{16,64}$' -and "$($h.Hash)" -match '^[A-Za-z0-9+/=]{32,64}$' -and $it -ge 10000 -and $it -le 1000000) {
                $admins.Add(@{ User = "$($h.User)"; Salt = "$($h.Salt)"; Iterations = $it; Hash = "$($h.Hash)" })
            }
        }
        $c.Admins = $admins.ToArray()
        $apps = New-Object System.Collections.Generic.List[object]
        foreach ($s in @($j.SharedApps)) { $n = ConvertTo-AZSharedEntry $s; if ($n) { $apps.Add($n) } }
        $c.SharedApps = $apps.ToArray()
        return $c
    } catch { return $null }
}

function Get-AZEffectiveShared {
    # O admin enxerga as alteracoes pendentes (rascunho); os demais, so o que esta publicado
    if ($script:session.Role -eq 'Admin' -and $script:sharedDraft) { return $script:sharedDraft }
    if ($script:sharedConfig) { return $script:sharedConfig }
    return (New-AZSharedConfig)
}

function Get-AZDraft {
    if (-not $script:sharedDraft) {
        $src = if ($script:sharedConfig) { $script:sharedConfig } else { New-AZSharedConfig }
        $script:sharedDraft = @{
            SchemaVersion = 1; UpdatedAt = "$($src.UpdatedAt)"; UpdatedBy = "$($src.UpdatedBy)"
            Policy = @{ AllowUserCustomApps = [bool]$src.Policy.AllowUserCustomApps }
            Admins = @(@($src.Admins) | ForEach-Object { Copy-AZHashtable $_ })
            SharedApps = @(@($src.SharedApps) | ForEach-Object { Copy-AZHashtable $_ })
        }
    }
    return $script:sharedDraft
}

function Test-AZIsAdmin { return ($script:session.Role -eq 'Admin') }

function Test-AZCanEditPersonal {
    if (Test-AZIsAdmin) { return $true }
    $s = Get-AZEffectiveShared
    return [bool]$s.Policy.AllowUserCustomApps
}

# --- Senhas: PBKDF2 (Rfc2898) com salt aleatorio; comparacao em tempo constante ---
function New-AZPasswordRecord([string]$User, [string]$Password) {
    $salt = New-Object byte[] 16
    $rng = New-Object System.Security.Cryptography.RNGCryptoServiceProvider
    try { $rng.GetBytes($salt) } finally { $rng.Dispose() }
    $iter = 120000
    $kdf = New-Object System.Security.Cryptography.Rfc2898DeriveBytes($Password, $salt, $iter)
    try { $hash = $kdf.GetBytes(32) } finally { $kdf.Dispose() }
    return @{ User = $User; Salt = [Convert]::ToBase64String($salt); Iterations = $iter; Hash = [Convert]::ToBase64String($hash) }
}

function Test-AZPasswordRecord($Record, [string]$Password) {
    try {
        $salt = [Convert]::FromBase64String("$($Record.Salt)")
        $kdf = New-Object System.Security.Cryptography.Rfc2898DeriveBytes($Password, $salt, [int]$Record.Iterations)
        try { $calc = $kdf.GetBytes(32) } finally { $kdf.Dispose() }
        $want = [Convert]::FromBase64String("$($Record.Hash)")
        if ($calc.Length -ne $want.Length) { return $false }
        $diff = 0
        for ($i = 0; $i -lt $calc.Length; $i++) { $diff = $diff -bor ($calc[$i] -bxor $want[$i]) }
        return ($diff -eq 0)
    } catch { return $false }
}

# --- Download / cache da configuracao compartilhada ---
function Set-AZSharedFromText([string]$Text, [bool]$WriteCache) {
    $c = ConvertFrom-AZSharedJson $Text
    if (-not $c) { return $false }
    $script:sharedConfig = $c
    if ($WriteCache) {
        try {
            if (-not (Test-Path -LiteralPath $script:settingsDir)) { New-Item -Path $script:settingsDir -ItemType Directory -Force | Out-Null }
            [System.IO.File]::WriteAllText($script:sharedCacheFile, $Text, (New-Object System.Text.UTF8Encoding($false)))
        } catch { }
    }
    return $true
}

function Load-AZSharedCache {
    Load-AZDraft   # alteracoes de admin ainda nao publicadas (se houver)
    try {
        if (Test-Path -LiteralPath $script:sharedCacheFile) {
            [void](Set-AZSharedFromText ([System.IO.File]::ReadAllText($script:sharedCacheFile)) $false)
        }
    } catch { }
}

function Start-AZSharedSync {
    $readBase = "$($script:settings.SharedBaseUrl)".Trim().TrimEnd('/')
    if ($readBase -notmatch '^https://') { $readBase = $script:config.UpdateBaseUrl }
    Start-AZAsync -ArgumentList @($readBase) -Work {
        param($base)
        try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}
        $get = {
            param($u)
            $r = [System.Net.HttpWebRequest]::Create($u)
            $r.Timeout = 8000; $r.ReadWriteTimeout = 8000; $r.UserAgent = "Mozilla/5.0"
            $resp = $r.GetResponse()
            try { $ms = New-Object System.IO.MemoryStream; $resp.GetResponseStream().CopyTo($ms); ,$ms.ToArray() } finally { $resp.Close() }
        }
        $rnd = Get-Random
        try { $bytes = & $get "$base/shared-config.json?v=$rnd" }
        catch [System.Net.WebException] {
            if ($_.Exception.Response -and [int]$_.Exception.Response.StatusCode -eq 404) { return @{ Status = 'NoFile' } }
            throw
        }
        $hashBytes = & $get "$base/shared-config.json.sha256?v=$rnd"
        $expected = ([System.Text.Encoding]::UTF8.GetString($hashBytes).TrimStart([char]0xFEFF) -split '\s+')[0].Trim().ToLower()
        $sha = [System.Security.Cryptography.SHA256]::Create()
        $actual = ([BitConverter]::ToString($sha.ComputeHash($bytes)) -replace '-', '').ToLower()
        if ($expected -notmatch '^[0-9a-f]{64}$' -or $expected -ne $actual) { throw "hash SHA256 da configuração compartilhada não confere (arquivo ignorado)." }
        return @{ Status = 'Ok'; Text = [System.Text.Encoding]::UTF8.GetString($bytes) }
    } -OnDone {
        param($r)
        $res = if ($r -and $r.Count -gt 0) { $r[0] } else { $null }
        if ($res -and $res.Status -eq 'Ok') {
            if (Set-AZSharedFromText "$($res.Text)" $true) {
                $n = @($script:sharedConfig.SharedApps).Count
                Update-Status "Configuração compartilhada carregada do repositório ($n item(ns) compartilhado(s))."
                Refresh-AZSoftwareList
                Update-AZAccessUi
            } else { Update-Status "AVISO: configuração compartilhada inválida; mantida a anterior." }
        } else {
            Update-Status "Nenhuma configuração compartilhada publicada no repositório ainda."
        }
    } -OnError {
        param($m)
        Update-Status "AVISO: não foi possível atualizar a configuração compartilhada ($m). Usando o último cache."
    }
}

# --- Dialogo de credenciais (Login / Criar admin / Trocar senha) ---
function Show-AZCredentialDialog {
    param([string]$Title, [ValidateSet('Login', 'Create', 'Password')][string]$Mode = 'Login', [string]$Hint = "")
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = $Title; $dlg.FormBorderStyle = "FixedDialog"; $dlg.StartPosition = "CenterParent"
    $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false; $dlg.TopMost = $true
    $y = 15
    $ctl = @{}
    if ($Hint) {
        $lh = New-AZUiLabel $Hint 15 $y 340; $lh.Height = 48; $lh.TextAlign = "TopLeft"; $dlg.Controls.Add($lh); $y += 55
    }
    if ($Mode -ne 'Password') {
        $dlg.Controls.Add((New-AZUiLabel "Usuário:" 15 $y 100))
        $ctl.User = New-Object System.Windows.Forms.TextBox; $ctl.User.Location = New-Object System.Drawing.Point(120, $y); $ctl.User.Width = 235; $ctl.User.MaxLength = 40
        $dlg.Controls.Add($ctl.User); $y += 35
    }
    $dlg.Controls.Add((New-AZUiLabel "Senha:" 15 $y 100))
    $ctl.Pwd = New-Object System.Windows.Forms.TextBox; $ctl.Pwd.Location = New-Object System.Drawing.Point(120, $y); $ctl.Pwd.Width = 235; $ctl.Pwd.UseSystemPasswordChar = $true; $ctl.Pwd.MaxLength = 100
    $dlg.Controls.Add($ctl.Pwd); $y += 35
    if ($Mode -ne 'Login') {
        $dlg.Controls.Add((New-AZUiLabel "Confirmar senha:" 15 $y 105))
        $ctl.Pwd2 = New-Object System.Windows.Forms.TextBox; $ctl.Pwd2.Location = New-Object System.Drawing.Point(120, $y); $ctl.Pwd2.Width = 235; $ctl.Pwd2.UseSystemPasswordChar = $true; $ctl.Pwd2.MaxLength = 100
        $dlg.Controls.Add($ctl.Pwd2); $y += 35
    }
    $ok = New-AZUiButton "OK" 160 ($y + 5) 90; $cancel = New-AZUiButton "Cancelar" 260 ($y + 5) 95
    $dlg.Controls.AddRange(@($ok, $cancel))
    $dlg.ClientSize = New-Object System.Drawing.Size(375, ($y + 50))
    $dlg.AcceptButton = $ok; $dlg.CancelButton = $cancel
    $script:credCtl = $ctl; $script:credMode = $Mode; $script:credResult = $null; $script:credDlg = $dlg
    $ok.Add_Click({
        $c = $script:credCtl
        $u = if ($c.User) { $c.User.Text.Trim() } else { "" }
        if ($script:credMode -ne 'Password' -and $u -notmatch '^[\w.\-@]{2,40}$') { [System.Windows.Forms.MessageBox]::Show($script:credDlg, "Usuário inválido (2 a 40 caracteres: letras, números, . _ - @).", "Credenciais", "OK", "Warning") | Out-Null; return }
        if ($script:credMode -ne 'Login') {
            if ($c.Pwd.Text.Length -lt 8) { [System.Windows.Forms.MessageBox]::Show($script:credDlg, "A senha deve ter pelo menos 8 caracteres.", "Credenciais", "OK", "Warning") | Out-Null; return }
            if ($c.Pwd.Text -ne $c.Pwd2.Text) { [System.Windows.Forms.MessageBox]::Show($script:credDlg, "As senhas não conferem.", "Credenciais", "OK", "Warning") | Out-Null; return }
        } elseif ($c.Pwd.Text.Length -eq 0) { return }
        $script:credResult = @{ User = $u; Password = $c.Pwd.Text }
        $script:credDlg.Close()
    })
    $cancel.Add_Click({ $script:credDlg.Close() })
    Apply-DarkTheme -Control $dlg
    [void]$dlg.ShowDialog($form)
    $dlg.Dispose()
    $r = $script:credResult
    $script:credResult = $null; $script:credCtl = $null
    return $r
}

function Update-AZAccessUi {
    if ($accessButton) {
        $accessButton.Text = if (Test-AZIsAdmin) { "Admin: $($script:session.User)" } else { "Entrar" }
        $toolTipAccess.SetToolTip($accessButton, $(if (Test-AZIsAdmin) { "Perfil Administrador. Clique para o menu." } else { "Perfil Usuário. Clique para entrar como administrador." }))
    }
    $can = Test-AZCanEditPersonal
    if ($addCustomButton)    { $addCustomButton.Enabled = $can }
    if ($removeCustomButton) { $removeCustomButton.Enabled = $can }
}

# --- Rascunho local: alteracoes compartilhadas ainda NAO publicadas (sobrevive ao fechar o AZTools) ---
$script:sharedDraftFile = Join-Path $script:settingsDir "shared-draft.json"

function ConvertTo-AZSharedJson($d, [string]$By) {
    $obj = [ordered]@{
        SchemaVersion = 1
        UpdatedAt = (Get-Date).ToString("s"); UpdatedBy = $By
        Policy = [ordered]@{ AllowUserCustomApps = [bool]$d.Policy.AllowUserCustomApps }
        Admins = @(@($d.Admins) | ForEach-Object { [ordered]@{ User = $_.User; Salt = $_.Salt; Iterations = [int]$_.Iterations; Hash = $_.Hash } })
        SharedApps = @(@($d.SharedApps) | ForEach-Object { $x = [ordered]@{}; foreach ($k in ($_.Keys | Sort-Object)) { $x[$k] = $_[$k] }; $x })
    }
    return (ConvertTo-Json -InputObject $obj -Depth 6).Replace("`r`n", "`n") + "`n"
}

function Get-AZSharedFingerprint($c) {
    # Conteudo comparavel (sem data/autor): serve para saber se o rascunho difere do que ja esta publicado
    if (-not $c) { return "" }
    $x = ConvertTo-AZSharedJson $c ""
    return ($x -replace '"UpdatedAt":\s*"[^"]*",?', '' -replace '"UpdatedBy":\s*"[^"]*",?', '')
}

function Save-AZDraft {
    try {
        if (-not $script:sharedDraft) { return }
        if ((Get-AZSharedFingerprint $script:sharedDraft) -eq (Get-AZSharedFingerprint $script:sharedConfig)) {
            # Igual ao publicado: nao ha nada pendente
            if (Test-Path -LiteralPath $script:sharedDraftFile) { Remove-Item -LiteralPath $script:sharedDraftFile -Force }
            return
        }
        if (-not (Test-Path -LiteralPath $script:settingsDir)) { New-Item -Path $script:settingsDir -ItemType Directory -Force | Out-Null }
        [System.IO.File]::WriteAllText($script:sharedDraftFile, (ConvertTo-AZSharedJson $script:sharedDraft $script:session.User), (New-Object System.Text.UTF8Encoding($false)))
    } catch { Update-Status "AVISO: não foi possível salvar o rascunho local: $($_.Exception.Message)" }
}

function Clear-AZDraft {
    $script:sharedDraft = $null
    try { if (Test-Path -LiteralPath $script:sharedDraftFile) { Remove-Item -LiteralPath $script:sharedDraftFile -Force } } catch { }
}

function Load-AZDraft {
    try {
        if (Test-Path -LiteralPath $script:sharedDraftFile) {
            $c = ConvertFrom-AZSharedJson ([System.IO.File]::ReadAllText($script:sharedDraftFile))
            if ($c) { $script:sharedDraft = $c }
        }
    } catch { }
}

# --- Git: chave SSH, repositorio, branch e autor vem das Configuracoes ---
function Get-AZGitEnv([string]$KeyPath = $null) {
    if ($null -eq $KeyPath) { $KeyPath = "$($script:settings.GitSshKeyPath)" }
    $KeyPath = $KeyPath.Trim()
    $ssh = "ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new"
    if ($KeyPath) { $ssh = "ssh -i `"$($KeyPath -replace '\\', '/')`" -o IdentitiesOnly=yes -o BatchMode=yes -o StrictHostKeyChecking=accept-new" }
    return @{ GIT_SSH_COMMAND = $ssh; GIT_TERMINAL_PROMPT = '0' }   # BatchMode/TERMINAL_PROMPT: nunca fica esperando senha
}

function Invoke-AZGit {
    param([string[]]$Arguments, [string]$RepoDir = "", [int]$TimeoutSec = 90)
    $git = Get-Command git.exe -ErrorAction SilentlyContinue
    if (-not $git) { throw "Git não encontrado. Instale o Git for Windows (ex.: choco install git) e tente novamente." }
    $a = New-Object System.Collections.Generic.List[string]
    if ($RepoDir) { $a.Add('-C'); $a.Add($RepoDir) }
    $name = "$($script:settings.GitAuthorName)".Trim(); $mail = "$($script:settings.GitAuthorEmail)".Trim()
    if ($name) { $a.Add('-c'); $a.Add("user.name=$name") }
    if ($mail) { $a.Add('-c'); $a.Add("user.email=$mail") }
    foreach ($x in $Arguments) { $a.Add($x) }
    return (Invoke-NativeCapture -FilePath $git.Source -Arguments $a.ToArray() -TimeoutSec $TimeoutSec -Environment (Get-AZGitEnv))
}

# --- Chave SSH do git: importar um arquivo existente, gerar uma nova ou copiar a chave publica (para cadastrar no GitHub) ---
function Get-AZKeyDir {
    $d = Join-Path $env:LOCALAPPDATA "AZTools\keys"
    if (-not (Test-Path -LiteralPath $d)) { New-Item -Path $d -ItemType Directory -Force | Out-Null }
    return $d
}

function Protect-AZKeyFile([string]$Path) {
    # o OpenSSH recusa chave privada legivel por outros usuarios: deixa so o usuario atual (e SYSTEM) com acesso
    & icacls.exe $Path /inheritance:r /grant:r "$($env:USERDOMAIN)\$($env:USERNAME):(F)" "*S-1-5-18:(F)" | Out-Null
}

function Get-AZSshKeygen {
    $c = Get-Command ssh-keygen.exe -ErrorAction SilentlyContinue
    if ($c) { return $c.Source }
    foreach ($p in @("$env:ProgramFiles\Git\usr\bin\ssh-keygen.exe", "${env:ProgramFiles(x86)}\Git\usr\bin\ssh-keygen.exe")) { if (Test-Path -LiteralPath $p) { return $p } }
    return $null
}

function Import-AZSshKey([string]$Source) {
    # copia a chave privada escolhida para a pasta protegida do AZTools e devolve o novo caminho
    if (-not (Test-Path -LiteralPath $Source -PathType Leaf)) { throw "Arquivo não encontrado: $Source" }
    $fi = Get-Item -LiteralPath $Source
    if ($fi.Length -gt 20KB) { throw "O arquivo é grande demais para ser uma chave SSH." }
    $text = [System.IO.File]::ReadAllText($Source)
    if ($text -notmatch '-----BEGIN [A-Z ]*PRIVATE KEY-----') { throw "Esse arquivo não parece uma chave SSH privada (esperado: '-----BEGIN ... PRIVATE KEY-----'). Não escolha o arquivo .pub." }
    $dest = Join-Path (Get-AZKeyDir) "aztools_git"
    if (Test-Path -LiteralPath $dest) { & icacls.exe $dest /grant:r "$($env:USERDOMAIN)\$($env:USERNAME):(F)" | Out-Null }
    $lf = $text -replace "`r`n", "`n"; if (-not $lf.EndsWith("`n")) { $lf += "`n" }   # o OpenSSH exige quebras de linha LF e termino em nova linha
    [System.IO.File]::WriteAllText($dest, $lf, (New-Object System.Text.UTF8Encoding($false)))
    Protect-AZKeyFile $dest
    $pubSrc = "$Source.pub"
    if (Test-Path -LiteralPath $pubSrc) { Copy-Item -LiteralPath $pubSrc -Destination "$dest.pub" -Force }
    return $dest
}

function New-AZSshKey {
    # gera um par ed25519 sem senha na pasta protegida; devolve o caminho da chave privada
    $kg = Get-AZSshKeygen
    if (-not $kg) { throw "ssh-keygen não encontrado. Instale o 'Cliente OpenSSH' do Windows ou o Git for Windows." }
    $dest = Join-Path (Get-AZKeyDir) "aztools_git"
    foreach ($f in @($dest, "$dest.pub")) { if (Test-Path -LiteralPath $f) { & icacls.exe $f /grant:r "$($env:USERDOMAIN)\$($env:USERNAME):(F)" | Out-Null; Remove-Item -LiteralPath $f -Force } }
    $r = Invoke-NativeCapture -FilePath $kg -Arguments @('-t', 'ed25519', '-N', '', '-C', "aztools@$($env:COMPUTERNAME)", '-f', $dest) -TimeoutSec 30
    if ($r.ExitCode -ne 0 -or -not (Test-Path -LiteralPath $dest)) { throw "ssh-keygen falhou: $((@($r.ErrLines) + @($r.Lines) | Where-Object { $_ } | Select-Object -Last 2) -join ' ')" }
    Protect-AZKeyFile $dest
    return $dest
}

function Get-AZSshPublicKey([string]$KeyPath) {
    # le a chave publica ao lado da privada; se nao houver .pub, deriva da privada com ssh-keygen -y
    if (-not $KeyPath -or -not (Test-Path -LiteralPath $KeyPath)) { throw "Escolha, importe ou gere a chave SSH primeiro." }
    if (Test-Path -LiteralPath "$KeyPath.pub") { return ([System.IO.File]::ReadAllText("$KeyPath.pub")).Trim() }
    $kg = Get-AZSshKeygen
    if (-not $kg) { throw "Não há arquivo .pub e o ssh-keygen não foi encontrado para derivar a chave pública." }
    $r = Invoke-NativeCapture -FilePath $kg -Arguments @('-y', '-f', $KeyPath) -TimeoutSec 20
    $pub = @($r.Lines | Where-Object { $_ -match '^(ssh-|ecdsa-)' }) | Select-Object -First 1
    if ($r.ExitCode -ne 0 -or -not $pub) { throw "Não foi possível obter a chave pública (a chave pode ter senha)." }
    return "$pub".Trim()
}

function Test-AZGitConnection {
    # Usada pelo Configurador com os valores digitados na tela (ainda nao salvos)
    param([string]$Url, [string]$Branch, [string]$KeyPath)
    $git = Get-Command git.exe -ErrorAction SilentlyContinue
    if (-not $git) { return @{ Ok = $false; Message = "Git não encontrado (instale o Git for Windows)." } }
    if (-not $Url) { return @{ Ok = $false; Message = "Informe o endereço do repositório remoto." } }
    if (-not $Branch) { $Branch = 'main' }
    if ($KeyPath -and -not (Test-Path -LiteralPath $KeyPath -PathType Leaf)) { return @{ Ok = $false; Message = "Arquivo da chave SSH não encontrado: $KeyPath" } }
    try {
        $r = Invoke-NativeCapture -FilePath $git.Source -Arguments @('ls-remote', '--heads', '--', $Url, $Branch) -TimeoutSec 30 -Environment (Get-AZGitEnv $KeyPath)
        if ($r.ExitCode -eq 0 -and @($r.Lines).Count -gt 0) { return @{ Ok = $true; Message = "Conexão OK: o repositório respondeu e a branch '$Branch' existe." } }
        if ($r.ExitCode -eq 0) { return @{ Ok = $false; Message = "Conectou, mas a branch '$Branch' não existe nesse repositório." } }
        $why = (@($r.ErrLines) | Where-Object { $_ } | Select-Object -First 2) -join ' '
        return @{ Ok = $false; Message = "Falha ($($r.ExitCode)): $why" }
    } catch { return @{ Ok = $false; Message = "Falha: $($_.Exception.Message)" } }
}

function Resolve-AZRepo {
    # Pasta local do repositorio: a configurada, ou clona do endereco remoto das Configuracoes
    $repo = "$($script:settings.RepoPath)".Trim()
    if ($repo -and (Test-Path -LiteralPath (Join-Path $repo ".git"))) { return $repo }
    $url = "$($script:settings.GitRemoteUrl)".Trim()
    $branch = "$($script:settings.GitBranch)".Trim(); if (-not $branch) { $branch = 'main' }
    if ($url) {
        $target = if ($repo) { $repo } else { Join-Path $env:LOCALAPPDATA "AZTools\repo" }
        $hasFiles = (Test-Path -LiteralPath $target) -and (@(Get-ChildItem -LiteralPath $target -Force -ErrorAction SilentlyContinue).Count -gt 0)
        if (-not $hasFiles -and (Confirm-Action "Não há copia local do repositório.`n`nClonar agora?`n$url`npara: $target")) {
            Update-Status "Clonando $url (branch $branch)..."
            $r = Invoke-AZGit -Arguments @('clone', '--branch', $branch, '--', $url, $target) -TimeoutSec 300
            if ($r.ExitCode -eq 0 -and (Test-Path -LiteralPath (Join-Path $target ".git"))) {
                $script:settings.RepoPath = $target; [void](Save-AZSettings)
                Update-Status "Repositório clonado em $target."
                return $target
            }
            $why = (@($r.ErrLines) + @($r.Lines) | Where-Object { $_ } | Select-Object -Last 3) -join ' | '
            [System.Windows.Forms.MessageBox]::Show($form, "Não foi possível clonar o repositório.`n`n$why`n`nConfira o endereço e a chave SSH em Configurações (engrenagem) > Repositório Git.", "Publicar", "OK", "Error") | Out-Null
            return $null
        }
    }
    $fb = New-Object System.Windows.Forms.FolderBrowserDialog
    $fb.Description = "Selecione a pasta do repositório local do AZTools (a que contem a pasta .git)"
    if ($fb.ShowDialog($form) -ne [System.Windows.Forms.DialogResult]::OK) { return $null }
    if (-not (Test-Path -LiteralPath (Join-Path $fb.SelectedPath ".git"))) { [System.Windows.Forms.MessageBox]::Show($form, "Essa pasta não é um repositório git (sem .git).", "Publicar", "OK", "Warning") | Out-Null; return $null }
    $script:settings.RepoPath = $fb.SelectedPath; [void](Save-AZSettings)
    return $fb.SelectedPath
}

function Invoke-AZLogin {
    if ([datetime]::Now -lt $script:loginLockUntil) {
        $s = [int]($script:loginLockUntil - [datetime]::Now).TotalSeconds
        [System.Windows.Forms.MessageBox]::Show($form, "Muitas tentativas. Aguarde $s s.", "Login", "OK", "Warning") | Out-Null; return
    }
    # Admins publicados + admins criados neste PC e ainda nao publicados (rascunho salvo em disco)
    $pub = @($script:sharedConfig.Admins | Where-Object { $_ })
    $admins = @($pub) + @($script:sharedDraft.Admins | Where-Object { $a = $_; $a -and -not (@($pub | Where-Object { $_.User -ieq $a.User }).Count -gt 0) })
    if ($admins.Count -eq 0) {
        $r = Show-AZCredentialDialog -Title "Criar administrador inicial" -Mode Create -Hint "Nenhum administrador cadastrado. Crie o primeiro; ele fica salvo neste PC e, ao PUBLICAR, vai para o repositório git e vale para todos."
        if (-not $r) { return }
        $d = Get-AZDraft
        $d.Admins = @(@($d.Admins) + (New-AZPasswordRecord $r.User $r.Password))
        $script:session = @{ Role = 'Admin'; User = $r.User }
        Save-AZDraft
        Update-AZAccessUi; Refresh-AZSoftwareList
        Update-Status "Administrador '$($r.User)' criado e salvo neste PC (ainda não publicado no git)."
        Publish-AZAdminChange "administrador '$($r.User)' criado"
        return
    }
    $r = Show-AZCredentialDialog -Title "Entrar como administrador" -Mode Login
    if (-not $r) { return }
    $rec = @($admins | Where-Object { $_.User -ieq $r.User }) | Select-Object -First 1
    # Mesmo custo de verificacao quando o usuario nao existe (nao revela quais usuarios existem)
    $dummy = @{ Salt = [Convert]::ToBase64String((New-Object byte[] 16)); Iterations = 120000; Hash = [Convert]::ToBase64String((New-Object byte[] 32)) }
    $valid = if ($rec) { Test-AZPasswordRecord $rec $r.Password } else { [void](Test-AZPasswordRecord $dummy $r.Password); $false }
    if ($valid) {
        $script:loginFails = 0
        $script:session = @{ Role = 'Admin'; User = "$($rec.User)" }
        Update-AZAccessUi; Refresh-AZSoftwareList
        Update-Status "Login realizado: perfil Administrador ($($rec.User))."
        if ($script:sharedDraft -and (Test-Path -LiteralPath $script:sharedDraftFile)) { Update-Status "AVISO: há alterações compartilhadas NÃO publicadas neste PC (menu Admin > Administração > Publicar)." }
        Play-AZSound "Success"
    } else {
        $script:loginFails++
        if ($script:loginFails -ge 5) { $script:loginLockUntil = [datetime]::Now.AddSeconds(60); $script:loginFails = 0 }
        Update-Status "AVISO: usuário ou senha inválidos."
        [System.Windows.Forms.MessageBox]::Show($form, "Usuário ou senha inválidos.", "Login", "OK", "Warning") | Out-Null
    }
}

function Invoke-AZLogout {
    # O rascunho nao publicado continua salvo em disco; so deixa de ser exibido para quem nao e admin
    $pending = [bool]($script:sharedDraft -and (Test-Path -LiteralPath $script:sharedDraftFile))
    $script:session = @{ Role = 'Usuário'; User = '' }
    Update-AZAccessUi; Refresh-AZSoftwareList
    Update-Status "Sessão encerrada: perfil Usuário.$(if ($pending) { ' Alteracoes nao publicadas continuam salvas neste PC.' })"
}

function Publish-AZAdminChange([string]$What) {
    # Mudancas em administradores valem para todos so depois de publicadas: publica na hora (sem pedir confirmacao).
    # Se o git nao estiver configurado/falhar, o rascunho continua salvo neste PC e o aviso de pendencia aparece.
    if (-not "$($script:settings.GitRemoteUrl)".Trim() -and -not "$($script:settings.RepoPath)".Trim()) {
        Update-Status "AVISO: Administradores: $What, mas o repositório git não está configurado (Configurações > Repositório Git). A alteração ficou salva só neste PC, PENDENTE de publicação."
        return
    }
    Update-Status "Administradores: $What. Publicando no repositório para valer em todos os computadores..."
    Publish-AZSharedConfig -Auto
}

function Publish-AZSharedConfig {
    param([switch]$Auto)
    if (-not (Test-AZIsAdmin)) { return }
    $d = Get-AZDraft
    if (@($d.Admins).Count -eq 0) { [System.Windows.Forms.MessageBox]::Show($form, "Cadastre pelo menos um administrador antes de publicar.", "Publicar", "OK", "Warning") | Out-Null; return }
    $branch = "$($script:settings.GitBranch)".Trim(); if (-not $branch) { $branch = 'main' }
    $remote = "$($script:settings.GitRemoteUrl)".Trim()
    if (-not $Auto -and -not (Confirm-Action "Publicar a configuração compartilhada no repositório?`n`nRepositorio: $(if ($remote) { $remote } else { '(pasta local configurada)' })`nBranch: $branch`n`nSera feito: pull, commit e push de shared-config.json e shared-config.json.sha256.`n(Endereço, chave e branch ficam em Configurações > Repositório Git.)")) { return }

    Save-AZDraft   # garante que nada se perde se o git falhar
    $form.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
    try {
        $repo = Resolve-AZRepo
        if (-not $repo) { return }
        Update-Status "Publicando em $repo (branch $branch)..."

        # 1) traz o que ja esta no remoto (evita push rejeitado)
        $pull = Invoke-AZGit -Arguments @('pull', '--ff-only', 'origin', $branch) -RepoDir $repo -TimeoutSec 120
        if ($pull.ExitCode -ne 0) {
            $why = (@($pull.ErrLines) + @($pull.Lines) | Where-Object { $_ } | Select-Object -Last 4) -join "`n"
            throw "git pull falhou (código $($pull.ExitCode)):`n$why"
        }

        # 1b) se o remoto ja tem exatamente esta configuracao, nao gera commit so por causa da data
        $existingPath = Join-Path $repo "shared-config.json"
        if (Test-Path -LiteralPath $existingPath) {
            $existingText = [System.IO.File]::ReadAllText($existingPath)
            $ex = ConvertFrom-AZSharedJson $existingText
            if ($ex -and (Get-AZSharedFingerprint $ex) -eq (Get-AZSharedFingerprint $d)) {
                [void](Set-AZSharedFromText $existingText $true)
                Clear-AZDraft; Refresh-AZSoftwareList
                Update-Status "O repositório já tem exatamente esta configuração: nada a publicar."
                if (-not $Auto) { [System.Windows.Forms.MessageBox]::Show($form, "O repositório já está atualizado com esta configuração. Nada novo para publicar.", "Publicar", "OK", "Information") | Out-Null }
                return
            }
        }

        # 2) grava os arquivos (LF; o hash e do arquivo exatamente como vai para o GitHub)
        $json = ConvertTo-AZSharedJson $d $script:session.User
        $enc = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllText((Join-Path $repo "shared-config.json"), $json, $enc)
        $sha = [System.Security.Cryptography.SHA256]::Create()
        $hash = ([BitConverter]::ToString($sha.ComputeHash($enc.GetBytes($json))) -replace '-', '').ToLower()
        [System.IO.File]::WriteAllText((Join-Path $repo "shared-config.json.sha256"), "$hash`n", $enc)

        # 3) add / commit / push
        $add = Invoke-AZGit -Arguments @('add', '--', 'shared-config.json', 'shared-config.json.sha256') -RepoDir $repo
        if ($add.ExitCode -ne 0) { throw "git add falhou: $((@($add.ErrLines) | Select-Object -First 2) -join ' ')" }
        $st = Invoke-AZGit -Arguments @('status', '--porcelain', '--', 'shared-config.json', 'shared-config.json.sha256') -RepoDir $repo
        if (@($st.Lines | Where-Object { $_ }).Count -gt 0) {
            $c = Invoke-AZGit -Arguments @('commit', '-m', "Atualiza configuração compartilhada do AZTools ($($script:session.User))", '--', 'shared-config.json', 'shared-config.json.sha256') -RepoDir $repo
            if ($c.ExitCode -ne 0) { throw "git commit falhou:`n$((@($c.ErrLines) + @($c.Lines) | Where-Object { $_ } | Select-Object -Last 3) -join "`n")" }
            Update-Status "   git: commit criado."
        } else { Update-Status "   git: nada novo para commitar (o repositório já tem esta configuração)." }
        $p = Invoke-AZGit -Arguments @('push', 'origin', "HEAD:refs/heads/$branch") -RepoDir $repo -TimeoutSec 120
        foreach ($l in @($p.ErrLines) + @($p.Lines)) { if ($l) { Update-Status "   git: $l" } }
        if ($p.ExitCode -ne 0) { throw "git push falhou (código $($p.ExitCode)):`n$((@($p.ErrLines) | Where-Object { $_ } | Select-Object -Last 4) -join "`n")" }

        # 4) pronto: o publicado passa a ser a configuracao efetiva e o rascunho some
        [void](Set-AZSharedFromText $json $true)
        Clear-AZDraft
        Refresh-AZSoftwareList
        Update-Status "Configuração compartilhada PUBLICADA no git. Os demais usuários recebem ao abrir o AZTools."
        if (-not $Auto) { [System.Windows.Forms.MessageBox]::Show($form, "Configuração publicada com sucesso no repositório (branch $branch).`n`nOs demais usuários recebem ao abrir o AZTools (o GitHub pode levar alguns minutos para refletir).", "Publicar", "OK", "Information") | Out-Null }
    } catch {
        Update-Status "ERRO ao publicar: $($_.Exception.Message)"
        [System.Windows.Forms.MessageBox]::Show($form, "Não foi possível publicar no git.`n`n$($_.Exception.Message)`n`nNada foi perdido: o rascunho (admins e itens) continua salvo neste PC.`nConfira endereço, chave SSH e branch em Configurações (engrenagem) > Repositório Git.", "Publicar", "OK", "Error") | Out-Null
    } finally { $form.Cursor = [System.Windows.Forms.Cursors]::Default }
}

function Show-AZAdmin {
    if (-not (Test-AZIsAdmin)) { return }
    [void](Get-AZDraft)
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = "Administração (configuração compartilhada)"; $dlg.Size = New-Object System.Drawing.Size(640, 560)
    $dlg.StartPosition = "CenterParent"; $dlg.FormBorderStyle = "FixedDialog"; $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false; $dlg.TopMost = $true
    $ui = @{ Dialog = $dlg }; $script:admUi = $ui

    $g1 = New-Object System.Windows.Forms.GroupBox; $g1.Text = "Softwares e links compartilhados (valem para todos)"; $g1.Location = New-Object System.Drawing.Point(10, 8); $g1.Size = New-Object System.Drawing.Size(605, 215)
    $ui.List = New-Object System.Windows.Forms.ListView; $ui.List.View = "Details"; $ui.List.FullRowSelect = $true; $ui.List.Location = New-Object System.Drawing.Point(10, 22); $ui.List.Size = New-Object System.Drawing.Size(585, 150)
    [void]$ui.List.Columns.Add("Nome", 250); [void]$ui.List.Columns.Add("Tipo", 110); [void]$ui.List.Columns.Add("Categoria", 200)
    $bAdd = New-AZUiButton "Adicionar..." 10 180 130; $bDel = New-AZUiButton "Remover selecionado" 150 180 160
    $g1.Controls.AddRange(@($ui.List, $bAdd, $bDel))

    $g2 = New-Object System.Windows.Forms.GroupBox; $g2.Text = "Regras"; $g2.Location = New-Object System.Drawing.Point(10, 230); $g2.Size = New-Object System.Drawing.Size(605, 60)
    $ui.Allow = New-Object System.Windows.Forms.CheckBox; $ui.Allow.Text = "Permitir que usuários (sem admin) adicionem/removam seus proprios softwares e links"; $ui.Allow.Location = New-Object System.Drawing.Point(15, 24); $ui.Allow.Width = 575
    $g2.Controls.Add($ui.Allow)

    $g3 = New-Object System.Windows.Forms.GroupBox; $g3.Text = "Administradores"; $g3.Location = New-Object System.Drawing.Point(10, 297); $g3.Size = New-Object System.Drawing.Size(605, 140)
    $ui.Admins = New-Object System.Windows.Forms.ListBox; $ui.Admins.Location = New-Object System.Drawing.Point(10, 22); $ui.Admins.Size = New-Object System.Drawing.Size(250, 105)
    $bNewAdm = New-AZUiButton "Novo admin..." 275 22 140; $bPwd = New-AZUiButton "Trocar minha senha..." 275 55 170; $bDelAdm = New-AZUiButton "Remover admin" 275 88 140
    $g3.Controls.AddRange(@($ui.Admins, $bNewAdm, $bPwd, $bDelAdm))

    $ui.Info = New-AZUiLabel "" 10 445 605; $ui.Info.Height = 36; $ui.Info.TextAlign = "TopLeft"
    $bPub = New-AZUiButton "Publicar..." 345 488 130; $bClose = New-AZUiButton "Fechar" 485 488 130
    $dlg.Controls.AddRange(@($g1, $g2, $g3, $ui.Info, $bPub, $bClose))

    $script:admRefresh = {
        $d = Get-AZDraft; $u = $script:admUi
        Save-AZDraft   # tudo que muda aqui fica salvo neste PC ate ser publicado
        $u.List.BeginUpdate(); $u.List.Items.Clear()
        foreach ($a in @($d.SharedApps)) {
            $tipo = switch ($a.Kind) { 'choco' { 'Chocolatey' } 'url' { 'Instalador URL' } default { 'Link web' } }
            $cat = switch ($a.Category) { 'Recommended' { 'Recomendados' } 'Remote' { 'Acessos Remotos' } default { if ($a.Kind -eq 'web') { 'Atalhos da Web' } else { 'Opcionais' } } }
            $it = New-Object System.Windows.Forms.ListViewItem("$($a.Name)"); [void]$it.SubItems.Add($tipo); [void]$it.SubItems.Add($cat); $u.List.Items.Add($it) | Out-Null
        }
        $u.List.EndUpdate()
        $u.Admins.Items.Clear(); foreach ($a in @($d.Admins)) { [void]$u.Admins.Items.Add("$($a.User)") }
        $u.Allow.Checked = [bool]$d.Policy.AllowUserCustomApps
        $pend = if (Test-Path -LiteralPath $script:sharedDraftFile) { "HÁ ALTERAÇÕES NÃO PUBLICADAS (salvas neste PC): clique em Publicar. " } else { "Tudo publicado$(if ($script:sharedConfig.UpdatedAt) { " (última atualização: $($script:sharedConfig.UpdatedAt) por $($script:sharedConfig.UpdatedBy))" }). " }
        $u.Info.Text = "$($pend)Alterações de administradores são publicadas automaticamente. Publicar faz pull + commit + push de shared-config.json no repositório: $(if ($script:settings.GitRemoteUrl) { $script:settings.GitRemoteUrl } else { '(defina em Configuracoes)' }), branch $(if ($script:settings.GitBranch) { $script:settings.GitBranch } else { 'main' }). Endereço, chave SSH e pasta local: Configurações > Repositório Git."
    }
    $ui.Allow.Add_CheckedChanged({ (Get-AZDraft).Policy.AllowUserCustomApps = $script:admUi.Allow.Checked; Save-AZDraft; Update-AZAccessUi })
    $bAdd.Add_Click({ Show-AZAddSoftware -ForceShared; & $script:admRefresh })
    $bDel.Add_Click({
        $u = $script:admUi
        if ($u.List.SelectedItems.Count -eq 0) { return }
        $name = $u.List.SelectedItems[0].Text
        if (-not (Confirm-Action "Remover '$name' dos itens compartilhados?`n(Vale para todos após publicar. Não desinstala nada.)")) { return }
        $d = Get-AZDraft; $d.SharedApps = @(@($d.SharedApps) | Where-Object { $_.Name -ne $name })
        Refresh-AZSoftwareList; & $script:admRefresh
    })
    $bNewAdm.Add_Click({
        $r = Show-AZCredentialDialog -Title "Novo administrador" -Mode Create
        if (-not $r) { return }
        $d = Get-AZDraft
        if (@($d.Admins | Where-Object { $_.User -ieq $r.User }).Count -gt 0) { [System.Windows.Forms.MessageBox]::Show($script:admUi.Dialog, "Esse usuário já existe.", "Admin", "OK", "Warning") | Out-Null; return }
        $d.Admins = @(@($d.Admins) + (New-AZPasswordRecord $r.User $r.Password)); & $script:admRefresh
        Publish-AZAdminChange "administrador '$($r.User)' criado"; & $script:admRefresh
    })
    $bPwd.Add_Click({
        $r = Show-AZCredentialDialog -Title "Trocar minha senha" -Mode Password
        if (-not $r) { return }
        $d = Get-AZDraft; $me = $script:session.User
        $d.Admins = @(@($d.Admins | ForEach-Object { if ($_.User -ieq $me) { New-AZPasswordRecord $_.User $r.Password } else { $_ } })); & $script:admRefresh
        Publish-AZAdminChange "senha de '$me' alterada"; & $script:admRefresh
    })
    $bDelAdm.Add_Click({
        $u = $script:admUi; $sel = "$($u.Admins.SelectedItem)"
        if (-not $sel) { return }
        $d = Get-AZDraft
        if (@($d.Admins).Count -le 1) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Deve restar pelo menos um administrador.", "Admin", "OK", "Warning") | Out-Null; return }
        if ($sel -ieq $script:session.User) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Você não pode remover o próprio usuário logado.", "Admin", "OK", "Warning") | Out-Null; return }
        if (-not (Confirm-Action "Remover o administrador '$sel'?")) { return }
        $d.Admins = @(@($d.Admins) | Where-Object { $_.User -ine $sel }); & $script:admRefresh
        Publish-AZAdminChange "administrador '$sel' removido"; & $script:admRefresh
    })
    $bPub.Add_Click({ Publish-AZSharedConfig; & $script:admRefresh })
    $bClose.Add_Click({ $script:admUi.Dialog.Close() })
    & $script:admRefresh
    Apply-DarkTheme -Control $dlg
    [void]$dlg.ShowDialog($form)
    $dlg.Dispose()
}

function Get-AZControlPanelInfo([string]$Guid) {
    # Descricao oficial do Windows (InfoTip do item, no idioma do sistema); '@dll,-id' e resolvido com SHLoadIndirectString
    try {
        if (-not ('AZIndirect' -as [type])) {
            Add-Type -TypeDefinition 'using System;using System.Text;using System.Runtime.InteropServices;public static class AZIndirect{[DllImport("shlwapi.dll",CharSet=CharSet.Unicode)]public static extern int SHLoadIndirectString(string src,StringBuilder buf,int cch,IntPtr r);public static string Get(string s){var sb=new StringBuilder(1024);return SHLoadIndirectString(s,sb,sb.Capacity,IntPtr.Zero)==0?sb.ToString():null;}}'
        }
        $tip = (Get-ItemProperty -Path "Registry::HKEY_CLASSES_ROOT\CLSID\$Guid" -Name InfoTip -ErrorAction SilentlyContinue).InfoTip
        if ($tip) {
            $txt = if ("$tip" -like '@*') { [AZIndirect]::Get("$tip") } else { "$tip" }
            if (-not [string]::IsNullOrWhiteSpace($txt)) { return $txt.Trim() }
        }
    } catch { }
    return "Abre este item do Painel de Controle."
}

function Populate-GodModeList {
    $script:godModeItems = @()
    $path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\ControlPanel\NameSpace"
    foreach ($k in @(Get-ChildItem $path -ErrorAction SilentlyContinue)) {
        $name = (Get-ItemProperty -Path $k.PSPath -Name '(default)' -ErrorAction SilentlyContinue).'(default)'
        if ([string]::IsNullOrWhiteSpace($name)) { continue }
        $script:godModeItems += @{ Name = $name; Command = "explorer.exe shell:::$($k.PSChildName)"; Info = (Get-AZControlPanelInfo $k.PSChildName) }
    }
    $script:godModeItems = @($script:godModeItems | Sort-Object { $_.Name })
    $fill = {
        param($text)
        $godModeListView.BeginUpdate(); $godModeListView.Items.Clear()
        foreach ($g in $script:godModeItems) {
            if ($text -and $g.Name -notlike "*$text*" -and $g.Info -notlike "*$text*") { continue }
            $item = New-Object System.Windows.Forms.ListViewItem($g.Name)
            [void]$item.SubItems.Add($g.Command); [void]$item.SubItems.Add($g.Info)
            [void]$godModeListView.Items.Add($item)
        }
        $godModeListView.EndUpdate()
    }
    & $fill ""
    $godModeListView.AutoResizeColumns(1)
    $godModeListView.Add_MouseDoubleClick({ if ($this.SelectedItems.Count -gt 0) { $cmd = $this.SelectedItems[0].SubItems[1].Text; try { $parts = $cmd -split ' ', 2; $exe = $parts[0]; $args = if ($parts.Count -gt 1) { $parts[1] } else { "" }; Start-Process -FilePath $exe -ArgumentList $args } catch {} } })
    $script:godModeFill = $fill
    $godModeSearchBox.Add_TextChanged({ & $script:godModeFill $this.Text })
}
function Set-CheckedStateOnControl { param($Control, $State); if ($Control -is [System.Windows.Forms.CheckedListBox]) { for ($i = 0; $i -lt $Control.Items.Count; $i++) { $Control.SetItemChecked($i, $State) } } elseif ($Control -is [System.Windows.Forms.TreeView]) { function Set-Node($nodes, $check) { foreach ($n in $nodes) { $n.Checked = $check; if ($n.Nodes.Count -gt 0) { Set-Node $n.Nodes $check } } }; Set-Node $Control.Nodes $State } elseif ($Control -is [System.Windows.Forms.ListView]) { $Control.Items | % { $_.Checked = $State } } }
function Sort-ListView {
    param($sender, $e)

    $listView = $sender
    $columnIndex = $e.Column

    if (-not $listView.Name) { return }

    # Garante que a variavel de estado exista antes de usa-la.
    if ($null -eq $script:listViewSortState) {
        $script:listViewSortState = @{}
    }
    if (-not $script:listViewSortState.ContainsKey($listView.Name)) {
        $script:listViewSortState[$listView.Name] = @{ Column = -1; Order = 'Ascending' }
    }

    # Determina a nova ordem de classificacao
    $currentSort = $script:listViewSortState[$listView.Name]
    if ($currentSort.Column -eq $columnIndex) {
        if ($currentSort.Order -eq 'Ascending') {
            $currentSort.Order = 'Descending'
        } else {
            $currentSort.Order = 'Ascending'
        }
    } else {
        $currentSort.Column = $columnIndex
        $currentSort.Order = 'Ascending'
    }

    # Cria uma lista de objetos personalizados para uma ordenacao segura e correta
    $itemsToSort = [System.Collections.ArrayList]::new()
    foreach ($item in $listView.Items) {
        $sortValue = $item.SubItems[$columnIndex].Text
        # Tenta converter o valor para um numero para ordenacao numerica
        $isNumeric, $numericValue = [decimal]::TryParse($sortValue, [ref]$null)
        
        $itemsToSort.Add([pscustomobject]@{
            SortKey = if ($isNumeric) { $numericValue } else { $sortValue }
            Item = $item
        }) | Out-Null
    }

    # Ordena a lista de objetos
    $sortedItems = $itemsToSort | Sort-Object -Property SortKey -Descending:($currentSort.Order -eq 'Descending')

    # Re-popula a lista com os itens ordenados
    $listView.BeginUpdate()
    $listView.Items.Clear()
    foreach ($sorted in $sortedItems) {
        $listView.Items.Add($sorted.Item) | Out-Null
    }
    $listView.EndUpdate()
}

function Start-Execution {
    param(
        [bool]$AllTabs = $false,
        [System.Collections.ArrayList]$CustomTasks = $null,
        [string]$Title = ""
    )
    
    $script:shutdownTargetTime = (Get-Date).AddMinutes(15)   # idem: nao para o timer de inatividade (nunca era religado)

    # Listas para organizar o que fazer
    $tasksToProcess = [System.Collections.ArrayList]::new()
    $interactiveTasksToRun = [System.Collections.ArrayList]::new()
    $backgroundTasksToRun = [System.Collections.ArrayList]::new()

    # Le o estado do novo checkbox "Parar na primeira falha"
    $stopOnFail = if ($stopOnFailCheckBox.Checked) { $true } else { $false }
    if (-not $Title) { $Title = if ($CustomTasks) { "Execução $($script:runSeq + 1)" } elseif ($AllTabs) { "Todas as abas" } else { "Aba: $($tabControl.SelectedTab.Text)" } }

    # --- ETAPA 1: Coletar todas as tarefas selecionadas na UI ---
    if ($CustomTasks) {
        $tasksToProcess.AddRange($CustomTasks)
    } else {
        $tabs = if ($AllTabs) { $tabControl.TabPages } else { @($tabControl.SelectedTab) }
        foreach ($tab in $tabs) {
            switch ($tab.Text) {
                "Sistema e Manutenção" {
                    $systemCheckedListBox.CheckedItems | ForEach-Object { $tasksToProcess.Add(@{ Name = $_; Definition = $systemTasks[$_] }) | Out-Null }
                    $maintenanceCheckedListBox.CheckedItems | ForEach-Object { $tasksToProcess.Add(@{ Name = $_; Definition = $maintenanceTasks[$_] }) | Out-Null }
                }
                "Recursos do Windows (Beta)" {
                    foreach ($item in $windowsFeaturesListView.CheckedItems) {
                        $featureName = $item.Text 
                        $currentStatus = $item.SubItems[1].Text

                        if ($currentStatus -eq 'Disabled') {
                            $actionBlock = [scriptblock]::Create(@"
                                Enable-WindowsOptionalFeature -Online -FeatureName '$featureName' -All -NoRestart -Verbose -ErrorAction Stop
                                `$status = Get-WindowsOptionalFeature -Online -FeatureName '$featureName'
                                if (`$status.RestartNeeded) { `$script:rebootRequired = `$true }
"@)
                            $tasksToProcess.Add(@{ Name = "Habilitando Recurso: $featureName"; Definition = $actionBlock }) | Out-Null
                        }
                        elseif ($currentStatus -eq 'Enabled') {
                            $actionBlock = [scriptblock]::Create(@"
                                Disable-WindowsOptionalFeature -Online -FeatureName '$featureName' -NoRestart -Verbose -ErrorAction Stop
                                `$status = Get-WindowsOptionalFeature -Online -FeatureName '$featureName'
                                if (`$status.RestartNeeded) { `$script:rebootRequired = `$true }
"@)
                            $tasksToProcess.Add(@{ Name = "Desabilitando Recurso: $featureName"; Definition = $actionBlock }) | Out-Null
                        }
                    }
                }
                "Personalização" {
                    $personalizationCheckedListBox.CheckedItems | ForEach-Object { $tasksToProcess.Add(@{ Name = $_; Definition = $personalizationTasks[$_] }) | Out-Null }
                }
                "Softwares" {
                    function Get-CheckedTreeNodes($nodes) { foreach ($node in $nodes) { if ($node.Checked -and $node.Nodes.Count -eq 0) { $node }; if ($node.Nodes.Count -gt 0) { Get-CheckedTreeNodes $node.Nodes } } }
                    Get-CheckedTreeNodes $appsTreeView.Nodes | ForEach-Object {
                        $taskName = if ($_.Tag) { [string]$_.Tag } else { $_.Text }
                        # CORREcaO: Verifica se a tarefa existe em appTasks ou shortcutTasks
                        if ($appTasks.Keys -contains $taskName) { $tasksToProcess.Add(@{ Name = $taskName; Definition = $appTasks[$taskName] }) | Out-Null }
                        elseif ($shortcutTasks.Keys -contains $taskName) { $tasksToProcess.Add(@{ Name = $taskName; Definition = $shortcutTasks[$taskName] }) | Out-Null }
                    }
                }
                "Otimização e Bloatware" {
                    $debloatCheckedListBox.CheckedItems | ForEach-Object { $tasksToProcess.Add(@{ Name = $_; Definition = $debloatTasks[$_] }) | Out-Null }
                }
                "Endpoint Security" {
                    $endpointSecurityCheckedListBox.CheckedItems | ForEach-Object { $tasksToProcess.Add(@{ Name = $_; Definition = $endpointSecurityTasks[$_] }) | Out-Null }
                }
            }
        }
    }

    if ($tasksToProcess.Count -eq 0) { return }

    # Execucoes simultaneas sao permitidas; avisa quando duas usariam o mesmo recurso (ex.: Chocolatey, Windows Update/DISM/SFC)
    $conf = @(Get-AZRunConflicts $tasksToProcess)
    if ($conf.Count -gt 0 -and -not (Confirm-Action "Outra execução em andamento já usa: $($conf -join ', ').`n`nRodar duas execuções que usam o mesmo recurso ao mesmo tempo pode causar erros ou travar esses programas.`n`nIniciar mesmo assim?" "Execuções simultâneas")) { $script:shutdownTimer.Start(); return }

    $script:interactiveFailed = $false
    Play-AZSound "Start"

    # --- ETAPA 2: Separar as tarefas entre Interativas e de Fundo ---
    foreach ($task in $tasksToProcess) {
        if ($task.Definition -is [hashtable] -and $task.Definition.ContainsKey('Interactive') -and $task.Definition.Interactive) {
            $interactiveTasksToRun.Add($task) | Out-Null
        } else {
            $backgroundTasksToRun.Add($task) | Out-Null
        }
    }

    $script:progTotalAll = [math]::Max(1, $interactiveTasksToRun.Count + $backgroundTasksToRun.Count)
    Set-AZProgress 0 "Iniciando..."

    # --- ETAPA 3: Executar tarefas interativas ---
    if ($interactiveTasksToRun.Count -gt 0) {
        Update-Status "Executando $($interactiveTasksToRun.Count) tarefa(s) interativa(s)..."
        $iIdx = 0
        foreach ($task in $interactiveTasksToRun) {
            $script:progTaskSw = [System.Diagnostics.Stopwatch]::StartNew()
            Set-AZProgress (100.0 * $iIdx / $script:progTotalAll) "Tarefa $($iIdx + 1) de $($script:progTotalAll): $($task.Name)" $false $true (100.0 * ($iIdx + 1) / $script:progTotalAll)
            [System.Windows.Forms.Application]::DoEvents()
            try {
                $action = $task.Definition.Action
                Run-Task -description $task.Name -action $action
            } catch {
                $script:interactiveFailed = $true
                Set-AZProgress (100.0 * ($iIdx + 1) / $script:progTotalAll) "Falha em: $($task.Name)" $true
                if ($script:uiCancelledNow) { $script:uiCancelledNow = $false; Update-Status "Execução cancelada pelo usuário."; Set-AZProgress (100.0 * ($iIdx + 1) / $script:progTotalAll) "Cancelada" $true; Play-AZSound "Error"; return }
                if ($stopOnFail) {
                    Update-Status "Execução interrompida por falha em tarefa interativa."
                    Play-AZSound "Error"
                    return
                }
            }
            $iIdx++
            Set-AZProgress (100.0 * $iIdx / $script:progTotalAll) "Tarefa $iIdx de $($script:progTotalAll) concluída"
        }
    }

    # --- ETAPA 4: Executar tarefas de fundo ---
    if ($backgroundTasksToRun.Count -eq 0) {
        Set-AZProgress 100 $(if ($script:interactiveFailed) { "Concluído com falhas" } else { "Concluído" }) $script:interactiveFailed
        Update-Status "Processo concluído."
        Play-AZSound $(if ($script:interactiveFailed) { "Error" } else { "Success" })
        return
    }

    $runBase = 100.0 * $interactiveTasksToRun.Count / $script:progTotalAll
    $runSpan = 100.0 * $backgroundTasksToRun.Count / $script:progTotalAll
    Set-AZProgress $runBase "Iniciando tarefas em segundo plano..."
    Update-Status "Iniciando a execução '$Title' ($($backgroundTasksToRun.Count) tarefa(s) em segundo plano). A janela continua livre: você pode navegar e iniciar outras execuções."

    $requiredFunctions = @( 'Run-Task', 'Ensure-ChocolateyIsInstalled', 'Install-Chocolatey', 'Test-NetConnectionSafe', 'Install-App', 'Install-Softphone', 'Create-SingleWebShortcut', 'Handle-Hostname', 'Activate-Windows', 'Install-VCRedist', 'Install-DotNetFX', 'Force-WindowsUpdates', 'Configure-System-ThemeAndTaskbar', 'Configure-System-Wallpaper', 'Configure-Teams-Backgrounds', 'Start-AZTeamsApp', 'Backup-AZTeamsBackgrounds', 'Get-AZMissingTeamsBackgrounds', 'Restore-AZTeamsBackgrounds', 'Install-OneDrive', 'Disable-Telemetry', 'Adjust-For-Performance', 'Clean-Prefetch', 'Empty-RecycleBin', 'Disk-Cleanup', 'Clean-TempFiles', 'Install-TrendMicroAgent', 'Run-SFC-Scan', 'Run-DISM-Repair', 'Run-Chkdsk', 'Flush-DNS-Cache', 'Reset-Winsock', 'Validate-And-Repair-OneDrive', 'Stop-Process-AndWait', 'Get-Image-List-From-Url', 'Download-File-Robust', 'Find-ExecutablePath', 'Get-DownloadsPath', 'Get-And-Convert-ShortcutIcon', 'Set-TargetReleaseVersion', 'Get-AZWindowsVersionInfo', 'Show-WindowsUpdateStatus', 'Test-DirectoryIntegration', 'Install-DotNetFX35', 'Install-DotNetFX48', 'Install-DirectX', 'Start-ResetWebExperience', 'Get-ChocoOutdatedList', 'Get-ChocoInstalledMap', 'Report-ChocoUpdates', 'Update-AllChocoApps', 'Show-SystemSummary', 'Export-SoftwareInventory', 'Reset-StoreCache', 'Invoke-NativeCapture', 'Install-CustomUrlApp', 'ConvertTo-PSLiteral', 'Update-AZVendorDrivers' )

    # Funcoes copiadas como TEXTO (cada runspace tem o proprio estado de sessao; scriptblocks do runspace da janela nao podem ser usados la)
    $functionDefinitions = @{}
    $requiredFunctions | ForEach-Object { if(Test-Path "function:$_") { $functionDefinitions[$_] = "$((Get-Content "function:$_") -join "`n")" } }

    # Tarefas tambem como texto
    $taskList = @($backgroundTasksToRun | ForEach-Object {
        $def = $_.Definition
        if ($def -is [hashtable]) { @{ Name = "$($_.Name)"; Definition = @{ Action = "$($def.Action)" } } } else { @{ Name = "$($_.Name)"; Definition = "$def" } }
    })

    # Executa em um RUNSPACE no proprio processo (antes: Start-Job). Sem processo novo (~1 s travando a janela), sem
    # serializacao de saida via Receive-Job e sem a ponte de host (progresso/prompts) que podia prender a janela.
    $sb = {
        param($tasks, $functions, $stopOnFailFlag, $cfg, $q)
        foreach ($funcName in $functions.Keys) { Set-Item -Path "Function:\$funcName" -Value $functions[$funcName] }
        $ProgressPreference = 'SilentlyContinue'; $ConfirmPreference = 'None'
        function Update-Status($message) { $q.Enqueue("LOG:$message") }

        $script:taskResults = [ordered]@{}
        $script:rebootRequired = $false
        $script:config = $cfg

        $total = $tasks.Count; $c = 0; $failed = $false
        foreach ($task in $tasks) {
            $q.Enqueue(("TASKSTART:{0}:{1}:{2}" -f ($c + 1), $total, $task.Name))
            try {
                $action = if ($task.Definition -is [hashtable]) { $task.Definition.Action } else { $task.Definition }
                Run-Task -description $task.Name -action $action
            } catch {
                $failed = $true
                $q.Enqueue("LOG:ERRO FATAL NA TAREFA '$($task.Name)': $($_.Exception.ToString())")
                if ($stopOnFailFlag) {
                    $q.Enqueue("LOG:--- Execução interrompida devido à opção 'Parar na primeira falha' ---")
                    break
                }
            }
            $c++; $p = [int](($c / $total) * 100)
            $q.Enqueue(("PROGRESS:{0}:{1}" -f $p, $task.Name))
        }
        $q.Enqueue("REBOOT_REQUIRED:$($script:rebootRequired)")
        $q.Enqueue("COMPLETE:$failed")
    }

    $q = New-Object 'System.Collections.Concurrent.ConcurrentQueue[string]'
    $rs = [runspacefactory]::CreateRunspace()
    $rs.ThreadOptions = [System.Management.Automation.Runspaces.PSThreadOptions]::UseNewThread
    $rs.Open()
    $ps = [powershell]::Create(); $ps.Runspace = $rs
    [void]$ps.AddScript($sb.ToString()).AddArgument($taskList).AddArgument($functionDefinitions).AddArgument([bool]$stopOnFail).AddArgument($script:config).AddArgument($q)
    $handle = $ps.BeginInvoke()
    $job = [pscustomobject]@{ Ps = $ps; Runspace = $rs; Handle = $handle; Queue = $q }
    Add-Member -InputObject $job -MemberType ScriptProperty -Name State -Value { if (-not $this.Handle.IsCompleted) { 'Running' } elseif ($this.Ps.InvocationStateInfo.State -eq 'Failed') { 'Failed' } else { 'Completed' } }

    # Nova execucao na lista (execucoes concluidas anteriores saem da lista quando nao ha nada rodando)
    if (-not (Test-AZRunsActive)) {
        try { $script:runsList.Items.Clear() } catch { }
        $script:runs.Clear()
    }
    $script:runSeq++
    $short = if ($Title.Length -gt 24) { $Title.Substring(0, 23) + "..." } else { $Title }
    $run = @{
        Id = $script:runSeq; Title = $Title; Short = $short; Job = $job; Msgs = (New-Object System.Collections.Generic.Queue[string])
        Base = $runBase; Span = $runSpan; BgTotal = $backgroundTasksToRun.Count; Idx = 0; Sub = 0; TaskName = ""
        Sw = [System.Diagnostics.Stopwatch]::StartNew(); Percent = $runBase; StageText = "Iniciando..."; StateText = "Executando"
        Failed = $false; Reboot = $false; Done = $false; DoneAt = $null; Item = $null; TaskSw = $null; EtaText = ""
        TaskNames = @($backgroundTasksToRun | ForEach-Object { "$($_.Name)" })
        Locks = @(@($backgroundTasksToRun) | ForEach-Object { Get-AZTaskLocks $_ } | Select-Object -Unique)
    }
    $item = New-Object System.Windows.Forms.ListViewItem($Title)
    foreach ($col in 1..5) { [void]$item.SubItems.Add("") }
    $item.Tag = $run.Id
    [void]$script:runsList.Items.Add($item); $run.Item = $item
    [void]$script:runs.Add($run); Set-AZRunsPanelHeight
    Update-AZRunsUi
    $script:uiBeat.Activity = "executando $($script:runs.Count) execução(ões) em segundo plano"
    $script:progressTimer.Start()
}
function Clean-OrphanedRegistryEntries {
    Run-Task "Limpeza de Desinstaladores Órfãos do Registro" {
        Update-Status "... Verificando Desinstaladores Órfãos no Registro do Windows..."
        $orphansToDelete = [System.Collections.ArrayList]::new()

        # Logica que busca por entradas de desinstalacao cuja pasta de instalacao nao existe mais
        $uninstPaths = @("HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall", "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall", "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall")
        foreach ($p in $uninstPaths) {
            Get-ChildItem -Path $p -ErrorAction SilentlyContinue | ForEach-Object {
                $installLocation = $_.GetValue("InstallLocation")
                $displayName = $_.GetValue("DisplayName")
                # So considera orfao se tiver um DisplayName e uma pasta de instalacao que nao existe
                if ((-not [string]::IsNullOrWhiteSpace($displayName)) -and $installLocation -and (-not (Test-Path $installLocation))) {
                    $orphansToDelete.Add(@{ Name = $displayName; Path = $_.PSPath }) | Out-Null
                }
            }
        }

        if ($orphansToDelete.Count -eq 0) {
            Update-Status "... Nenhum Desinstalador Órfão encontrado no registro."
            return
        }

        Update-Status "--> Encontrados $($orphansToDelete.Count) desinstaladores órfãos. Iniciando limpeza automática..."
        foreach ($orphan in $orphansToDelete) {
            try {
                Update-Status "--> Removendo registro órfão: $($orphan.Name)"
                Remove-Item -Path $orphan.Path -Recurse -Force -ErrorAction Stop
            } catch {
                Update-Status "AVISO: Falha ao remover chave de registro para '$($orphan.Name)'."
            }
        }
        Update-Status "... Limpeza de registros órfãos concluída."
    }
}

function Start-ResetWebExperience {
    $atLeastOneActionSucceeded = $false
    $errors = [System.Collections.ArrayList]::new()
    
    Update-Status "Iniciando redefinição da Experiência de Pesquisa..."

    # --- ETAPA 0 (NOVA): Matar processos que bloqueiam o reset ---
    # Isso e crucial. Se o SearchHost estiver rodando, o Reset-AppxPackage falha.
    $processesToKill = @("SearchApp", "SearchHost", "StartMenuExperienceHost", "ShellExperienceHost")
    foreach ($procName in $processesToKill) {
        if (Get-Process -Name $procName -ErrorAction SilentlyContinue) {
            Update-Status "... Encerrando processo: $procName (para liberar arquivos)"
            Stop-Process -Name $procName -Force -ErrorAction SilentlyContinue
        }
    }
    # Pequena pausa para o sistema liberar os handles dos arquivos
    Start-Sleep -Seconds 2

    # --- ETAPA 1: Redefinir pacotes Appx (se existirem) ---
    Update-Status "Tentativa 1: Procurando e resetando pacotes Appx de pesquisa..."
    try {
        $patterns = @("*WebExperience*", "*SearchApp*", "*Windows.Search*")
        $packagesToReset = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
        
        foreach ($pattern in $patterns) {
            # Filtramos para pegar apenas pacotes 'Main' (do usuario) ou que nao sejam puramente de sistema intocavel
            $foundPackages = Get-AppxPackage -Name $pattern -ErrorAction SilentlyContinue | Where-Object { $_.SignatureKind -ne "System" }
            foreach ($pkg in $foundPackages) {
                if ($packagesToReset.Add($pkg.PackageFullName)) {
                     Update-Status "... Pacote identificado: $($pkg.Name)"
                }
            }
        }

        if ($packagesToReset.Count -gt 0) {
            foreach ($packageName in $packagesToReset) {
                try {
                    Update-Status "... Resetando: $packageName"
                    $package = Get-AppxPackage -Name $packageName -ErrorAction Stop
                    $package | Reset-AppxPackage -ErrorAction Stop
                    Update-Status "--> SUCESSO: Pacote '$packageName' redefinido."
                    $atLeastOneActionSucceeded = $true
                } catch {
                    $errMsg = "AVISO: Falha ao redefinir '$packageName'. (O Windows pode estar bloqueando). Erro: $($_.Exception.Message)"
                    Update-Status $errMsg
                    $errors.Add($errMsg) | Out-Null
                }
            }
        } else {
            Update-Status "Nenhum pacote Appx de pesquisa encontrado para resetar (Normal em algumas versões do Win10/11)."
        }
    } catch {
        $errMsg = "AVISO: Erro genérico na busca por pacotes Appx. Erro: $($_.Exception.Message)"
        Update-Status $errMsg
        $errors.Add($errMsg) | Out-Null
    }

    # --- ETAPA 2: Reconstruir o indice do Windows Search (WSearch) ---
    Update-Status "Tentativa 2: Recriando banco de dados do índice (WSearch)..."
    try {
        $service = Get-Service -Name "WSearch" -ErrorAction Stop
        if ($service.Status -ne 'Stopped') {
            Update-Status "... Parando serviço 'WSearch'"
            Stop-Service -Name "WSearch" -Force -ErrorAction Stop
        }
        
        # Local padrao do banco de dados do indice
        $indexPath = "$env:ProgramData\Microsoft\Search\Data\Applications\Windows\Windows.edb"
        if (Test-Path $indexPath) {
            Update-Status "... Removendo arquivo de índice corrompido/antigo (Windows.edb)"
            Remove-Item -Path $indexPath -Force -ErrorAction Stop
        }
        
        Update-Status "... Reiniciando serviço 'WSearch'"
        Start-Service -Name "WSearch" -ErrorAction Stop
        $atLeastOneActionSucceeded = $true
        Update-Status "--> índice recriado. O Windows comecara a reindexar em segundo plano."
    } catch {
        $errMsg = "ERRO: Falha ao manipular serviço WSearch. Erro: $($_.Exception.Message)"
        Update-Status $errMsg
        $errors.Add($errMsg) | Out-Null
        # Tenta reiniciar o servico por garantia caso tenha ficado parado
        try { Start-Service -Name "WSearch" -ErrorAction SilentlyContinue } catch {}
    }

    # --- Verificacao Final ---
    if (-not $atLeastOneActionSucceeded) {
        throw "Falha total: Não foi possível resetar Appx nem o Serviço de Busca."
    }
    
    Update-Status "Redefinição de pesquisa concluída."
}

