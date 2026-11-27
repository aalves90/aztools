# ===================================================================================
# HOME: botoes de acao rapida e TEMPLATES DE ACAO
#   - Template = lista nomeada de tarefas (as mesmas das outras abas), executada com um clique.
#   - Padroes (somente leitura) + templates do usuario (salvos em settings.json > ActionTemplates).
#   - Cada tarefa e identificada por "grupo|nome" (ex.: "system|Instalar DirectX").
# ===================================================================================
$script:azBuiltinTemplates = @(
    @{ Name = 'Limpeza rapida'; Description = 'Prefetch, lixeira, cache de DNS e cache da Microsoft Store.'
       Tasks = @('debloat|Limpar Prefetch do Windows', 'debloat|Esvaziar Lixeira', 'maintenance|Limpar Cache de DNS', 'maintenance|Limpar Cache da Microsoft Store (wsreset)') }
    @{ Name = 'Limpeza completa'; Description = 'Rapida + Limpeza de Disco e temporarios (demorado).'
       Tasks = @('debloat|Limpar Prefetch do Windows', 'debloat|Esvaziar Lixeira', 'maintenance|Limpar Cache de DNS', 'maintenance|Limpar Cache da Microsoft Store (wsreset)', 'debloat|Executar Limpeza de Disco Avancada (Demorado)', 'debloat|Limpar Arquivos Temporarios de Instalacao (Demorado)') }
    @{ Name = 'Instalacao basica'; Description = 'Chocolatey, Visual C++ Runtimes, .NET Framework e DirectX.'
       Tasks = @('system|Instalar Gerenciador de Pacotes Chocolatey', 'system|Instalar Microsoft Visual C++ Runtimes', 'system|Instalar .NET Framework (Mais Recente)', 'system|Instalar DirectX') }
    @{ Name = 'Windows em dia'; Description = 'Atualizacoes do Windows + SFC + DISM.'
       Tasks = @('system|Forcar Todas as Atualizacoes do Windows (Vai pedir para reiniciar)', 'maintenance|Verificar Integridade do Sistema (SFC)', 'maintenance|Reparar Imagem do Windows (DISM)') }
    @{ Name = 'Diagnostico'; Description = 'Resumo, AD/Entra ID, versao do Windows e apps.'
       Tasks = @('system|Resumo do Sistema (Modelo, Serial, Windows, RAM, Disco, Uptime)', 'system|Validar integracao com Active Directory / Entra ID (resultado no log)', 'system|Diagnosticar versao do Windows e travas de atualizacao (resultado no log)', 'maintenance|Verificar Novas Versoes de Apps (Chocolatey)') }
    @{ Name = 'Rede e Windows lento'; Description = 'DNS, Winsock e pesquisa do Windows (Iniciar lento).'
       Tasks = @('maintenance|Limpar Cache de DNS', 'maintenance|Redefinir Catalogo Winsock (requer reinicializacao)', 'maintenance|Redefinir Pesquisa do Windows (WebExperience) - Quando menu iniciar estiver lento') }
)

# Botoes de um clique (uma tarefa so)
$script:azQuickButtons = @(
    @{ Title = 'Chocolatey';             Desc = 'Gerenciador de pacotes';  Key = 'system|Instalar Gerenciador de Pacotes Chocolatey' }
    @{ Title = 'DirectX';                Desc = 'Instala/atualiza o DirectX';        Key = 'system|Instalar DirectX' }
    @{ Title = 'Visual C++ Runtimes';    Desc = 'Todos os runtimes';   Key = 'system|Instalar Microsoft Visual C++ Runtimes' }
    @{ Title = '.NET Framework';         Desc = 'Versao mais recente';               Key = 'system|Instalar .NET Framework (Mais Recente)' }
    @{ Title = 'Atualizar apps';         Desc = 'choco upgrade all';                 Key = 'maintenance|Atualizar Todos os Apps (Chocolatey - choco upgrade all)' }
    @{ Title = 'Resumo do sistema';      Desc = 'Modelo, serial, RAM, disco'; Key = 'system|Resumo do Sistema (Modelo, Serial, Windows, RAM, Disco, Uptime)' }
    @{ Title = 'Integracao AD / Entra';  Desc = 'Maquina e usuario: AD ou Entra?'; Key = 'system|Validar integracao com Active Directory / Entra ID (resultado no log)' }
    @{ Title = 'Atualizar o Windows';    Desc = 'Todas as atualizacoes'; Key = 'system|Forcar Todas as Atualizacoes do Windows (Vai pedir para reiniciar)' }
)

function Get-AZTaskCatalog {
    # Todas as tarefas disponiveis nas abas, em ordem: [{Key; Group; GroupLabel; Name; Definition}]
    $list = New-Object System.Collections.Generic.List[object]
    $sources = @(
        @{ Id = 'system';          Label = 'Sistema';       Table = $script:systemTasks }
        @{ Id = 'maintenance';     Label = 'Manutencao';    Table = $script:maintenanceTasks }
        @{ Id = 'personalization'; Label = 'Personalizacao'; Table = $script:personalizationTasks }
        @{ Id = 'debloat';         Label = 'Otimizacao';    Table = $script:debloatTasks }
        @{ Id = 'endpoint';        Label = 'Seguranca';     Table = $script:endpointSecurityTasks }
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
        if ($t -and $t.Name) { $all.Add(@{ Name = "$($t.Name)"; Description = "$($t.Description)"; Tasks = @($t.Tasks); Builtin = $false }) }
    }
    return $all.ToArray()
}

function Resolve-AZTemplateTasks($Keys) {
    # Converte as chaves do template nas tarefas reais (ignora e avisa as que nao existem mais)
    $byKey = @{}
    foreach ($c in (Get-AZTaskCatalog)) { $byKey[$c.Key] = $c }
    $tasks = [System.Collections.ArrayList]::new(); $missing = New-Object System.Collections.Generic.List[string]
    foreach ($k in @($Keys)) {
        if ($byKey.ContainsKey("$k")) { [void]$tasks.Add(@{ Name = $byKey["$k"].Name; Definition = $byKey["$k"].Definition }) }
        else { $missing.Add("$k") }
    }
    return @{ Tasks = $tasks; Missing = $missing.ToArray() }
}

function Invoke-AZTemplate($Template) {
    if (-not $Template) { return }
    if ($script:executionJob -and $script:executionJob.State -eq 'Running') { Update-Status "AVISO: ja existe uma execucao em andamento. Aguarde terminar."; return }
    $r = Resolve-AZTemplateTasks $Template.Tasks
    foreach ($m in $r.Missing) { Update-Status "AVISO: tarefa nao encontrada no template '$($Template.Name)': $m" }
    if ($r.Tasks.Count -eq 0) { [System.Windows.Forms.MessageBox]::Show($form, "Este template nao tem nenhuma tarefa valida.", "Template", "OK", "Warning") | Out-Null; return }
    $names = @($r.Tasks | ForEach-Object { "- $($_.Name)" })
    $shown = ($names | Select-Object -First 12) -join "`n"
    if ($names.Count -gt 12) { $shown += "`n... e mais $($names.Count - 12)" }
    if (-not (Confirm-Action "Executar '$($Template.Name)' ($($r.Tasks.Count) tarefa(s))?`n`n$shown" "Executar template")) { return }
    Update-Status "Template '$($Template.Name)': $($r.Tasks.Count) tarefa(s)."
    Start-Execution -CustomTasks $r.Tasks
}

function New-AZHomeButton($Title, $Desc, $Tag, [int]$W = 300, [int]$H = 84) {
    $b = New-Object System.Windows.Forms.Button
    $b.Size = New-Object System.Drawing.Size($W, $H); $b.Margin = New-Object System.Windows.Forms.Padding(6)
    $b.Text = "$Title`r`n$Desc"; $b.TextAlign = 'MiddleLeft'; $b.Padding = New-Object System.Windows.Forms.Padding(10, 0, 6, 0)
    $b.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $b.Tag = $Tag
    return $b
}

function Build-AZHome {
    $p = $script:homePanel
    if (-not $p) { return }
    $p.SuspendLayout()
    try {
        foreach ($c in @($p.Controls)) { $p.Controls.Remove($c); $c.Dispose() }
        $addHeader = {
            param($text)
            $l = New-Object System.Windows.Forms.Label
            $l.Text = $text; $l.AutoSize = $false; $l.Width = [math]::Max(600, $p.ClientSize.Width - 40); $l.Height = 30
            $l.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
            $l.Margin = New-Object System.Windows.Forms.Padding(6, 10, 6, 2); $l.TextAlign = 'BottomLeft'
            $p.Controls.Add($l); $p.SetFlowBreak($l, $true)
        }
        & $addHeader "Templates de acao  (um clique executa a lista de tarefas)"
        foreach ($t in (Get-AZAllTemplates)) {
            $title = if ($t.Builtin) { $t.Name } else { "$($t.Name)  (meu)" }
            $b = New-AZHomeButton $title $t.Description $t
            $b.Add_Click({ Invoke-AZTemplate $this.Tag })
            $p.Controls.Add($b)
        }
        $p.SetFlowBreak($p.Controls[$p.Controls.Count - 1], $true)

        & $addHeader "Instalar / ajustar agora"
        foreach ($q in $script:azQuickButtons) {
            $b = New-AZHomeButton $q.Title $q.Desc @{ Name = $q.Title; Description = $q.Desc; Tasks = @($q.Key); Builtin = $true } 220 74
            $b.Add_Click({ Invoke-AZTemplate $this.Tag })
            $p.Controls.Add($b)
        }
        $p.SetFlowBreak($p.Controls[$p.Controls.Count - 1], $true)

        & $addHeader "Configurar"
        $bMgr = New-AZHomeButton "Configurar templates..." "Criar, editar, duplicar e excluir seus templates" $null 300 74
        $bMgr.Add_Click({ Show-AZTemplateManager })
        $bNew = New-AZHomeButton "Novo template..." "Escolha as tarefas e salve com um nome" $null 300 74
        $bNew.Add_Click({ if (Show-AZTemplateEditor $null) { Build-AZHome } })
        $p.Controls.AddRange(@($bMgr, $bNew))
    } finally { $p.ResumeLayout($true) }
    Apply-DarkTheme -Control $p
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
    $dlg.Controls.Add((New-AZUiLabel "Descricao:" 15 48 80))
    $ui.Desc = New-Object System.Windows.Forms.TextBox; $ui.Desc.Location = New-Object System.Drawing.Point(100, 48); $ui.Desc.Width = 540; $ui.Desc.MaxLength = 120
    $dlg.Controls.Add($ui.Desc)
    $dlg.Controls.Add((New-AZUiLabel "Marque as tarefas (executam na ordem da lista; use Subir/Descer):" 15 82 640))

    $ui.List = New-Object System.Windows.Forms.CheckedListBox
    $ui.List.Location = New-Object System.Drawing.Point(15, 108); $ui.List.Size = New-Object System.Drawing.Size(540, 400); $ui.List.CheckOnClick = $true
    $ui.Keys = New-Object System.Collections.ArrayList
    $catalog = @(Get-AZTaskCatalog)
    $byKey = @{}; foreach ($c in $catalog) { $byKey[$c.Key] = $c }
    $ordered = New-Object System.Collections.Generic.List[object]
    $chosenKeys = @(); if (-not $isNew) { $chosenKeys = @($Template.Tasks | Where-Object { $byKey.ContainsKey("$_") }) }
    foreach ($k in $chosenKeys) { $ordered.Add(@{ Item = $byKey["$k"]; Checked = $true }) }
    foreach ($c in $catalog) { if ($chosenKeys -notcontains $c.Key) { $ordered.Add(@{ Item = $c; Checked = $false }) } }
    foreach ($o in $ordered) { [void]$ui.List.Items.Add("[$($o.Item.GroupLabel)] $($o.Item.Name)", $o.Checked); [void]$ui.Keys.Add($o.Item.Key) }
    $dlg.Controls.Add($ui.List)
    $bUp = New-AZUiButton "Subir" 565 108 85; $bDown = New-AZUiButton "Descer" 565 142 85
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
        if ($name.Length -lt 2) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Informe um nome (minimo 2 caracteres).", "Template", "OK", "Warning") | Out-Null; return }
        $taken = @(Get-AZAllTemplates | Where-Object { $_.Name -ieq $name -and $_.Name -ine $u.OldName })
        if ($taken.Count -gt 0) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Ja existe um template chamado '$name'.", "Template", "OK", "Warning") | Out-Null; return }
        $keys = @(); for ($i = 0; $i -lt $u.List.Items.Count; $i++) { if ($u.List.GetItemChecked($i)) { $keys += "$($u.Keys[$i])" } }
        if ($keys.Count -eq 0) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Marque pelo menos uma tarefa.", "Template", "OK", "Warning") | Out-Null; return }
        $others = @($script:settings.ActionTemplates | Where-Object { $_ -and $_.Name -ine $u.OldName })
        $mine = @{ Name = $name; Description = $desc; Tasks = $keys }
        # na edicao, o template volta para a mesma posicao
        $all = @(); $placed = $false
        foreach ($t in @($script:settings.ActionTemplates)) { if ($t -and $t.Name -ieq $u.OldName -and $u.OldName) { $all += $mine; $placed = $true } elseif ($t) { $all += $t } }
        if (-not $placed) { $all += $mine }
        if (Save-AZTemplates $all) { $u.Saved = $true; Update-Status "Template salvo: $name ($($keys.Count) tarefa(s))."; Build-AZHome; $u.Dialog.Close() }
        else { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Nao foi possivel salvar as configuracoes.", "Template", "OK", "Error") | Out-Null }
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
    $dlg.Text = "Templates de acao"; $dlg.Size = New-Object System.Drawing.Size(640, 470)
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
        foreach ($t in $u.All) { [void]$u.List.Items.Add($(if ($t.Builtin) { "$($t.Name)   (padrao)" } else { "$($t.Name)   (meu)" })) }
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
        if ($t.Builtin) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Templates padrao nao podem ser editados. Use 'Duplicar' para criar uma copia sua.", "Templates", "OK", "Information") | Out-Null; return }
        if (Show-AZTemplateEditor $t) { & $script:tplMgrRefresh }
    })
    $bDup.Add_Click({
        $u = $script:tplMgr; $i = $u.List.SelectedIndex; if ($i -lt 0) { return }
        $t = $u.All[$i]
        $base = "$($t.Name) (copia)"; $n = $base; $k = 2
        while (@(Get-AZAllTemplates | Where-Object { $_.Name -ieq $n }).Count -gt 0) { $n = "$base $k"; $k++ }
        $copy = @{ Name = $n; Description = "$($t.Description)"; Tasks = @($t.Tasks) }
        if (Save-AZTemplates (@($script:settings.ActionTemplates | Where-Object { $_ }) + $copy)) { & $script:tplMgrRefresh }
    })
    $bDel.Add_Click({
        $u = $script:tplMgr; $i = $u.List.SelectedIndex; if ($i -lt 0) { return }
        $t = $u.All[$i]
        if ($t.Builtin) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Templates padrao nao podem ser excluidos.", "Templates", "OK", "Information") | Out-Null; return }
        if (-not (Confirm-Action "Excluir o template '$($t.Name)'?")) { return }
        if (Save-AZTemplates @($script:settings.ActionTemplates | Where-Object { $_ -and $_.Name -ine $t.Name })) { & $script:tplMgrRefresh }
    })
    $bClose.Add_Click({ $script:tplMgr.Dialog.Close() })
    & $script:tplMgrRefresh
    Apply-DarkTheme -Control $dlg
    [void]$dlg.ShowDialog($form)
    $dlg.Dispose()
}
