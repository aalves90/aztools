# ===================================================================================
# Aba Conformidade: checklist do que deve estar instalado/configurado neste computador
# (Teams, VoIP, antivirus...) e se o Windows esta em dia. Valida e mostra OK / ATENCAO / FALHA.
# ===================================================================================

# Itens prontos. Type 'app' = programa instalado (Match e uma expressao regular sobre o nome); Type 'sys' = verificacao do Windows.
function Get-AZComplianceCatalog {
    return @(
        @{ Id = 'app:teams';    Type = 'app'; Name = 'Microsoft Teams';            Match = '^(?!.*Add-in)(Microsoft Teams|MSTeams|Teams Machine-Wide)'; Choco = 'microsoft-teams-new-bootstrapper' }
        @{ Id = 'app:voip';     Type = 'app'; Name = 'Softphone / VoIP';           Match = 'softphone|3CX|Zoiper|MicroSIP'; Choco = 'softphone-interno' }
        @{ Id = 'app:edge';     Type = 'app'; Name = 'Microsoft Edge';             Match = '^Microsoft Edge$'; Choco = 'microsoft-edge' }
        @{ Id = 'app:chrome';   Type = 'app'; Name = 'Google Chrome';              Match = 'Google Chrome'; Choco = 'googlechrome' }
        @{ Id = 'app:7zip';     Type = 'app'; Name = '7-Zip';                      Match = '^7-Zip'; Choco = '7zip' }
        @{ Id = 'app:acrobat';  Type = 'app'; Name = 'Adobe Acrobat Reader';       Match = 'Adobe (Acrobat|Reader)'; Choco = 'adobereader' }
        @{ Id = 'app:onedrive'; Type = 'app'; Name = 'Microsoft OneDrive';         Match = 'OneDrive'; Choco = 'onedrive' }
        @{ Id = 'app:office';   Type = 'app'; Name = 'Microsoft 365 / Office';     Match = 'Microsoft 365|Microsoft Office' ; Choco = '' }
        @{ Id = 'app:trend';    Type = 'app'; Name = 'Trend Micro (agente)';       Match = 'Trend Micro|Apex One|Security Agent|Worry-Free'; Choco = '' }
        @{ Id = 'app:anydesk';  Type = 'app'; Name = 'AnyDesk';                    Match = 'AnyDesk'; Choco = 'anydesk.install' }
        @{ Id = 'app:teamv';    Type = 'app'; Name = 'TeamViewer';                 Match = 'TeamViewer'; Choco = 'teamviewer' }
        @{ Id = 'app:zoom';     Type = 'app'; Name = 'Zoom';                       Match = '^Zoom'; Choco = 'zoom' }
        @{ Id = 'app:powerbi';  Type = 'app'; Name = 'Power BI Desktop';           Match = 'Power BI Desktop'; Choco = 'powerbi-desktop' }
        @{ Id = 'app:npp';      Type = 'app'; Name = 'Notepad++';                  Match = 'Notepad\+\+'; Choco = 'notepadplusplus.install' }
        @{ Id = 'sys:winver';     Type = 'sys'; Name = 'Windows na versão-alvo (feature update)'; Match = '' }
        @{ Id = 'sys:lastupdate'; Type = 'sys'; Name = 'Atualização do Windows instalada nos últimos 35 dias'; Match = '' }
        @{ Id = 'sys:pending';    Type = 'sys'; Name = 'Sem atualizações do Windows pendentes'; Match = '' }
        @{ Id = 'sys:reboot';     Type = 'sys'; Name = 'Sem reinicialização pendente'; Match = '' }
        @{ Id = 'sys:wuservice';  Type = 'sys'; Name = 'Serviço do Windows Update habilitado'; Match = '' }
        @{ Id = 'sys:bitlocker';  Type = 'sys'; Name = 'BitLocker ativo no disco C:'; Match = '' }
        @{ Id = 'sys:firewall';   Type = 'sys'; Name = 'Firewall do Windows ligado (todos os perfis)'; Match = '' }
        @{ Id = 'sys:defender';   Type = 'sys'; Name = 'Antivírus com proteção em tempo real'; Match = '' }
        @{ Id = 'sys:tpm';        Type = 'sys'; Name = 'TPM presente e pronto'; Match = '' }
        @{ Id = 'sys:secureboot'; Type = 'sys'; Name = 'Secure Boot ativo'; Match = '' }
    )
}

$script:azCompDefaultName = "Padrão AZCorp"
function Get-AZComplianceLists {
    # lista padrao (fixa) + as do usuario (salvas em settings.json)
    $def = @{ Name = $script:azCompDefaultName; Builtin = $true
              Items = @('app:teams', 'app:voip', 'app:edge', 'app:onedrive', 'app:trend', 'sys:winver', 'sys:lastupdate', 'sys:pending', 'sys:reboot', 'sys:bitlocker', 'sys:firewall', 'sys:defender'); Custom = @() }
    return @(@($def) + @($script:settings.ComplianceLists | Where-Object { $_ }))
}

function Resolve-AZComplianceItems($List) {
    $cat = @{}; foreach ($c in (Get-AZComplianceCatalog)) { $cat[$c.Id] = $c }
    $out = New-Object System.Collections.Generic.List[object]
    foreach ($id in @($List.Items)) { if ($cat.ContainsKey("$id")) { $out.Add($cat["$id"]) } }
    foreach ($cu in @($List.Custom)) {
        if (-not $cu -or -not "$($cu.Name)") { continue }
        $m = if ("$($cu.Match)") { "$($cu.Match)" } else { [regex]::Escape("$($cu.Name)") }
        $out.Add(@{ Id = "custom:$($cu.Name)"; Type = 'app'; Name = "$($cu.Name)"; Match = $m; MinVersion = "$($cu.MinVersion)"; Choco = "$($cu.Choco)" })
    }
    return $out.ToArray()
}

# Trabalho executado em segundo plano (runspace): le o inventario e devolve uma linha por item
$script:azCompWork = {
    param($items, $target)
    $ErrorActionPreference = 'SilentlyContinue'
    $inv = New-Object System.Collections.Generic.List[object]
    foreach ($p in 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*') {
        Get-ItemProperty $p | Where-Object { $_.DisplayName } | ForEach-Object { $inv.Add([pscustomobject]@{ N = "$($_.DisplayName)"; V = "$($_.DisplayVersion)" }) }
    }
    $appx = @(Get-AppxPackage -AllUsers); if ($appx.Count -eq 0) { $appx = @(Get-AppxPackage) }   # -AllUsers exige administrador
    $appx | ForEach-Object { $inv.Add([pscustomobject]@{ N = "$($_.Name)"; V = "$($_.Version)" }) }
    function Get-V($s) { $m = [regex]::Match("$s", '\d+(\.\d+){0,3}'); if (-not $m.Success) { return $null }; $t = $m.Value; if ($t -notmatch '\.') { $t += '.0' }; $v = $null; if ([version]::TryParse($t, [ref]$v)) { return $v }; return $null }
    function Get-Rel($s) { if ("$s" -match '^(\d\d)H([12])$') { return ([int]$Matches[1] * 10 + [int]$Matches[2]) }; return $null }
    function New-CompRow($it, $exp, $found, $status, $detail) { [pscustomobject]@{ Id = $it.Id; Name = $it.Name; Expected = $exp; Found = $found; Status = $status; Detail = $detail; Choco = "$($it.Choco)"; Type = $it.Type } }

    foreach ($it in $items) {
        if ($it.Type -eq 'app') {
            $hits = @($inv | Where-Object { $_.N -match $it.Match })
            $exp = if ($it.MinVersion) { "instalado (>= $($it.MinVersion))" } else { "instalado" }
            if ($hits.Count -eq 0) { New-CompRow $it $exp 'não encontrado' 'FALHA' $(if ($it.Choco) { "Pode ser instalado pelo Chocolatey ($($it.Choco))." } else { 'Instale manualmente.' }); continue }
            $best = $hits | Sort-Object { $v = Get-V $_.V; if ($v) { $v } else { [version]'0.0' } } -Descending | Select-Object -First 1
            $found = "$($best.N) $($best.V)".Trim()
            if ($it.MinVersion) {
                $min = Get-V $it.MinVersion; $cur = Get-V $best.V
                if ($min -and $cur -and $cur -lt $min) { New-CompRow $it $exp $found 'ATENÇÃO' "Versão $($best.V) abaixo da mínima $($it.MinVersion)."; continue }
                if ($min -and -not $cur) { New-CompRow $it $exp $found 'ATENÇÃO' 'Não foi possível ler a versão instalada.'; continue }
            }
            New-CompRow $it $exp $found 'OK' ''
            continue
        }
        switch ($it.Id) {
            'sys:winver' {
                $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
                $cur = "$($cv.DisplayVersion)"; $found = "$cur (build $($cv.CurrentBuild).$($cv.UBR))"
                $a = Get-Rel $cur; $b = Get-Rel $target
                if ($null -eq $a -or $null -eq $b) { New-CompRow $it ">= $target" $found '?' 'Não foi possível comparar a versão.' }
                elseif ($a -ge $b) { New-CompRow $it ">= $target" $found 'OK' '' }
                else { New-CompRow $it ">= $target" $found 'FALHA' "Atualize o recurso do Windows para $target (use 'Atualizar o Windows' na Home)." }
            }
            'sys:lastupdate' {
                $last = $null
                $s = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\Results\Install').LastSuccessTime
                if ($s) { try { $last = [datetime]::Parse("$s", [Globalization.CultureInfo]::InvariantCulture).ToLocalTime() } catch { } }
                if (-not $last) { $h = Get-HotFix | Where-Object { $_.InstalledOn } | Sort-Object InstalledOn -Descending | Select-Object -First 1; if ($h) { $last = [datetime]$h.InstalledOn } }
                if (-not $last) { New-CompRow $it 'até 35 dias' 'sem registro' '?' 'Não há registro de instalação de atualizações.'; continue }
                $age = [int]((Get-Date) - $last).TotalDays
                $st = if ($age -le 35) { 'OK' } elseif ($age -le 70) { 'ATENÇÃO' } else { 'FALHA' }
                New-CompRow $it 'até 35 dias' "há $age dia(s) ($($last.ToString('dd/MM/yyyy')))" $st $(if ($st -ne 'OK') { 'Rode "Windows em dia" na Home.' } else { '' })
            }
            'sys:pending' {
                try {
                    $res = (New-Object -ComObject Microsoft.Update.Session).CreateUpdateSearcher().Search("IsInstalled=0 and IsHidden=0 and Type='Software'")
                    $n = $res.Updates.Count
                    $titles = @(0..([math]::Min($n, 3) - 1) | ForEach-Object { if ($n -gt 0) { $res.Updates.Item($_).Title } }) -join '; '
                    if ($n -eq 0) { New-CompRow $it '0 pendentes' '0 pendentes' 'OK' '' } else { New-CompRow $it '0 pendentes' "$n pendente(s)" 'FALHA' $titles }
                } catch { New-CompRow $it '0 pendentes' 'não verificado' '?' "Falha ao consultar o Windows Update: $($_.Exception.Message)" }
            }
            'sys:reboot' {
                # Sinais confiaveis (os mesmos de Intune/SCCM). PendingFileRenameOperations NAO conta: instaladores (Office, Edge...) deixam
                # milhares de entradas la mesmo sem reinicio pendente, o que gerava falso positivo.
                $pend = (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending') -or (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired') -or (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\PackagesPending')
                New-CompRow $it 'nenhuma' $(if ($pend) { 'reinício pendente' } else { 'nenhuma' }) $(if ($pend) { 'ATENÇÃO' } else { 'OK' }) $(if ($pend) { 'Reinicie o computador.' } else { '' })
            }
            'sys:wuservice' {
                $sv = Get-Service wuauserv
                if (-not $sv) { New-CompRow $it 'habilitado' 'não encontrado' '?' '' }
                elseif ("$($sv.StartType)" -eq 'Disabled') { New-CompRow $it 'habilitado' 'desabilitado' 'FALHA' 'O serviço wuauserv está desabilitado.' }
                else { New-CompRow $it 'habilitado' "$($sv.StartType) / $($sv.Status)" 'OK' '' }
            }
            'sys:bitlocker' {
                $v = Get-CimInstance -Namespace root/cimv2/Security/MicrosoftVolumeEncryption -ClassName Win32_EncryptableVolume -Filter "DriveLetter='C:'" | Select-Object -First 1
                if (-not $v) { New-CompRow $it 'ativo' 'não verificado' '?' 'Sem acesso (execute como administrador) ou recurso indisponível.' }
                elseif ([int]$v.ProtectionStatus -eq 1) { New-CompRow $it 'ativo' 'ativo' 'OK' '' }
                else { New-CompRow $it 'ativo' 'desligado' 'FALHA' 'Disco C: sem proteção do BitLocker.' }
            }
            'sys:firewall' {
                $fw = @(Get-NetFirewallProfile)
                $off = @($fw | Where-Object { -not $_.Enabled } | ForEach-Object { "$($_.Name)" })
                if ($fw.Count -eq 0) { New-CompRow $it 'ligado' 'não verificado' '?' '' }
                elseif ($off.Count -eq 0) { New-CompRow $it 'ligado' 'ligado' 'OK' '' } else { New-CompRow $it 'ligado' "desligado em: $($off -join ', ')" 'FALHA' '' }
            }
            'sys:defender' {
                $mp = Get-MpComputerStatus
                # productState do Security Center: bits 12-15 = estado (1 = ligado), bits 4-7 = assinaturas (0 = em dia)
                $avs = @(Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntiVirusProduct | ForEach-Object {
                    $ps = [int64]$_.productState
                    [pscustomobject]@{ Name = "$($_.displayName)"; On = ((($ps -shr 12) -band 0xF) -eq 1); Old = ((($ps -shr 4) -band 0xF) -ne 0); IsMs = ("$($_.displayName)" -match 'Windows Defender|Microsoft Defender') }
                })
                $third = @($avs | Where-Object { -not $_.IsMs -and $_.On })
                if ($mp -and $mp.RealTimeProtectionEnabled) { New-CompRow $it 'ativo' "Defender ativo (assinaturas: $($mp.AntivirusSignatureLastUpdated.ToString('dd/MM/yyyy')))" 'OK' '' }
                elseif ($third.Count -gt 0) {
                    # Outro antivirus ativo: o Defender se desliga sozinho (esperado), nao e falha
                    $old = @($third | Where-Object { $_.Old })
                    if ($old.Count -gt 0) { New-CompRow $it 'ativo' (($third | ForEach-Object { $_.Name }) -join ', ') 'ATENÇÃO' "Antivírus ativo, mas com assinaturas desatualizadas: $(($old | ForEach-Object { $_.Name }) -join ', ')." }
                    else { New-CompRow $it 'ativo' "$(($third | ForEach-Object { $_.Name }) -join ', ') ativo (Defender desligado por conta dele)" 'OK' '' }
                }
                elseif ($avs.Count -gt 0) { New-CompRow $it 'ativo' (($avs | ForEach-Object { $_.Name }) -join ', ') 'FALHA' 'Antivírus registrado, mas desligado.' }
                else { New-CompRow $it 'ativo' 'nenhum ativo' 'FALHA' 'Sem proteção em tempo real.' }
            }
            'sys:tpm' {
                $tp = Get-Tpm
                if (-not $tp) { New-CompRow $it 'pronto' 'não verificado' '?' 'Sem acesso (execute como administrador).' }
                elseif ($tp.TpmPresent -and $tp.TpmReady) { New-CompRow $it 'pronto' 'pronto' 'OK' '' }
                elseif ($tp.TpmPresent) { New-CompRow $it 'pronto' 'presente, não pronto' 'ATENÇÃO' '' } else { New-CompRow $it 'pronto' 'ausente' 'FALHA' '' }
            }
            'sys:secureboot' {
                try { if (Confirm-SecureBootUEFI -ErrorAction Stop) { New-CompRow $it 'ativo' 'ativo' 'OK' '' } else { New-CompRow $it 'ativo' 'desligado' 'FALHA' '' } }
                catch { New-CompRow $it 'ativo' 'não suportado/legado' '?' "$($_.Exception.Message)" }
            }
            default { New-CompRow $it '' '' '?' 'Verificação desconhecida.' }
        }
    }
}

$script:compResults = @()
$script:compBusy = $false

function Get-AZCompActiveList {
    $name = "$($script:compCombo.SelectedItem)"
    return (Get-AZComplianceLists | Where-Object { $_.Name -eq $name } | Select-Object -First 1)
}

# ----- Score de conformidade (0 a 100) mostrado na Home -----
# OK = 1 ponto, ATENCAO = meio ponto, FALHA = 0; itens "nao verificados" (?) ficam fora da conta.
function Get-AZComplianceScore {
    $res = @($script:compResults)
    if ($res.Count -eq 0) { return $null }
    $ok = @($res | Where-Object { $_.Status -eq 'OK' }).Count
    $warn = @($res | Where-Object { $_.Status -eq 'ATENÇÃO' }).Count
    $fail = @($res | Where-Object { $_.Status -eq 'FALHA' }).Count
    $unk = $res.Count - $ok - $warn - $fail
    $den = $ok + $warn + $fail
    $score = if ($den -eq 0) { 0 } else { [int][math]::Round(100.0 * ($ok + 0.5 * $warn) / $den) }
    return @{ Score = $score; Ok = $ok; Warn = $warn; Fail = $fail; Unk = $unk; Total = $res.Count }
}

function Get-AZScoreColor([int]$Score) {
    if ($Score -ge 90) { return (Get-AZSemanticColor 'Ok') }
    if ($Score -ge 70) { return (Get-AZSemanticColor 'Warn') }
    return (Get-AZSemanticColor 'Bad')
}

function New-AZScoreCard {
    $card = New-Object System.Windows.Forms.Panel
    $card.Name = 'AZHomeScore'; $card.Height = 96; $card.Margin = New-Object System.Windows.Forms.Padding(6, 4, 6, 6)
    $card.BorderStyle = 'FixedSingle'
    $num = New-Object System.Windows.Forms.Label; $num.Tag = 'AZScoreNum'; $num.AutoSize = $false; $num.Location = New-Object System.Drawing.Point(10, 6); $num.Size = New-Object System.Drawing.Size(268, 58)
    $num.Font = New-Object System.Drawing.Font("Segoe UI", 30, [System.Drawing.FontStyle]::Bold); $num.TextAlign = 'MiddleLeft'; $num.Text = "--/100"
    $txt = New-Object System.Windows.Forms.Label; $txt.Tag = 'AZScoreText'; $txt.AutoSize = $false; $txt.AutoEllipsis = $true; $txt.Location = New-Object System.Drawing.Point(288, 8)
    $txt.Font = New-Object System.Drawing.Font("Segoe UI", 9.5); $txt.Height = 54; $txt.Text = "Avaliando..."
    $bar = New-Object System.Windows.Forms.Panel; $bar.Tag = 'AZScoreBar'; $bar.Height = 12; $bar.Left = 10; $bar.Top = 72
    $bar.Add_Paint({
        param($s, $e)
        $g = $e.Graphics; $w = $s.ClientSize.Width; $h = $s.ClientSize.Height
        $track = [System.Drawing.Color]::FromArgb(70, $script:themeColors.Foreground)
        $b1 = New-Object System.Drawing.SolidBrush($track); $g.FillRectangle($b1, 0, 0, $w, $h); $b1.Dispose()
        $st = $s.Parent.Tag
        if ($st -is [hashtable] -and $st.Score -ge 0) {
            $b2 = New-Object System.Drawing.SolidBrush((Get-AZScoreColor ([int]$st.Score))); $g.FillRectangle($b2, 0, 0, [int]($w * $st.Score / 100.0), $h); $b2.Dispose()
        }
    })
    $b1 = New-Object System.Windows.Forms.Button; $b1.Text = "Reavaliar"; $b1.Tag = 'AZScoreBtn'; $b1.Size = New-Object System.Drawing.Size(84, 24)
    $b1.Add_Click({ Start-AZComplianceCheck })
    $b2 = New-Object System.Windows.Forms.Button; $b2.Text = "Detalhes"; $b2.Tag = 'AZScoreBtn'; $b2.Size = New-Object System.Drawing.Size(84, 24)
    $b2.Add_Click({ try { $tabControl.SelectedTab = $script:complianceTabPage } catch { } })
    $card.Controls.AddRange(@($num, $txt, $bar, $b1, $b2))
    $card.Tag = @{ Score = -1 }
    return $card
}

function Update-AZScoreCardLayout($card, [int]$avail) {
    $card.Width = [math]::Max(300, $avail - 12)
    $cw = $card.ClientSize.Width
    foreach ($c in $card.Controls) {
        switch ("$($c.Tag)") {
            'AZScoreText' { $c.Width = [math]::Max(80, $cw - 288 - 100) }
            'AZScoreBar'  { $c.Width = [math]::Max(80, $cw - 20 - 94) }
            'AZScoreBtn'  { $c.Left = $cw - 92 }
        }
    }
    $by = 8; foreach ($b in @($card.Controls | Where-Object { $_.Tag -eq 'AZScoreBtn' })) { $b.Top = $by; $by += 30 }
}

function Update-AZHomeScoreCard {
    $p = $script:homePanel; if (-not $p) { return }
    $card = $p.Controls | Where-Object { $_.Name -eq 'AZHomeScore' } | Select-Object -First 1
    if (-not $card) { return }
    $num = $card.Controls | Where-Object { $_.Tag -eq 'AZScoreNum' } | Select-Object -First 1
    $txt = $card.Controls | Where-Object { $_.Tag -eq 'AZScoreText' } | Select-Object -First 1
    $bar = $card.Controls | Where-Object { $_.Tag -eq 'AZScoreBar' } | Select-Object -First 1
    $rerun = $card.Controls | Where-Object { $_.Text -eq 'Reavaliar' } | Select-Object -First 1
    $sc = Get-AZComplianceScore
    if ($rerun) { $rerun.Enabled = -not $script:compBusy }
    if ($script:compBusy -and -not $sc) {
        $card.Tag = @{ Score = -1 }; $num.Text = "--/100"; $num.ForeColor = Get-AZSemanticColor 'Muted'
        $txt.Text = "Avaliando conformidade em segundo plano...`nVocê pode usar o programa normalmente."; $txt.ForeColor = $script:themeColors.Foreground
    } elseif (-not $sc) {
        $card.Tag = @{ Score = -1 }; $num.Text = "--/100"; $num.ForeColor = Get-AZSemanticColor 'Muted'
        $txt.Text = "Ainda não avaliado. Clique em 'Reavaliar'."; $txt.ForeColor = $script:themeColors.Foreground
    } else {
        $card.Tag = @{ Score = $sc.Score }
        $col = Get-AZScoreColor $sc.Score
        $num.Text = "$($sc.Score)/100"; $num.ForeColor = $col
        $lbl = if ($sc.Score -ge 90) { "Em conformidade" } elseif ($sc.Score -ge 70) { "Atenção: alguns itens precisam de ajuste" } else { "Fora de conformidade" }
        $when = if ($script:compRunTime) { "  |  avaliado às $($script:compRunTime.ToString('HH:mm'))" } else { "" }
        $txt.Text = "$lbl$(if ($script:compBusy) { '  (reavaliando...)' })`n$($sc.Ok) OK, $($sc.Warn) atenção, $($sc.Fail) falha(s)$(if ($sc.Unk) { ", $($sc.Unk) não verificado(s)" }) de $($sc.Total) itens$when"
        $txt.ForeColor = $script:themeColors.Foreground
    }
    if ($bar) { $bar.Invalidate() }
}

function Update-AZComplianceView {
    $lv = $script:compList; if (-not $lv) { return }
    $lv.BeginUpdate(); $lv.Items.Clear()
    $ok = 0; $fail = 0; $warn = 0; $unk = 0
    foreach ($r in @($script:compResults)) {
        $it = New-Object System.Windows.Forms.ListViewItem("$($r.Name)")
        [void]$it.SubItems.Add("$($r.Expected)"); [void]$it.SubItems.Add("$($r.Found)"); [void]$it.SubItems.Add("$($r.Status)"); [void]$it.SubItems.Add("$($r.Detail)")
        switch ("$($r.Status)") {
            'OK'      { $ok++;   $it.ForeColor = Get-AZSemanticColor 'Ok' }
            'FALHA'   { $fail++; $it.ForeColor = Get-AZSemanticColor 'Bad' }
            'ATENÇÃO' { $warn++; $it.ForeColor = Get-AZSemanticColor 'Warn' }
            default   { $unk++;  $it.ForeColor = Get-AZSemanticColor 'Info' }
        }
        $it.Tag = $r; [void]$lv.Items.Add($it)
    }
    $lv.EndUpdate()
    try { Update-AZHomeScoreCard } catch { }
    $tot = @($script:compResults).Count
    if ($tot -eq 0) { $script:compSummary.Text = "Escolha um checklist e clique em 'Validar agora'."; return }
    $pct = (Get-AZComplianceScore).Score
    $script:compSummary.Text = "$tot itens: $ok OK, $warn atenção, $fail falha(s)$(if ($unk) { ", $unk não verificado(s)" })  |  score de conformidade: $pct/100"
    $script:compSummary.ForeColor = if ($fail -gt 0) { Get-AZSemanticColor 'Bad' } elseif ($warn -gt 0) { Get-AZSemanticColor 'Warn' } else { Get-AZSemanticColor 'Ok' }
}

function Start-AZComplianceCheck([switch]$Silent) {
    if ($script:compBusy) { return }
    $list = Get-AZCompActiveList
    if (-not $list) { return }
    $items = @(Resolve-AZComplianceItems $list)
    if ($items.Count -eq 0) { if (-not $Silent) { [System.Windows.Forms.MessageBox]::Show($form, "Este checklist não tem itens. Use 'Editar checklist...'.", "Conformidade", "OK", "Information") | Out-Null }; return }
    $script:compBusy = $true; $script:compBtnRun.Enabled = $false
    try { Update-AZHomeScoreCard } catch { }
    $script:compSummary.ForeColor = $script:themeColors.Foreground
    $script:compSummary.Text = "Validando $($items.Count) item(ns) (a consulta ao Windows Update pode levar até 1 minuto)..."
    Update-Status "Conformidade: validando '$($list.Name)' ($($items.Count) itens)..."
    $target = "$($script:config.TargetReleaseVersion)"
    Start-AZAsync -Work $script:azCompWork -ArgumentList @($items, $target) -OnDone {
        param($r)
        $script:compBusy = $false; $script:compBtnRun.Enabled = $true
        $script:compResults = @($r | Where-Object { $_ })
        $script:compRunTime = Get-Date
        Update-AZComplianceView
        $bad = @($script:compResults | Where-Object { $_.Status -eq 'FALHA' }).Count
        Update-Status "Conformidade: $(@($script:compResults).Count) itens validados, $bad falha(s)."
        $script:compBtnFix.Enabled = (@($script:compResults | Where-Object { $_.Status -eq 'FALHA' -and $_.Type -eq 'app' -and $_.Choco }).Count -gt 0)
    } -OnError {
        param($m)
        $script:compBusy = $false; $script:compBtnRun.Enabled = $true
        $script:compSummary.Text = "Falha na validação: $m"; try { Update-AZHomeScoreCard } catch { }; Update-Status "ERRO na validação de conformidade: $m"
    }
}

function Install-AZComplianceMissing {
    $missing = @($script:compResults | Where-Object { $_.Status -eq 'FALHA' -and $_.Type -eq 'app' -and $_.Choco })
    if ($missing.Count -eq 0) { return }
    $tasks = [System.Collections.ArrayList]::new()
    foreach ($m in $missing) {
        $act = [scriptblock]::Create("Install-App -appInfo @{Name=$(ConvertTo-PSLiteral $m.Name); ChocoPackage=$(ConvertTo-PSLiteral $m.Choco); Executable=''}")
        [void]$tasks.Add(@{ Name = "Instalar $($m.Name)"; Definition = $act })
    }
    $names = ($missing | ForEach-Object { "- $($_.Name)" }) -join "`n"
    if (-not (Confirm-Action "Instalar os itens ausentes pelo Chocolatey?`n`n$names" "Conformidade")) { return }
    Start-Execution -CustomTasks $tasks -Title "Conformidade: instalar ausentes"
}

function Export-AZComplianceCsv {
    if (@($script:compResults).Count -eq 0) { [System.Windows.Forms.MessageBox]::Show($form, "Valide o checklist primeiro.", "Conformidade", "OK", "Information") | Out-Null; return }
    $file = Join-Path ([Environment]::GetFolderPath('Desktop')) ("Conformidade-{0}-{1}.csv" -f $env:COMPUTERNAME, (Get-Date -Format 'yyyyMMdd-HHmm'))
    $script:compResults | ForEach-Object { [pscustomobject]@{ Computador = $env:COMPUTERNAME; Item = $_.Name; Esperado = $_.Expected; Encontrado = $_.Found; Status = $_.Status; Detalhe = $_.Detail } } |
        Export-Csv -Path $file -NoTypeInformation -Encoding UTF8 -Delimiter ';'
    Update-Status "Conformidade: relatório salvo em $file"
    try { Start-Process -FilePath "$env:SystemRoot\explorer.exe" -ArgumentList "/select,`"$file`"" } catch { }
}

function Show-AZComplianceEditor($Existing) {
    # Cria/edita um checklist: marca itens prontos e adiciona programas proprios (nome, regex opcional, versao minima, pacote Chocolatey)
    $ui = @{}
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = $(if ($Existing) { "Editar checklist" } else { "Novo checklist" }); $dlg.Size = New-Object System.Drawing.Size(660, 640)
    $dlg.StartPosition = "CenterParent"; $dlg.FormBorderStyle = "FixedDialog"; $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false; $dlg.TopMost = $true
    $ui.Dialog = $dlg
    $dlg.Controls.Add((New-AZUiLabel "Nome do checklist:" 15 14 130))
    $ui.Name = New-Object System.Windows.Forms.TextBox; $ui.Name.Location = New-Object System.Drawing.Point(150, 14); $ui.Name.Width = 380
    if ($Existing) { $ui.Name.Text = "$($Existing.Name)" }
    $dlg.Controls.Add($ui.Name)
    $dlg.Controls.Add((New-AZUiLabel "Itens a validar:" 15 46 200))
    $ui.Cat = New-Object System.Windows.Forms.CheckedListBox; $ui.Cat.Location = New-Object System.Drawing.Point(15, 70); $ui.Cat.Size = New-Object System.Drawing.Size(615, 270); $ui.Cat.CheckOnClick = $true
    $catalog = @(Get-AZComplianceCatalog); $ui.Catalog = $catalog
    foreach ($c in $catalog) {
        $label = if ($c.Type -eq 'app') { "[Programa] $($c.Name)" } else { "[Windows] $($c.Name)" }
        [void]$ui.Cat.Items.Add($label, [bool]($Existing -and (@($Existing.Items) -contains $c.Id)))
    }
    $dlg.Controls.Add($ui.Cat)
    $dlg.Controls.Add((New-AZUiLabel "Programas próprios (verificados pelo nome na lista de instalados):" 15 346 500))
    $ui.Custom = New-Object System.Windows.Forms.ListBox; $ui.Custom.Location = New-Object System.Drawing.Point(15, 370); $ui.Custom.Size = New-Object System.Drawing.Size(615, 80)
    $ui.CustomData = New-Object System.Collections.ArrayList
    if ($Existing) { foreach ($cu in @($Existing.Custom)) { if ($cu) { [void]$ui.CustomData.Add(@{ Name = "$($cu.Name)"; Match = "$($cu.Match)"; MinVersion = "$($cu.MinVersion)"; Choco = "$($cu.Choco)" }) } } }
    $dlg.Controls.Add($ui.Custom)
    $ui.Refresh = { $u = $script:compEd; $u.Custom.Items.Clear(); foreach ($c in $u.CustomData) { [void]$u.Custom.Items.Add("$($c.Name)   |   versão mín.: $(if ($c.MinVersion) { $c.MinVersion } else { '-' })   |   choco: $(if ($c.Choco) { $c.Choco } else { '-' })") } }
    $script:compEd = $ui
    $y = 458
    $dlg.Controls.Add((New-AZUiLabel "Nome:" 15 $y 50)); $ui.CName = New-Object System.Windows.Forms.TextBox; $ui.CName.Location = New-Object System.Drawing.Point(65, $y); $ui.CName.Width = 170
    $dlg.Controls.Add((New-AZUiLabel "Versão mín.:" 245 $y 80)); $ui.CMin = New-Object System.Windows.Forms.TextBox; $ui.CMin.Location = New-Object System.Drawing.Point(325, $y); $ui.CMin.Width = 90
    $dlg.Controls.Add((New-AZUiLabel "Pacote choco:" 425 $y 90)); $ui.CChoco = New-Object System.Windows.Forms.TextBox; $ui.CChoco.Location = New-Object System.Drawing.Point(515, $y); $ui.CChoco.Width = 115
    $y2 = 488
    $dlg.Controls.Add((New-AZUiLabel "Regex (opcional):" 15 $y2 110)); $ui.CMatch = New-Object System.Windows.Forms.TextBox; $ui.CMatch.Location = New-Object System.Drawing.Point(125, $y2); $ui.CMatch.Width = 300
    $bAdd = New-AZUiButton "Adicionar" 440 ($y2 - 2) 90; $bRem = New-AZUiButton "Remover" 540 ($y2 - 2) 90
    $dlg.Controls.AddRange(@($ui.CName, $ui.CMin, $ui.CChoco, $ui.CMatch, $bAdd, $bRem))
    $hint = New-AZUiLabel "Sem regex, o nome é procurado no nome do programa. Versão mínima e pacote choco são opcionais." 15 516 615
    $dlg.Controls.Add($hint)
    $bSave = New-AZUiButton "Salvar" 430 565 100; $bCancel = New-AZUiButton "Cancelar" 540 565 90
    $dlg.Controls.AddRange(@($bSave, $bCancel)); $dlg.CancelButton = $bCancel
    & $ui.Refresh
    $bAdd.Add_Click({
        $u = $script:compEd; $n = $u.CName.Text.Trim()
        if (-not $n) { return }
        if ($u.CMatch.Text.Trim()) { try { [void][regex]::new($u.CMatch.Text.Trim()) } catch { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "A expressão regular é inválida.", "Checklist", "OK", "Warning") | Out-Null; return } }
        [void]$u.CustomData.Add(@{ Name = $n; Match = $u.CMatch.Text.Trim(); MinVersion = $u.CMin.Text.Trim(); Choco = $u.CChoco.Text.Trim() })
        $u.CName.Clear(); $u.CMatch.Clear(); $u.CMin.Clear(); $u.CChoco.Clear(); & $u.Refresh
    })
    $bRem.Add_Click({ $u = $script:compEd; $i = $u.Custom.SelectedIndex; if ($i -ge 0) { $u.CustomData.RemoveAt($i); & $u.Refresh } })
    $script:compEdResult = $null
    $bSave.Add_Click({
        $u = $script:compEd; $nm = $u.Name.Text.Trim()
        if ($nm.Length -lt 2 -or $nm.Length -gt 40) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Dê um nome ao checklist (2 a 40 caracteres).", "Checklist", "OK", "Warning") | Out-Null; return }
        if ($nm -eq $script:azCompDefaultName) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Esse nome é reservado para o checklist padrão.", "Checklist", "OK", "Warning") | Out-Null; return }
        $ids = @(); for ($i = 0; $i -lt $u.Cat.Items.Count; $i++) { if ($u.Cat.GetItemChecked($i)) { $ids += $u.Catalog[$i].Id } }
        if ($ids.Count -eq 0 -and $u.CustomData.Count -eq 0) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Marque ao menos um item.", "Checklist", "OK", "Warning") | Out-Null; return }
        $script:compEdResult = @{ Name = $nm; Items = $ids; Custom = @($u.CustomData | ForEach-Object { $_ }) }
        $u.Dialog.DialogResult = [System.Windows.Forms.DialogResult]::OK
    })
    Apply-DarkTheme -Control $dlg
    [void]$dlg.ShowDialog($form)
    $res = $script:compEdResult; $script:compEdResult = $null
    return $res
}

function Update-AZComplianceCombo([string]$Select = "") {
    $script:compCombo.Items.Clear()
    foreach ($l in (Get-AZComplianceLists)) { [void]$script:compCombo.Items.Add("$($l.Name)") }
    $want = if ($Select) { $Select } elseif ($script:settings.ComplianceActive) { "$($script:settings.ComplianceActive)" } else { $script:azCompDefaultName }
    $i = $script:compCombo.Items.IndexOf($want); if ($i -lt 0) { $i = 0 }
    $script:compCombo.SelectedIndex = $i
}

function Build-AZComplianceTab {
    $page = $script:complianceTabPage
    if (-not $page) { return }
    $top = New-Object System.Windows.Forms.Panel; $top.Dock = "Top"; $top.Height = 84
    $top.Controls.Add((New-AZUiLabel "Checklist:" 10 10 70))
    $script:compCombo = New-Object System.Windows.Forms.ComboBox; $script:compCombo.DropDownStyle = 'DropDownList'; $script:compCombo.Location = New-Object System.Drawing.Point(82, 11); $script:compCombo.Width = 250
    $script:compBtnRun = New-AZUiButton "Validar agora" 345 8 130
    $bEdit = New-AZUiButton "Editar..." 485 8 90; $bNew = New-AZUiButton "Novo..." 583 8 90; $bDel = New-AZUiButton "Excluir" 681 8 90
    $script:compBtnFix = New-AZUiButton "Instalar ausentes" 10 44 150; $script:compBtnFix.Enabled = $false
    $bCsv = New-AZUiButton "Exportar CSV" 168 44 130
    foreach ($b in @($script:compBtnRun, $bEdit, $bNew, $bDel, $script:compBtnFix, $bCsv)) { $b.Height = 28 }
    $top.Controls.AddRange(@($script:compCombo, $script:compBtnRun, $bEdit, $bNew, $bDel, $script:compBtnFix, $bCsv))
    $script:compSummary = New-Object System.Windows.Forms.Label; $script:compSummary.Dock = "Bottom"; $script:compSummary.Height = 34; $script:compSummary.TextAlign = "MiddleLeft"
    $script:compSummary.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold); $script:compSummary.Padding = New-Object System.Windows.Forms.Padding(8, 0, 0, 0)
    $script:compSummary.Text = "Escolha um checklist e clique em 'Validar agora'."
    $lv = New-Object System.Windows.Forms.ListView
    $lv.Dock = "Fill"; $lv.View = "Details"; $lv.FullRowSelect = $true; $lv.HideSelection = $false; $lv.GridLines = $true
    foreach ($c in @(@('Item', 330), @('Esperado', 130), @('Encontrado', 290), @('Status', 80), @('Detalhe', 420))) { [void]$lv.Columns.Add($c[0], $c[1]) }
    $script:compList = $lv
    $page.Controls.Add($lv); $page.Controls.Add($script:compSummary); $page.Controls.Add($top)
    Update-AZComplianceCombo

    $script:compCombo.Add_SelectedIndexChanged({
        $script:settings.ComplianceActive = "$($script:compCombo.SelectedItem)"; [void](Save-AZSettings)
        $l = Get-AZCompActiveList
        $script:compResults = @(); $script:compBtnFix.Enabled = $false; Update-AZComplianceView
    })
    $script:compBtnRun.Add_Click({ Start-AZComplianceCheck })
    $script:compBtnFix.Add_Click({ Install-AZComplianceMissing })
    $bCsv.Add_Click({ Export-AZComplianceCsv })
    $bNew.Add_Click({
        $r = Show-AZComplianceEditor $null
        if ($r) { $script:settings.ComplianceLists = @(@($script:settings.ComplianceLists) + $r); [void](Save-AZSettings); Update-AZComplianceCombo $r.Name }
    })
    $bEdit.Add_Click({
        $cur = Get-AZCompActiveList
        if (-not $cur) { return }
        if ($cur.Builtin) { Update-Status "O checklist padrão não pode ser editado. Use 'Novo...' para criar o seu (pode marcar os mesmos itens)."; [System.Windows.Forms.MessageBox]::Show($form, "O checklist padrão é fixo. Use 'Novo...' para criar o seu.", "Conformidade", "OK", "Information") | Out-Null; return }
        $r = Show-AZComplianceEditor $cur
        if ($r) {
            $script:settings.ComplianceLists = @(@($script:settings.ComplianceLists) | ForEach-Object { if ($_.Name -eq $cur.Name) { $r } else { $_ } })
            [void](Save-AZSettings); Update-AZComplianceCombo $r.Name
        }
    })
    $bDel.Add_Click({
        $cur = Get-AZCompActiveList
        if (-not $cur -or $cur.Builtin) { return }
        if (-not (Confirm-Action "Excluir o checklist '$($cur.Name)'?" "Conformidade")) { return }
        $script:settings.ComplianceLists = @(@($script:settings.ComplianceLists) | Where-Object { $_.Name -ne $cur.Name })
        [void](Save-AZSettings); Update-AZComplianceCombo
    })
}
