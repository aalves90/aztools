# ===================================================================================
# DRIVERS: inventario dos drivers instalados, verificacao de versoes mais novas e download/instalacao
#   Fontes (oficiais): Windows Update (WUA) para localizar/instalar atualizacoes de driver e Catalogo do
#   Microsoft Update para buscar/baixar o pacote (.cab, com conferencia de hash e assinatura).
#   Links para o site do fabricante (OEM e fornecedor do chip) quando o Windows Update nao tem versao nova.
# ===================================================================================
$script:drvMachine = $null
$script:drvInstalled = @()
$script:drvUpdates = @()
$script:drvChecked = $false

# ---------- trabalhos em segundo plano (AUTOSSUFICIENTES: rodam em outro runspace) ----------
$script:drvInventoryWork = {
    $cs = Get-CimInstance Win32_ComputerSystem
    $bios = Get-CimInstance Win32_BIOS
    $list = New-Object System.Collections.Generic.List[object]
    foreach ($d in (Get-CimInstance Win32_PnPSignedDriver | Where-Object { $_.DeviceName -and $_.DriverVersion })) {
        $list.Add([pscustomobject]@{
            Name = "$($d.DeviceName)"; Class = "$($d.DeviceClass)"; Manufacturer = "$($d.Manufacturer)"; Provider = "$($d.DriverProviderName)"
            Version = "$($d.DriverVersion)"; Date = $d.DriverDate; Inf = "$($d.InfName)"; HardwareId = "$($d.HardWareID)"; DeviceId = "$($d.DeviceID)"
        })
    }
    return @{ Machine = @{ Manufacturer = "$($cs.Manufacturer)"; Model = "$($cs.Model)"; Serial = "$($bios.SerialNumber)" }; Drivers = $list.ToArray() }
}

$script:drvWuaSearchWork = {
    $session = New-Object -ComObject Microsoft.Update.Session
    $searcher = $session.CreateUpdateSearcher()
    $res = $searcher.Search("IsInstalled=0 and Type='Driver' and IsHidden=0")
    $out = New-Object System.Collections.Generic.List[object]
    foreach ($u in $res.Updates) {
        $out.Add([pscustomobject]@{
            UpdateId = "$($u.Identity.UpdateID)"; Title = "$($u.Title)"; Manufacturer = "$($u.DriverManufacturer)"; Model = "$($u.DriverModel)"
            Class = "$($u.DriverClass)"; Provider = "$($u.DriverProvider)"; VerDate = [datetime]$u.DriverVerDate
            HardwareId = "$($u.DriverHardwareID)"; SizeMB = [math]::Round($u.MaxDownloadSize / 1MB, 1)
        })
    }
    return $out.ToArray()
}

$script:drvWuaInstallWork = {
    param($ids, $makeRestorePoint)
    $note = ""
    if ($makeRestorePoint) {
        try { Checkpoint-Computer -Description "AZTools - antes de atualizar drivers" -RestorePointType MODIFY_SETTINGS -ErrorAction Stop; $note = "Ponto de restauração criado." }
        catch { $note = "Ponto de restauração NÃO criado: $($_.Exception.Message)" }
    }
    $session = New-Object -ComObject Microsoft.Update.Session
    $searcher = $session.CreateUpdateSearcher()
    $res = $searcher.Search("IsInstalled=0 and Type='Driver' and IsHidden=0")
    $coll = New-Object -ComObject Microsoft.Update.UpdateColl
    foreach ($u in $res.Updates) {
        if ($ids -contains "$($u.Identity.UpdateID)") { if (-not $u.EulaAccepted) { $u.AcceptEula() }; [void]$coll.Add($u) }
    }
    if ($coll.Count -eq 0) { return @{ Ok = $false; Note = $note; Message = "Nenhuma das atualizações selecionadas esta mais disponível no Windows Update."; Items = @() } }
    $dl = $session.CreateUpdateDownloader(); $dl.Updates = $coll; [void]$dl.Download()
    $inst = $session.CreateUpdateInstaller(); $inst.Updates = $coll; $ir = $inst.Install()
    $items = @(); for ($i = 0; $i -lt $coll.Count; $i++) { $items += @{ Title = "$($coll.Item($i).Title)"; Code = [int]$ir.GetUpdateResult($i).ResultCode } }
    return @{ Ok = ([int]$ir.ResultCode -eq 2); ResultCode = [int]$ir.ResultCode; Reboot = [bool]$ir.RebootRequired; Note = $note; Items = $items; Message = "" }
}

$script:drvCatalogSearchWork = {
    param($q)
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}
    $r = Invoke-WebRequest -Uri ("https://www.catalog.update.microsoft.com/Search.aspx?q=" + [uri]::EscapeDataString($q)) -UseBasicParsing -TimeoutSec 40
    $strip = { param($s) (([regex]::Replace("$s", '<[^>]+>', ' ')) -replace '\s+', ' ').Trim() }
    $out = New-Object System.Collections.Generic.List[object]
    foreach ($m in [regex]::Matches($r.Content, '<tr[^>]*id="([0-9a-fA-F\-]{36})_R\d+"[^>]*>(.*?)</tr>', 'Singleline')) {
        $id = $m.Groups[1].Value; $row = $m.Groups[2].Value
        $c = @{}
        foreach ($cm in [regex]::Matches($row, '_C(\d)_R\d+"[^>]*>(.*?)</td>', 'Singleline')) { $c[[int]$cm.Groups[1].Value] = & $strip $cm.Groups[2].Value }
        if (-not $c.ContainsKey(1)) { continue }
        $date = $null; try { $date = [datetime]::ParseExact($c[4], 'M/d/yyyy', [Globalization.CultureInfo]::InvariantCulture) } catch { }
        $out.Add([pscustomobject]@{ UpdateId = $id; Title = $c[1]; Products = $c[2]; Class = $c[3]; Date = $date; Version = $c[5]; Size = ($c[6] -replace '\s*\d{6,}\s*$', '') })
    }
    return $out.ToArray()
}

$script:drvCatalogDownloadWork = {
    param($updateId, $destDir)
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}
    if ($updateId -notmatch '^[0-9a-fA-F\-]{36}$') { throw "Identificador de atualização inválido." }
    $body = 'updateIDs=' + [uri]::EscapeDataString('[{"size":0,"languages":"","uidInfo":"' + $updateId + '","updateID":"' + $updateId + '"}]')
    $r = Invoke-WebRequest -Uri 'https://www.catalog.update.microsoft.com/DownloadDialog.aspx' -Method Post -Body $body -ContentType 'application/x-www-form-urlencoded' -UseBasicParsing -TimeoutSec 40
    $files = @{}
    foreach ($m in [regex]::Matches($r.Content, "downloadInformation\[\d+\]\.files\[(\d+)\]\.(url|fileName|digest)\s*=\s*'([^']*)'")) {
        $i = [int]$m.Groups[1].Value; if (-not $files.ContainsKey($i)) { $files[$i] = @{} }; $files[$i][$m.Groups[2].Value] = $m.Groups[3].Value
    }
    if ($files.Count -eq 0) { throw "O Catálogo não devolveu arquivo para este item." }
    New-Item -Path $destDir -ItemType Directory -Force | Out-Null
    $results = @()
    foreach ($k in ($files.Keys | Sort-Object)) {
        $f = $files[$k]
        if ("$($f.url)" -notmatch '^https://[\w.\-]+\.(windowsupdate\.com|microsoft\.com|delivery\.mp\.microsoft\.com)/') { throw "URL de download fora dos dominios da Microsoft: $($f.url)" }
        $name = ($f.fileName -replace '[\\/:*?"<>|]', '_')
        $path = Join-Path $destDir $name
        $wc = New-Object System.Net.WebClient
        try { $wc.DownloadFile($f.url, $path) } finally { $wc.Dispose() }
        # Conferencia de integridade (SHA1 informado pelo Catalogo) e assinatura digital
        $sha1 = [Convert]::ToBase64String((New-Object System.Security.Cryptography.SHA1Managed).ComputeHash([System.IO.File]::ReadAllBytes($path)))
        $sig = Get-AuthenticodeSignature -FilePath $path
        $results += @{ Path = $path; Name = $name; DigestOk = ("$($f.digest)" -eq $sha1); Signature = "$($sig.Status)"; Signer = "$($sig.SignerCertificate.Subject)" }
    }
    return $results
}

$script:drvPnpInstallWork = {
    param($cab)
    $dir = Join-Path ([System.IO.Path]::GetDirectoryName($cab)) ("extraido_" + [guid]::NewGuid().ToString("N").Substring(0, 8))
    New-Item -Path $dir -ItemType Directory -Force | Out-Null
    $ex = & "$env:SystemRoot\System32\expand.exe" -F:* $cab $dir 2>&1 | Out-String
    $infs = @(Get-ChildItem -Path $dir -Filter *.inf -Recurse -ErrorAction SilentlyContinue)
    if ($infs.Count -eq 0) { return @{ Ok = $false; Output = "Nenhum .inf encontrado no pacote.`n$ex"; Dir = $dir } }
    $out = & "$env:SystemRoot\System32\pnputil.exe" /add-driver (Join-Path $dir '*.inf') /subdirs /install 2>&1 | Out-String
    $code = $LASTEXITCODE
    return @{ Ok = ($code -eq 0 -or $code -eq 3010); Code = $code; Reboot = ($code -eq 3010); Output = $out; Dir = $dir }
}

# ---------- links de fabricante ----------
function Get-AZDriverVendorLink($Row) {
    # Retorna @{ Url; Hint } para a pagina de downloads mais adequada (fornecedor do chip; senao, o fabricante do PC)
    $hw = "$($Row.HardwareId)"
    if ($hw -match 'VEN_([0-9A-Fa-f]{4})') {
        switch ($Matches[1].ToUpper()) {
            '10DE' { return @{ Url = 'https://www.nvidia.com/en-us/drivers/'; Hint = 'NVIDIA' } }
            '1002' { return @{ Url = 'https://www.amd.com/en/support/download/drivers.html'; Hint = 'AMD' } }
            '1022' { return @{ Url = 'https://www.amd.com/en/support/download/drivers.html'; Hint = 'AMD' } }
            '8086' { return @{ Url = 'https://www.intel.com/content/www/us/en/support/detect.html'; Hint = 'Intel Driver & Support Assistant' } }
            '10EC' { return @{ Url = 'https://www.realtek.com/Download'; Hint = 'Realtek' } }
            '14E4' { return @{ Url = 'https://www.broadcom.com/support/download-search'; Hint = 'Broadcom' } }
        }
    }
    $mf = "$($script:drvMachine.Manufacturer)"; $serial = "$($script:drvMachine.Serial)"
    switch -Regex ($mf) {
        'Dell'                 { return @{ Url = "https://www.dell.com/support/home/en-us/product-support/servicetag/$([uri]::EscapeDataString($serial))/drivers"; Hint = 'Dell (pelo Service Tag)' } }
        'HP|Hewlett'           { return @{ Url = 'https://support.hp.com/br-pt/drivers'; Hint = 'HP (número de serie copiado para a área de transferência)'; Copy = $serial } }
        'LENOVO'               { return @{ Url = 'https://pcsupport.lenovo.com/br/pt/'; Hint = 'Lenovo (número de serie copiado)'; Copy = $serial } }
        'ASUS'                 { return @{ Url = 'https://www.asus.com/support/download-center/'; Hint = 'ASUS'; Copy = "$($script:drvMachine.Model)" } }
        'Acer'                 { return @{ Url = 'https://www.acer.com/br-pt/support/drivers-and-manuals'; Hint = 'Acer'; Copy = $serial } }
        'Micro-Star|MSI'       { return @{ Url = 'https://www.msi.com/support/download/'; Hint = 'MSI'; Copy = "$($script:drvMachine.Model)" } }
        'Microsoft'            { return @{ Url = 'https://support.microsoft.com/surface/download-drivers-and-firmware-for-surface-09bb2e09-2a4b-cb69-0951-078a7739e120'; Hint = 'Surface' } }
        'Samsung'              { return @{ Url = 'https://www.samsung.com/br/support/'; Hint = 'Samsung'; Copy = $serial } }
    }
    return @{ Url = 'https://www.catalog.update.microsoft.com/'; Hint = 'Catálogo do Microsoft Update' }
}

function Open-AZUrl([string]$Url) {
    if ($Url -notmatch '^https://') { return }
    try { Start-Process -FilePath "$env:SystemRoot\explorer.exe" -ArgumentList $Url } catch { Update-Status "AVISO: não foi possível abrir $Url ($($_.Exception.Message))" }
}

# ---------- apresentacao ----------
function Get-AZVersionFromText([string]$Text) {
    # titulos do Windows Update/Catalogo trazem a versao no fim ("Intel - Net - 22.250.1.2"): pega a ultima sequencia a.b.c[.d]
    $m = [regex]::Matches("$Text", '\d+(?:\.\d+){2,3}')
    if ($m.Count -gt 0) { return $m[$m.Count - 1].Value }
    return ""
}

function Get-AZDriverUpdateFor($Row) {
    $hw = "$($Row.HardwareId)".ToLower()
    if (-not $hw) { return $null }
    foreach ($u in @($script:drvUpdates)) {
        $uh = "$($u.HardwareId)".ToLower()
        if (-not $uh) { continue }
        if (($hw -eq $uh -or $hw.StartsWith($uh) -or $uh.StartsWith($hw)) -and $u.VerDate -gt $Row.Date) { return $u }
    }
    return $null
}

function Save-AZDriversCache {
    $iso = { param($v) if ($v) { ([datetime]$v).ToString('o') } else { '' } }
    Set-AZCache 'drivers' @{
        Machine = $script:drvMachine; Checked = [bool]$script:drvChecked
        Drivers = @($script:drvInstalled | ForEach-Object { @{ Name = $_.Name; Class = $_.Class; Manufacturer = $_.Manufacturer; Provider = $_.Provider; Version = $_.Version; Date = (& $iso $_.Date); Inf = $_.Inf; HardwareId = $_.HardwareId; DeviceId = $_.DeviceId } })
        Updates = @($script:drvUpdates | ForEach-Object { @{ UpdateId = $_.UpdateId; Title = $_.Title; Manufacturer = $_.Manufacturer; Model = $_.Model; Class = $_.Class; Provider = $_.Provider; VerDate = (& $iso $_.VerDate); HardwareId = $_.HardwareId; SizeMB = $_.SizeMB } })
    }
}

function Restore-AZDriversCache {
    $c = Get-AZCache 'drivers'
    if (-not $c -or -not $c.Data -or @($c.Data.Drivers).Count -eq 0) { return $false }
    $rt = [System.Globalization.DateTimeStyles]::RoundtripKind; $inv = [System.Globalization.CultureInfo]::InvariantCulture
    $dt = { param($s) if ("$s") { [datetime]::Parse("$s", $inv, $rt) } else { $null } }
    $script:drvMachine = @{ Manufacturer = "$($c.Data.Machine.Manufacturer)"; Model = "$($c.Data.Machine.Model)"; Serial = "$($c.Data.Machine.Serial)" }
    $script:drvInstalled = @(@($c.Data.Drivers) | ForEach-Object { [pscustomobject]@{ Name = "$($_.Name)"; Class = "$($_.Class)"; Manufacturer = "$($_.Manufacturer)"; Provider = "$($_.Provider)"; Version = "$($_.Version)"; Date = (& $dt $_.Date); Inf = "$($_.Inf)"; HardwareId = "$($_.HardwareId)"; DeviceId = "$($_.DeviceId)" } })
    $script:drvUpdates = @(@($c.Data.Updates) | Where-Object { $_ } | ForEach-Object { [pscustomobject]@{ UpdateId = "$($_.UpdateId)"; Title = "$($_.Title)"; Manufacturer = "$($_.Manufacturer)"; Model = "$($_.Model)"; Class = "$($_.Class)"; Provider = "$($_.Provider)"; VerDate = (& $dt $_.VerDate); HardwareId = "$($_.HardwareId)"; SizeMB = $_.SizeMB } })
    $script:drvChecked = [bool]$c.Data.Checked
    $script:drvCacheTime = $c.Time
    $script:drvMachineLabel.Text = "$($script:drvMachine.Manufacturer) | $($script:drvMachine.Model) | Serial: $($script:drvMachine.Serial)"
    return $true
}

function Update-AZDriversList {
    $lv = $script:drvList
    if (-not $lv) { return }
    $hideMs = [bool]$script:drvHideMs.Checked
    $onlyUpd = [bool]$script:drvOnlyUpd.Checked
    $now = Get-Date
    $rows = New-Object System.Collections.Generic.List[System.Windows.Forms.ListViewItem]
    $shown = 0; $withUpd = 0; $old = 0
    foreach ($d in ($script:drvInstalled | Sort-Object Class, Name)) {
        # "generico da Microsoft": driver que acompanha o Windows (fornecedor Microsoft ou fabricante "(Standard ...)")
        $isMs = ("$($d.Provider)" -match 'Microsoft' -or "$($d.Manufacturer)" -match 'Microsoft|^\(Standard|^\(Padr')
        if ($hideMs -and $isMs) { continue }
        $upd = if ($script:drvChecked) { Get-AZDriverUpdateFor $d } else { $null }
        $years = if ($d.Date) { [math]::Round(($now - [datetime]$d.Date).TotalDays / 365.25, 1) } else { $null }
        if ($onlyUpd -and -not $upd) { continue }
        $status = if ($upd) { "Atualização disponível: $($upd.VerDate.ToString('dd/MM/yyyy')) ($($upd.SizeMB) MB) - Windows Update" }
                  elseif (-not $script:drvChecked) { "Não verificado" }
                  elseif ($years -ne $null -and $years -gt 3 -and -not $isMs) { "Antigo ($years anos) - confira no fabricante" }
                  else { "Sem atualização no Windows Update" }
        $newVer = ""; $newDate = ""
        if ($upd) { $newVer = Get-AZVersionFromText $upd.Title; if (-not $newVer) { $newVer = "(ver tÃ­tulo)" }; $newDate = $upd.VerDate.ToString('dd/MM/yyyy') }
        $it = New-Object System.Windows.Forms.ListViewItem("$($d.Name)")
        [void]$it.SubItems.Add("$($d.Class)"); [void]$it.SubItems.Add("$($d.Manufacturer)"); [void]$it.SubItems.Add("$($d.Version)")
        [void]$it.SubItems.Add($(if ($d.Date) { ([datetime]$d.Date).ToString('dd/MM/yyyy') } else { '' }))
        [void]$it.SubItems.Add($newVer); [void]$it.SubItems.Add($newDate)
        [void]$it.SubItems.Add($(if ($years -ne $null) { "$years a" } else { '' })); [void]$it.SubItems.Add($status)'
Rep "@('VersÃ£o', 120), @('Data', 85), @('Idade', 60), @('Status', 420)" "@('VersÃ£o atual', 110), @('Data atual', 80), @('VersÃ£o nova', 110), @('Data nova', 80), @('Idade', 55), @('Status', 360)"
# dialogo do catalogo: painel lado a lado
Rep '$ui.List.Size = New-Object System.Drawing.Size(860, 380)' '$ui.List.Size = New-Object System.Drawing.Size(860, 310)'
Rep '    $ui.Status = New-AZUiLabel "" 15 462 860' @'
    # Comparacao lado a lado: instalado x selecionado (para validar antes de baixar)
    $ui.Cmp = New-Object System.Windows.Forms.Label
    $ui.Cmp.Location = New-Object System.Drawing.Point(15, 392); $ui.Cmp.Size = New-Object System.Drawing.Size(860, 66); $ui.Cmp.BorderStyle = 'FixedSingle'
    $ui.Cmp.Font = New-Object System.Drawing.Font("Consolas", 9); $ui.Cmp.Padding = New-Object System.Windows.Forms.Padding(6, 3, 6, 3)
    $ui.Cmp.Text = "Selecione um resultado para comparar com o driver instalado."
    $ui.Status = New-AZUiLabel "" 15 462 860
        $it.Tag = @{ Row = $d; Update = $upd }
        if ($upd) { $it.ForeColor = Get-AZSemanticColor 'Warn'; $withUpd++ }
        elseif ($script:drvChecked -and $years -ne $null -and $years -gt 3 -and -not $isMs) { $it.ForeColor = Get-AZSemanticColor 'Info'; $old++ }
        $rows.Add($it); $shown++
    }
    $lv.BeginUpdate()
    try { $lv.Items.Clear(); $lv.Items.AddRange($rows.ToArray()) } finally { $lv.EndUpdate() }
    $cacheNote = if ($script:drvCacheTime) { " (dados do cache de $(Format-AZCacheTime $script:drvCacheTime); clique em 'Escanear e verificar' para atualizar)" } else { "" }
    $script:drvSummary.Text = "$shown driver(s) exibido(s) de $(@($script:drvInstalled).Count).$cacheNote $(if ($script:drvChecked) { "$withUpd com atualizacao no Windows Update; $old antigo(s) (3+ anos) sem versao nova encontrada." } else { 'Clique em ''Escanear e verificar'' para procurar versoes novas.' })"
}

function Start-AZDriverScan {
    $script:drvBtnScan.Enabled = $false; $script:drvBtnInstall.Enabled = $false
    $script:drvSummary.Text = "Lendo os drivers instalados..."
    Update-Status "Drivers: lendo drivers instalados (pode levar alguns segundos)..."
    Start-AZAsync -Work $script:drvInventoryWork -OnDone {
        param($r)
        $res = $r[0]
        $script:drvMachine = $res.Machine; $script:drvInstalled = @($res.Drivers); $script:drvChecked = $false; $script:drvUpdates = @(); $script:drvCacheTime = $null
        $script:drvMachineLabel.Text = "$($res.Machine.Manufacturer) | $($res.Machine.Model) | Serial: $($res.Machine.Serial)"
        Update-AZDriversList
        Update-Status "Drivers: $(@($script:drvInstalled).Count) drivers lidos. Consultando o Windows Update por versões novas..."
        $script:drvSummary.Text = "Consultando o Windows Update (pode levar de 30 s a 2 min)..."
        Start-AZAsync -Work $script:drvWuaSearchWork -OnDone {
            param($r2)
            $script:drvUpdates = @($r2 | Where-Object { $_ })
            $script:drvChecked = $true
            Save-AZDriversCache
            Update-AZDriversList
            Update-Status "Drivers: Windows Update ofereceu $(@($script:drvUpdates).Count) atualização(oes) de driver."
            $script:drvBtnScan.Enabled = $true; $script:drvBtnInstall.Enabled = $true
        } -OnError {
            param($m)
            $script:drvChecked = $false; Update-AZDriversList
            $script:drvSummary.Text = "Não foi possível consultar o Windows Update: $m"
            Update-Status "AVISO: consulta ao Windows Update falhou: $m"
            $script:drvBtnScan.Enabled = $true; $script:drvBtnInstall.Enabled = $true
        }
    } -OnError {
        param($m)
        $script:drvSummary.Text = "Falha ao ler os drivers: $m"; Update-Status "ERRO ao ler drivers: $m"
        $script:drvBtnScan.Enabled = $true; $script:drvBtnInstall.Enabled = $true
    }
}

function Install-AZDriverUpdates {
    $sel = @($script:drvList.CheckedItems | Where-Object { $_.Tag.Update })
    if ($sel.Count -eq 0) { [System.Windows.Forms.MessageBox]::Show($form, "Marque pelo menos um driver com 'Atualização disponível'.", "Drivers", "OK", "Information") | Out-Null; return }
    $ids = @($sel | ForEach-Object { $_.Tag.Update.UpdateId } | Select-Object -Unique)
    $names = ($sel | Select-Object -First 8 | ForEach-Object { "- $($_.Text)" }) -join "`n"
    if ($sel.Count -gt 8) { $names += "`n... e mais $($sel.Count - 8)" }
    if (-not (Confirm-Action "Instalar $($ids.Count) atualização(oes) de driver pelo Windows Update?`n`n$names`n`nSera criado um ponto de restauração (se o Windows permitir). Algumas atualizações pedem reinício e a tela pode piscar durante a instalação de video/rede.")) { return }
    $script:drvBtnScan.Enabled = $false; $script:drvBtnInstall.Enabled = $false
    $script:drvSummary.Text = "Instalando drivers (baixa e instala; pode demorar vários minutos)..."
    Update-Status "Drivers: instalando $($ids.Count) atualização(oes) pelo Windows Update..."
    Set-AZProgress 0 "Instalando drivers pelo Windows Update" $false $true 100
    $script:progTaskSw = [System.Diagnostics.Stopwatch]::StartNew()
    Start-AZAsync -Work $script:drvWuaInstallWork -ArgumentList @(, $ids) -OnDone {
        param($r)
        Set-AZProgress 100 "Concluído"
        $res = $r[0]
        if ($res.Note) { Update-Status "Drivers: $($res.Note)" }
        if ($res.Message) { Update-Status "Drivers: $($res.Message)" }
        foreach ($i in @($res.Items)) { Update-Status ("   - {0}: {1}" -f $i.Title, $(switch ($i.Code) { 2 { 'instalado' } 3 { 'instalado com avisos' } 4 { 'FALHOU' } 5 { 'cancelado' } default { "código $($i.Code)" } })) }
        if ($res.Reboot) { $script:rebootRequired = $true }
        $txt = if ($res.Ok) { "Atualizações de driver instaladas.$(if ($res.Reboot) { ' E necessario REINICIAR o computador.' })" } else { "A instalação terminou com problemas. $($res.Message)" }
        Update-Status "Drivers: $txt"
        [System.Windows.Forms.MessageBox]::Show($form, "$txt`n`n$($res.Note)", "Drivers", "OK", $(if ($res.Ok) { "Information" } else { "Warning" })) | Out-Null
        $script:drvBtnScan.Enabled = $true; $script:drvBtnInstall.Enabled = $true
        Start-AZDriverScan
    } -OnError {
        param($m)
        Set-AZProgress 100 "Falha" $true
        Update-Status "ERRO ao instalar drivers: $m"
        [System.Windows.Forms.MessageBox]::Show($form, "Falha ao instalar: $m", "Drivers", "OK", "Error") | Out-Null
        $script:drvBtnScan.Enabled = $true; $script:drvBtnInstall.Enabled = $true
    }
}

function Show-AZDriverVendor {
    $it = $script:drvList.SelectedItems | Select-Object -First 1
    if (-not $it) { [System.Windows.Forms.MessageBox]::Show($form, "Selecione um driver na lista.", "Drivers", "OK", "Information") | Out-Null; return }
    $link = Get-AZDriverVendorLink $it.Tag.Row
    if ($link.Copy) { try { [System.Windows.Forms.Clipboard]::SetText("$($link.Copy)"); Update-Status "Drivers: '$($link.Copy)' copiado para a área de transferência." } catch { } }
    Update-Status "Drivers: abrindo página de downloads - $($link.Hint)."
    Open-AZUrl $link.Url
}

function Export-AZDriversCsv {
    if (@($script:drvInstalled).Count -eq 0) { [System.Windows.Forms.MessageBox]::Show($form, "Escaneie os drivers primeiro.", "Drivers", "OK", "Information") | Out-Null; return }
    $file = Join-Path ([Environment]::GetFolderPath('Desktop')) ("Drivers-{0}-{1}.csv" -f $env:COMPUTERNAME, (Get-Date -Format 'yyyyMMdd'))
    $script:drvInstalled | ForEach-Object {
        $u = if ($script:drvChecked) { Get-AZDriverUpdateFor $_ } else { $null }
        [pscustomobject]@{ Dispositivo = $_.Name; Classe = $_.Class; Fabricante = $_.Manufacturer; Versao = $_.Version; Data = $(if ($_.Date) { ([datetime]$_.Date).ToString('yyyy-MM-dd') } else { '' }); INF = $_.Inf; HardwareId = $_.HardwareId; AtualizacaoDisponivel = $(if ($u) { $u.VerDate.ToString('yyyy-MM-dd') } else { '' }) }
    } | Export-Csv -Path $file -NoTypeInformation -Encoding UTF8 -Delimiter ';'
    Update-Status "Drivers: inventário salvo em $file"
    try { Start-Process -FilePath "$env:SystemRoot\explorer.exe" -ArgumentList "/select,`"$file`"" } catch { }
}

function Show-AZDriverCatalog {
    $it = $script:drvList.SelectedItems | Select-Object -First 1
    if (-not $it) { [System.Windows.Forms.MessageBox]::Show($form, "Selecione um driver na lista.", "Drivers", "OK", "Information") | Out-Null; return }
    $row = $it.Tag.Row
    $q = ""
    if ("$($row.HardwareId)" -match '(VEN_[0-9A-Fa-f]{4}&DEV_[0-9A-Fa-f]{4})') { $q = $Matches[1] }
    elseif ("$($row.HardwareId)" -match '(VID_[0-9A-Fa-f]{4}&PID_[0-9A-Fa-f]{4})') { $q = $Matches[1] }
    elseif ($row.HardwareId) { $q = "$($row.HardwareId)" } else { $q = "$($row.Name)" }

    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = "Catálogo do Microsoft Update - $($row.Name)"; $dlg.Size = New-Object System.Drawing.Size(900, 560)
    $dlg.StartPosition = "CenterParent"; $dlg.MinimizeBox = $false; $dlg.ShowInTaskbar = $false; $dlg.TopMost = $true; $dlg.FormBorderStyle = "FixedDialog"; $dlg.MaximizeBox = $false
    $ui = @{ Dialog = $dlg; Row = $row }; $script:drvCat = $ui
    $dlg.Controls.Add((New-AZUiLabel "Buscar:" 15 15 55))
    $ui.Query = New-Object System.Windows.Forms.TextBox; $ui.Query.Location = New-Object System.Drawing.Point(75, 14); $ui.Query.Width = 560; $ui.Query.Text = $q
    $bSearch = New-AZUiButton "Buscar" 650 12 100
    $ui.Info = New-AZUiLabel "Instalado: v$($row.Version) de $(if ($row.Date) { ([datetime]$row.Date).ToString('dd/MM/yyyy') } else { '?' }). Os resultados mais novos que o instalado aparecem em destaque." 15 45 860
    $ui.List = New-Object System.Windows.Forms.ListView
    $ui.List.View = "Details"; $ui.List.FullRowSelect = $true; $ui.List.HideSelection = $false; $ui.List.Location = New-Object System.Drawing.Point(15, 75); $ui.List.Size = New-Object System.Drawing.Size(860, 380)
    foreach ($c in @(@('Título', 380), @('Classe', 120), @('Atualizado', 85), @('Versão', 100), @('Tamanho', 70), @('Comparado ao instalado', 90))) { [void]$ui.List.Columns.Add($c[0], $c[1]) }
    $ui.Status = New-AZUiLabel "" 15 462 860
    $bDown = New-AZUiButton "Baixar selecionado" 15 490 170; $bClose = New-AZUiButton "Fechar" 775 490 100
    $dlg.Controls.AddRange(@($ui.Query, $bSearch, $ui.Info, $ui.List, $ui.Cmp, $ui.Status, $bDown, $bClose))
    $ui.List.Add_SelectedIndexChanged({
        $u = $script:drvCat; $s = $u.List.SelectedItems | Select-Object -First 1
        if (-not $s) { return }
        $x = $s.Tag; $r = $u.Row
        $curD = if ($r.Date) { ([datetime]$r.Date).ToString('dd/MM/yyyy') } else { '?' }
        $newD = if ($x.Date) { $x.Date.ToString('dd/MM/yyyy') } else { '?' }
        $nv = if ("$($x.Version)") { "$($x.Version)" } else { Get-AZVersionFromText $x.Title }
        $w = 22
        $u.Cmp.Text = ("{0,-8}{1,-$w}{2,-14}{3}" -f '', 'VERSÃƒO', 'DATA', 'FABRICANTE/PROVEDOR') + "`n" +
                      ("{0,-8}{1,-$w}{2,-14}{3}" -f 'ATUAL', "$($r.Version)", $curD, "$($r.Provider)") + "`n" +
                      ("{0,-8}{1,-$w}{2,-14}{3}" -f 'NOVO', $nv, $newD, "$($x.Class)")
        $iv = $null; $nvv = $null
        if ([version]::TryParse("$($r.Version)", [ref]$iv) -and [version]::TryParse($nv, [ref]$nvv)) { $u.Cmp.ForeColor = if ($nvv -gt $iv) { Get-AZSemanticColor 'Warn' } else { Get-AZSemanticColor 'Info' } }
    })

    $bSearch.Add_Click({
        $u = $script:drvCat; $u.Status.Text = "Buscando no Catálogo (pode levar alguns segundos)..."; $u.List.Items.Clear()
        Start-AZAsync -Work $script:drvCatalogSearchWork -ArgumentList @($u.Query.Text.Trim()) -OnDone {
            param($r)
            $u = $script:drvCat; $items = @($r | Where-Object { $_ } | Sort-Object { $_.Date } -Descending)
            $instVer = $null; [void][version]::TryParse(("$($u.Row.Version)"), [ref]$instVer)
            $u.List.BeginUpdate()
            foreach ($x in $items) {
                $li = New-Object System.Windows.Forms.ListViewItem("$($x.Title)")
                [void]$li.SubItems.Add("$($x.Class)"); [void]$li.SubItems.Add($(if ($x.Date) { $x.Date.ToString('dd/MM/yyyy') } else { '' })); [void]$li.SubItems.Add("$($x.Version)"); [void]$li.SubItems.Add("$($x.Size)")
                $cmp = ""; $v = $null
                if ([version]::TryParse(("$($x.Version)"), [ref]$v) -and $instVer) { if ($v -gt $instVer) { $cmp = "MAIS NOVO"; $li.ForeColor = Get-AZSemanticColor 'Warn' } elseif ($v -eq $instVer) { $cmp = "igual" } else { $cmp = "mais antigo" } }
                [void]$li.SubItems.Add($cmp); $li.Tag = $x; [void]$u.List.Items.Add($li)
            }
            $u.List.EndUpdate()
            $u.Status.Text = "$($items.Count) resultado(s). Selecione um e clique em 'Baixar selecionado'."
        } -OnError { param($m) $script:drvCat.Status.Text = "Falha na busca: $m" }
    })
    $bDown.Add_Click({
        $u = $script:drvCat; $sel = $u.List.SelectedItems | Select-Object -First 1
        if (-not $sel) { $u.Status.Text = "Selecione um resultado."; return }
        $x = $sel.Tag
        $safe = ($x.Title -replace '[\\/:*?"<>|]', '_'); if ($safe.Length -gt 60) { $safe = $safe.Substring(0, 60) }
        $dest = Join-Path ([Environment]::GetFolderPath('UserProfile')) "Downloads\AZTools-Drivers\$safe"
        $u.Status.Text = "Baixando e conferindo o pacote..."; $u.Dialog.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
        Start-AZAsync -Work $script:drvCatalogDownloadWork -ArgumentList @($x.UpdateId, $dest) -OnDone {
            param($r)
            $u = $script:drvCat; $u.Dialog.Cursor = [System.Windows.Forms.Cursors]::Default
            $files = @($r | Where-Object { $_ })
            $lines = $files | ForEach-Object { "- $($_.Name): hash $(if ($_.DigestOk) { 'OK' } else { 'NAO CONFERE' }) | assinatura $($_.Signature)" }
            $allOk = (@($files | Where-Object { -not $_.DigestOk -or $_.Signature -ne 'Valid' }).Count -eq 0)
            $u.Status.Text = "Baixado em: $(Split-Path $files[0].Path) ($($files.Count) arquivo(s)). $(if ($allOk) { 'Integridade e assinatura OK.' } else { 'ATENCAO: ha arquivo com hash/assinatura invalido.' })"
            Update-Status "Drivers: pacote baixado em $(Split-Path $files[0].Path). $(if ($allOk) { 'Hash e assinatura OK.' } else { 'ATENCAO: verificar hash/assinatura.' })"
            $cab = $files | Where-Object { $_.Name -like '*.cab' } | Select-Object -First 1
            if ($allOk -and $cab -and (Confirm-Action "Pacote baixado e verificado:`n$($lines -join "`n")`n`nInstalar agora com o pnputil?`n(Será criada uma copia extraída ao lado do .cab. Recomenda-se criar um ponto de restauração antes.)")) {
                $u.Status.Text = "Instalando com o pnputil..."; $u.Dialog.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
                Start-AZAsync -Work $script:drvPnpInstallWork -ArgumentList @($cab.Path) -OnDone {
                    param($r2)
                    $u = $script:drvCat; $u.Dialog.Cursor = [System.Windows.Forms.Cursors]::Default; $p = $r2[0]
                    foreach ($l in ("$($p.Output)" -split "`r?`n")) { if ($l.Trim()) { Update-Status "   pnputil: $l" } }
                    if ($p.Reboot) { $script:rebootRequired = $true }
                    $u.Status.Text = $(if ($p.Ok) { "Driver instalado.$(if ($p.Reboot) { ' Reinicie o computador.' })" } else { "pnputil terminou com código $($p.Code). Veja o log." })
                    Start-AZDriverScan
                } -OnError { param($m) $script:drvCat.Dialog.Cursor = [System.Windows.Forms.Cursors]::Default; $script:drvCat.Status.Text = "Falha: $m" }
            } else {
                if (-not $allOk) { [System.Windows.Forms.MessageBox]::Show($u.Dialog, "Hash ou assinatura não conferem. NÃO instale esse arquivo.`n`n$($lines -join "`n")", "Drivers", "OK", "Warning") | Out-Null }
                try { Start-Process -FilePath "$env:SystemRoot\explorer.exe" -ArgumentList "`"$(Split-Path $files[0].Path)`"" } catch { }
            }
        } -OnError { param($m) $script:drvCat.Dialog.Cursor = [System.Windows.Forms.Cursors]::Default; $script:drvCat.Status.Text = "Falha no download: $m" }
    })
    $bClose.Add_Click({ $script:drvCat.Dialog.Close() })
    Apply-DarkTheme -Control $dlg
    [void]$dlg.ShowDialog($form)
    $dlg.Dispose()
}

function Build-AZDriversTab {
    $page = $script:driversTabPage
    if (-not $page) { return }
    $top = New-Object System.Windows.Forms.Panel; $top.Dock = "Top"; $top.Height = 112
    $script:drvMachineLabel = New-Object System.Windows.Forms.Label
    $script:drvMachineLabel.Location = New-Object System.Drawing.Point(10, 8); $script:drvMachineLabel.AutoSize = $true
    $script:drvMachineLabel.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold); $script:drvMachineLabel.Text = "Computador: (clique em Escanear)"
    $script:drvBtnScan = New-AZUiButton "Escanear e verificar" 10 38 170
    $script:drvBtnInstall = New-AZUiButton "Instalar selecionados" 188 38 170
    $bCat = New-AZUiButton "Catálogo Microsoft..." 366 38 170
    $bVendor = New-AZUiButton "Site do fabricante" 544 38 170
    $bCsv = New-AZUiButton "Exportar CSV" 722 38 130
    foreach ($b in @($script:drvBtnScan, $script:drvBtnInstall, $bCat, $bVendor, $bCsv)) { $b.Height = 30 }
    $script:drvHideMs = New-Object System.Windows.Forms.CheckBox; $script:drvHideMs.Text = "Ocultar drivers genéricos da Microsoft"; $script:drvHideMs.Checked = $true
    $script:drvHideMs.Location = New-Object System.Drawing.Point(10, 76); $script:drvHideMs.Width = 280
    $script:drvOnlyUpd = New-Object System.Windows.Forms.CheckBox; $script:drvOnlyUpd.Text = "Mostrar só com atualização disponível"
    $script:drvOnlyUpd.Location = New-Object System.Drawing.Point(300, 76); $script:drvOnlyUpd.Width = 280
    $top.Controls.AddRange(@($script:drvMachineLabel, $script:drvBtnScan, $script:drvBtnInstall, $bCat, $bVendor, $bCsv, $script:drvHideMs, $script:drvOnlyUpd))

    $script:drvSummary = New-Object System.Windows.Forms.Label; $script:drvSummary.Dock = "Bottom"; $script:drvSummary.Height = 40; $script:drvSummary.TextAlign = "MiddleLeft"
    $script:drvSummary.Padding = New-Object System.Windows.Forms.Padding(8, 0, 0, 0)
    $script:drvSummary.Text = "Clique em 'Escanear e verificar'. Fontes: Windows Update e Catálogo do Microsoft Update; para chip/fabricante use 'Site do fabricante'."

    $lv = New-Object System.Windows.Forms.ListView
    $lv.Dock = "Fill"; $lv.View = "Details"; $lv.FullRowSelect = $true; $lv.CheckBoxes = $true; $lv.HideSelection = $false; $lv.GridLines = $true
    foreach ($c in @(@('Dispositivo', 270), @('Classe', 100), @('Fabricante', 160), @('Versão', 120), @('Data', 85), @('Idade', 60), @('Status', 420))) { [void]$lv.Columns.Add($c[0], $c[1]) }
    $script:drvList = $lv
    # so quem tem atualizacao disponivel pode ser marcado
    $lv.Add_ItemCheck({ param($s, $e) $it = $s.Items[$e.Index]; if ($e.NewValue -eq [System.Windows.Forms.CheckState]::Checked -and -not $it.Tag.Update) { $e.NewValue = [System.Windows.Forms.CheckState]::Unchecked } })
    $lv.Add_DoubleClick({ Show-AZDriverVendor })
    $page.Controls.Add($lv); $page.Controls.Add($script:drvSummary); $page.Controls.Add($top)

    $script:drvBtnScan.Add_Click({ Start-AZDriverScan })
    $script:drvBtnInstall.Add_Click({ Install-AZDriverUpdates })
    $bCat.Add_Click({ Show-AZDriverCatalog })
    $bVendor.Add_Click({ Show-AZDriverVendor })
    $bCsv.Add_Click({ Export-AZDriversCsv })
    $script:drvHideMs.Add_CheckedChanged({ Update-AZDriversList })
    $script:drvOnlyUpd.Add_CheckedChanged({ Update-AZDriversList })
    Apply-DarkTheme -Control $page
    if (Restore-AZDriversCache) { Update-AZDriversList }   # abre ja com o ultimo resultado (cache)
}
