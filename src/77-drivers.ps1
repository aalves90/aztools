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

$script:drvCatMap = @{}
$script:drvCatChecked = $false
$script:drvFlow = $null

$script:drvRestorePointWork = {
    try { Checkpoint-Computer -Description "AZTools - antes de atualizar drivers" -RestorePointType MODIFY_SETTINGS -ErrorAction Stop; return "Ponto de restauração criado." }
    catch { return "Ponto de restauração NÃO criado: $($_.Exception.Message)" }
}

# Busca AUTOMATICA no Catalogo do Microsoft Update por hardware (VEN/DEV ou VID/PID): devolve o pacote mais recente de cada consulta
$script:drvCatalogAutoWork = {
    param($queries)
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}
    $strip = { param($s) (([regex]::Replace("$s", '<[^>]+>', ' ')) -replace '\s+', ' ').Trim() }
    $out = New-Object System.Collections.Generic.List[object]
    foreach ($q in $queries) {
        try {
            $r = Invoke-WebRequest -Uri ("https://www.catalog.update.microsoft.com/Search.aspx?q=" + [uri]::EscapeDataString($q)) -UseBasicParsing -TimeoutSec 30
            $best = $null
            foreach ($m in [regex]::Matches($r.Content, '<tr[^>]*id="([0-9a-fA-F\-]{36})_R\d+"[^>]*>(.*?)</tr>', 'Singleline')) {
                $c = @{}
                foreach ($cm in [regex]::Matches($m.Groups[2].Value, '_C(\d)_R\d+"[^>]*>(.*?)</td>', 'Singleline')) { $c[[int]$cm.Groups[1].Value] = & $strip $cm.Groups[2].Value }
                if (-not $c.ContainsKey(1) -or -not $c.ContainsKey(2)) { continue }
                # so pacotes de Windows 10/11 para este PC (x64); fora servidor, ARM, versoes antigas e Insider
                if ($c[2] -notmatch 'Windows (10|11)' -or "$($c[2]) $($c[1])" -match 'Server|ARM64|Insider|Windows 7|Windows 8') { continue }
                $date = $null; try { $date = [datetime]::ParseExact($c[4], 'M/d/yyyy', [Globalization.CultureInfo]::InvariantCulture) } catch { }
                $cand = [pscustomobject]@{ Query = $q; UpdateId = $m.Groups[1].Value; Title = $c[1]; Products = $c[2]; Class = $c[3]; Date = $date; Version = $c[5]; Size = ($c[6] -replace '\s*\d{6,}\s*$', '') }
                if (-not $best -or ($cand.Date -and (-not $best.Date -or $cand.Date -gt $best.Date))) { $best = $cand }
            }
            if ($best) { $out.Add($best) }
        } catch { }
    }
    return $out.ToArray()
}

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

function Get-AZDriverQuery($Row) {
    # identificador de hardware usado na busca do Catalogo: PCI (VEN/DEV) ou USB (VID/PID)
    $hw = "$($Row.HardwareId)"
    if ($hw -match '(VEN_[0-9A-Fa-f]{4}&DEV_[0-9A-Fa-f]{4})') { return $Matches[1].ToUpper() }
    if ($hw -match '(VID_[0-9A-Fa-f]{4}&PID_[0-9A-Fa-f]{4})') { return $Matches[1].ToUpper() }
    return ""
}

function Get-AZCatalogQueries {
    # drivers de fabricante (nao genericos), sem atualizacao no Windows Update, mais importantes e mais antigos primeiro (max. 40 consultas)
    $order = @{ 'NET' = 0; 'DISPLAY' = 1; 'MEDIA' = 2; 'BLUETOOTH' = 3; 'SYSTEM' = 4; 'CAMERA' = 5; 'IMAGE' = 5; 'SENSOR' = 6; 'SCSIADAPTER' = 7; 'HDC' = 7; 'FIRMWARE' = 8 }
    $rows = New-Object System.Collections.Generic.List[object]
    foreach ($d in @($script:drvInstalled)) {
        if ("$($d.Provider)" -match 'Microsoft' -or "$($d.Manufacturer)" -match 'Microsoft|^\(Standard|^\(Padr') { continue }
        if (Get-AZDriverUpdateFor $d) { continue }
        $q = Get-AZDriverQuery $d; if (-not $q) { continue }
        $k = "$($d.Class)".ToUpper()
        $rows.Add([pscustomobject]@{ Q = $q; Rank = $(if ($order.ContainsKey($k)) { $order[$k] } else { 9 }); Date = $(if ($d.Date) { [datetime]$d.Date } else { [datetime]::MinValue }) })
    }
    return @($rows | Sort-Object Rank, Date | ForEach-Object { $_.Q } | Select-Object -Unique | Select-Object -First 40)
}

function Get-AZCatalogFor($Row) {
    # pacote do Catalogo mais novo que o driver instalado (compara a versao; sem versao comparavel, a data)
    if (-not $script:drvCatChecked) { return $null }
    $q = Get-AZDriverQuery $Row
    if (-not $q -or -not $script:drvCatMap.ContainsKey($q)) { return $null }
    $c = $script:drvCatMap[$q]
    $inst = $null; $new = $null
    if ([version]::TryParse("$($Row.Version)", [ref]$inst) -and [version]::TryParse("$($c.Version)", [ref]$new)) { if ($new -gt $inst) { return $c } else { return $null } }
    if ($c.Date -and $Row.Date -and ([datetime]$c.Date) -gt ([datetime]$Row.Date).AddDays(180)) { return $c }
    return $null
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
        Machine = $script:drvMachine; Checked = [bool]$script:drvChecked; CatChecked = [bool]$script:drvCatChecked
        CatUpdates = @($script:drvCatMap.Values | ForEach-Object { @{ Query = $_.Query; UpdateId = $_.UpdateId; Title = $_.Title; Products = $_.Products; Class = $_.Class; Date = $(if ($_.Date) { ([datetime]$_.Date).ToString('o') } else { '' }); Version = $_.Version; Size = $_.Size } })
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
    $script:drvCatMap = @{}
    foreach ($cu in @($c.Data.CatUpdates | Where-Object { $_ })) { $script:drvCatMap["$($cu.Query)"] = [pscustomobject]@{ Query = "$($cu.Query)"; UpdateId = "$($cu.UpdateId)"; Title = "$($cu.Title)"; Products = "$($cu.Products)"; Class = "$($cu.Class)"; Date = (& $dt $cu.Date); Version = "$($cu.Version)"; Size = "$($cu.Size)" } }
    $script:drvCatChecked = [bool]$c.Data.CatChecked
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
        $cat = if (-not $upd) { Get-AZCatalogFor $d } else { $null }
        $years = if ($d.Date) { [math]::Round(($now - [datetime]$d.Date).TotalDays / 365.25, 1) } else { $null }
        if ($onlyUpd -and -not $upd -and -not $cat) { continue }
        $status = if ($upd) { "Atualização disponível: $($upd.VerDate.ToString('dd/MM/yyyy')) ($($upd.SizeMB) MB) - Windows Update" }
                  elseif ($cat) { "Novo no Catálogo Microsoft$(if ($cat.Date) { " ($($cat.Date.ToString('dd/MM/yyyy')))" }) - instalação automática" }
                  elseif (-not $script:drvChecked) { "Não verificado" }
                  elseif ($years -ne $null -and $years -gt 3 -and -not $isMs) { "Antigo ($years anos) - confira no fabricante" }
                  else { "Sem atualização no Windows Update" }
        $newVer = ""; $newDate = ""
        if ($upd) { $newVer = Get-AZVersionFromText $upd.Title; if (-not $newVer) { $newVer = "(ver título)" }; $newDate = $upd.VerDate.ToString('dd/MM/yyyy') }
        elseif ($cat) { $newVer = $(if ("$($cat.Version)" -match '^\s*(n/a)?\s*$') { "(sem versão)" } else { "$($cat.Version)" }); $newDate = $(if ($cat.Date) { $cat.Date.ToString('dd/MM/yyyy') } else { '' }) }
        $it = New-Object System.Windows.Forms.ListViewItem("$($d.Name)")
        [void]$it.SubItems.Add("$($d.Class)"); [void]$it.SubItems.Add("$($d.Manufacturer)"); [void]$it.SubItems.Add("$($d.Version)")
        [void]$it.SubItems.Add($(if ($d.Date) { ([datetime]$d.Date).ToString('dd/MM/yyyy') } else { '' }))
        [void]$it.SubItems.Add($newVer); [void]$it.SubItems.Add($newDate)
        [void]$it.SubItems.Add($(if ($years -ne $null) { "$years a" } else { '' })); [void]$it.SubItems.Add($status)
        $it.Tag = @{ Row = $d; Update = $upd; Cat = $cat }
        if ($upd -or $cat) { $it.ForeColor = Get-AZSemanticColor 'Warn'; $withUpd++ }
        elseif ($script:drvChecked -and $years -ne $null -and $years -gt 3 -and -not $isMs) { $it.ForeColor = Get-AZSemanticColor 'Info'; $old++ }
        $rows.Add($it); $shown++
    }
    $lv.BeginUpdate()
    try { $lv.Items.Clear(); $lv.Items.AddRange($rows.ToArray()) } finally { $lv.EndUpdate() }
    $cacheNote = if ($script:drvCacheTime) { " (dados do cache de $(Format-AZCacheTime $script:drvCacheTime); clique em 'Escanear e verificar' para atualizar)" } else { "" }
    $script:drvSummary.Text = "$shown driver(s) exibido(s) de $(@($script:drvInstalled).Count).$cacheNote $(if ($script:drvChecked) { "$withUpd com versão nova (Windows Update ou Catálogo Microsoft); $old antigo(s) (3+ anos) sem versao nova encontrada." } else { 'Clique em ''Escanear e verificar'' para procurar versoes novas.' })"
}

$script:drvScanPending = 0
$script:drvScanTimer = $null

function Complete-AZDriverScanPart {
    # chamado quando cada fonte (Windows Update / Catalogo) termina; libera os botoes quando as duas acabam
    $script:drvScanPending = [math]::Max(0, $script:drvScanPending - 1)
    Save-AZDriversCache
    Update-AZDriversList
    if ($script:drvChecked -or $script:drvCatChecked) { $script:drvBtnInstall.Enabled = $true }
    if ($script:drvScanPending -eq 0) {
        $script:drvBtnScan.Enabled = $true
        if ($script:drvScanTimer) { $script:drvScanTimer.Stop() }
    }
}

function Start-AZDriverScan {
    $script:drvBtnScan.Enabled = $false; $script:drvBtnInstall.Enabled = $false
    $script:drvSummary.Text = "Lendo os drivers instalados..."
    Update-Status "Drivers: lendo drivers instalados (pode levar alguns segundos)..."
    Start-AZAsync -Work $script:drvInventoryWork -OnDone {
        param($r)
        $res = $r[0]
        $script:drvMachine = $res.Machine; $script:drvInstalled = @($res.Drivers); $script:drvChecked = $false; $script:drvUpdates = @(); $script:drvCacheTime = $null
        $script:drvCatMap = @{}; $script:drvCatChecked = $false
        $script:drvMachineLabel.Text = "$($res.Machine.Manufacturer) | $($res.Machine.Model) | Serial: $($res.Machine.Serial)"
        Update-AZDriversList
        $qs = @(Get-AZCatalogQueries)
        $script:drvScanPending = 2
        $script:drvSummary.Text = "Consultando o Windows Update e o Catálogo da Microsoft em paralelo (de 1 a 3 min)..."
        Update-Status "Drivers: $(@($script:drvInstalled).Count) drivers lidos. Consultando Windows Update e Catálogo ($($qs.Count) dispositivos) em paralelo..."
        # se uma das fontes travar (o Windows Update as vezes demora muito), libera os botoes depois de 5 min
        if (-not $script:drvScanTimer) {
            $script:drvScanTimer = New-Object System.Windows.Forms.Timer; $script:drvScanTimer.Interval = 300000
            $script:drvScanTimer.Add_Tick({
                $script:drvScanTimer.Stop()
                if ($script:drvScanPending -gt 0) {
                    $script:drvScanPending = 0; $script:drvBtnScan.Enabled = $true
                    Update-Status "AVISO: uma das consultas de drivers está demorando muito; os resultados disponíveis já foram mostrados."
                }
            })
        }
        $script:drvScanTimer.Stop(); $script:drvScanTimer.Start()

        Start-AZAsync -Work $script:drvWuaSearchWork -OnDone {
            param($r2)
            $script:drvUpdates = @($r2 | Where-Object { $_ })
            $script:drvChecked = $true
            Update-Status "Drivers: Windows Update ofereceu $(@($script:drvUpdates).Count) atualização(oes) de driver."
            Complete-AZDriverScanPart
        } -OnError {
            param($m)
            Update-Status "AVISO: consulta ao Windows Update falhou: $m"
            Complete-AZDriverScanPart
        }

        if ($qs.Count -eq 0) { $script:drvCatChecked = $true; Complete-AZDriverScanPart }
        else {
            Start-AZAsync -Work $script:drvCatalogAutoWork -ArgumentList @(, $qs) -OnDone {
                param($r3)
                foreach ($x in @($r3 | Where-Object { $_ })) { $script:drvCatMap["$($x.Query)"] = $x }
                $script:drvCatChecked = $true
                Update-Status "Drivers: o Catálogo retornou pacotes para $($script:drvCatMap.Count) dispositivo(s); os mais novos que o instalado aparecem marcáveis."
                Complete-AZDriverScanPart
            } -OnError {
                param($m)
                Update-Status "AVISO: busca no Catálogo falhou: $m"
                Complete-AZDriverScanPart
            }
        }
    } -OnError {
        param($m)
        $script:drvSummary.Text = "Falha ao ler os drivers: $m"; Update-Status "ERRO ao ler drivers: $m"
        $script:drvBtnScan.Enabled = $true; $script:drvBtnInstall.Enabled = $true
    }
}

function Install-AZDriverUpdates {
    # Instala TUDO que estiver marcado: Windows Update (WUA) e pacotes do Catalogo (baixa, confere hash/assinatura e instala com pnputil)
    $checked = @($script:drvList.CheckedItems)
    $wua = @($checked | Where-Object { $_.Tag.Update })
    $cat = @($checked | Where-Object { -not $_.Tag.Update -and $_.Tag.Cat })
    if (($wua.Count + $cat.Count) -eq 0) { [System.Windows.Forms.MessageBox]::Show($form, "Marque pelo menos um driver que tenha versão nova (coluna 'Versão nova').", "Drivers", "OK", "Information") | Out-Null; return }
    $ids = @($wua | ForEach-Object { $_.Tag.Update.UpdateId } | Select-Object -Unique)
    $catItems = @($cat | Group-Object { $_.Tag.Cat.UpdateId } | ForEach-Object { $f = $_.Group[0]; @{ Name = "$($f.Text)"; Cat = $f.Tag.Cat; Row = $f.Tag.Row } })
    $all = @($wua) + @($cat)
    $names = ($all | Select-Object -First 8 | ForEach-Object { "- $($_.Text)" }) -join "`n"
    if ($all.Count -gt 8) { $names += "`n... e mais $($all.Count - 8)" }
    $how = @(); if ($ids.Count -gt 0) { $how += "$($ids.Count) pelo Windows Update" }; if ($catItems.Count -gt 0) { $how += "$($catItems.Count) pelo Catálogo da Microsoft (baixa o pacote, confere hash e assinatura e instala com o pnputil)" }
    $risky = @($all | Where-Object { "$($_.Tag.Row.Class)" -match 'SCSIAdapter|HDC|Firmware' -or "$($_.Text)" -match 'VMD|RST|NVMe|Storage' })
    $riskNote = if ($risky.Count -gt 0) { "`n`nATENÇÃO: a seleção inclui controlador de armazenamento/firmware ($($risky.Count)). Uma troca errada pode impedir o boot ou pedir a chave do BitLocker: confirme que tem a chave de recuperação e um backup." } else { "" }
    if (-not (Confirm-Action "Instalar agora: $($how -join '; ').`n`n$names`n`nSerá criado um ponto de restauração antes (se o Windows permitir). Alguns drivers pedem reinício e a tela pode piscar durante a instalação de vídeo/rede.$riskNote" "Instalar drivers")) { return }
    $script:drvFlow = @{ Ids = $ids; Items = $catItems; Idx = 0; Reboot = $false; Ok = 0; Fail = 0 }
    $script:drvBtnScan.Enabled = $false; $script:drvBtnInstall.Enabled = $false
    $script:drvSummary.Text = "Instalando drivers (baixa e instala; pode demorar vários minutos)..."
    Update-Status "Drivers: instalando $($ids.Count) pelo Windows Update e $($catItems.Count) pelo Catálogo..."
    Set-AZProgress 0 "Preparando a instalação de drivers" $false $true 100
    $script:progTaskSw = [System.Diagnostics.Stopwatch]::StartNew()
    Start-AZAsync -Work $script:drvRestorePointWork -OnDone {
        param($r)
        Update-Status "Drivers: $(@($r)[0])"
        Step-AZDriverFlowWua
    } -OnError { param($m) Update-Status "AVISO: ponto de restauração: $m"; Step-AZDriverFlowWua }
}

function Step-AZDriverFlowWua {
    $f = $script:drvFlow
    if (@($f.Ids).Count -eq 0) { Step-AZDriverFlowCat; return }
    Set-AZProgress 5 "Windows Update: baixando e instalando $(@($f.Ids).Count) driver(s)" $false $true 100
    Start-AZAsync -Work $script:drvWuaInstallWork -ArgumentList @(, $f.Ids) -OnDone {
        param($r)
        $f = $script:drvFlow; $res = $r[0]
        if ($res.Message) { Update-Status "Drivers: $($res.Message)" }
        foreach ($i in @($res.Items)) {
            Update-Status ("   - {0}: {1}" -f $i.Title, $(switch ($i.Code) { 2 { 'instalado' } 3 { 'instalado com avisos' } 4 { 'FALHOU' } 5 { 'cancelado' } default { "código $($i.Code)" } }))
            if ($i.Code -in 2, 3) { $f.Ok++ } else { $f.Fail++ }
        }
        if (-not @($res.Items).Count) { $f.Fail += @($f.Ids).Count }
        if ($res.Reboot) { $f.Reboot = $true }
        Step-AZDriverFlowCat
    } -OnError {
        param($m)
        $f = $script:drvFlow; Update-Status "ERRO no Windows Update: $m"; $f.Fail += @($f.Ids).Count
        Step-AZDriverFlowCat
    }
}

function Step-AZDriverFlowCat {
    $f = $script:drvFlow
    $n = @($f.Items).Count
    if ($f.Idx -ge $n) { Complete-AZDriverFlow; return }
    $it = $f.Items[$f.Idx]
    Set-AZProgress (100.0 * $f.Idx / $n) "Catálogo: baixando $($it.Name) ($($f.Idx + 1) de $n)" $false $true (100.0 * ($f.Idx + 1) / $n)
    $safe = ($it.Cat.Title -replace '[\\/:*?"<>|]', '_'); if ($safe.Length -gt 60) { $safe = $safe.Substring(0, 60) }
    $dest = Join-Path ([Environment]::GetFolderPath('UserProfile')) "Downloads\AZTools-Drivers\$safe"
    Update-Status "Drivers: baixando '$($it.Cat.Title)'..."
    Start-AZAsync -Work $script:drvCatalogDownloadWork -ArgumentList @($it.Cat.UpdateId, $dest) -OnDone {
        param($r)
        $f = $script:drvFlow
        $files = @($r | Where-Object { $_ })
        $allOk = ($files.Count -gt 0) -and (@($files | Where-Object { -not $_.DigestOk -or $_.Signature -ne 'Valid' }).Count -eq 0)
        $cab = $files | Where-Object { $_.Name -like '*.cab' } | Select-Object -First 1
        if (-not $allOk -or -not $cab) {
            Update-Status "   FALHA: pacote sem hash/assinatura válidos ou sem .cab. NÃO foi instalado."
            $f.Fail++; $f.Idx++; Step-AZDriverFlowCat; return
        }
        Update-Status "   pacote verificado (hash e assinatura da Microsoft OK). Instalando com o pnputil..."
        Set-AZProgress (100.0 * ($f.Idx + 0.5) / @($f.Items).Count) "Catálogo: instalando $($f.Items[$f.Idx].Name) ($($f.Idx + 1) de $(@($f.Items).Count))" $false $true (100.0 * ($f.Idx + 1) / @($f.Items).Count)
        Start-AZAsync -Work $script:drvPnpInstallWork -ArgumentList @($cab.Path) -OnDone {
            param($r2)
            $f = $script:drvFlow; $p = @($r2)[0]
            foreach ($l in ("$($p.Output)" -split "`r?`n")) { if ($l.Trim()) { Update-Status "   pnputil: $l" } }
            if ($p.Reboot) { $f.Reboot = $true }
            if ($p.Ok) { $f.Ok++ } else { $f.Fail++; Update-Status "   FALHA: pnputil terminou com código $($p.Code)." }
            $f.Idx++; Step-AZDriverFlowCat
        } -OnError { param($m) $f = $script:drvFlow; Update-Status "   FALHA ao instalar: $m"; $f.Fail++; $f.Idx++; Step-AZDriverFlowCat }
    } -OnError { param($m) $f = $script:drvFlow; Update-Status "   FALHA no download: $m"; $f.Fail++; $f.Idx++; Step-AZDriverFlowCat }
}

function Complete-AZDriverFlow {
    $f = $script:drvFlow; $script:drvFlow = $null
    if ($f.Reboot) { $script:rebootRequired = $true }
    $failed = ($f.Fail -gt 0)
    Set-AZProgress 100 $(if ($failed) { "Drivers: concluído com falhas" } else { "Drivers: concluído" }) $failed
    $txt = "Drivers instalados: $($f.Ok). Com falha: $($f.Fail).$(if ($f.Reboot) { ' É necessário REINICIAR o computador.' })"
    Update-Status "Drivers: $txt"
    Play-AZSound $(if ($failed) { "Error" } else { "Success" })
    [System.Windows.Forms.MessageBox]::Show($form, $txt, "Drivers", "OK", $(if ($failed) { "Warning" } else { "Information" })) | Out-Null
    $script:drvBtnScan.Enabled = $true; $script:drvBtnInstall.Enabled = $true
    Start-AZDriverScan
}

function Update-AZVendorDrivers {
    # Ferramenta oficial do fabricante, instalada pelo Chocolatey e executada em modo silencioso (roda como tarefa em segundo plano)
    param([string]$Maker)
    Ensure-ChocolateyIsInstalled | Out-Null
    $choco = "$env:ProgramData\chocolatey\bin\choco.exe"
    if ($Maker -eq 'HP') {
        $find = { foreach ($root in @("$env:ProgramData\chocolatey\lib\hpimageassistant", 'C:\SWSetup', "$env:ProgramFiles\HP", "${env:ProgramFiles(x86)}\HP")) { if (Test-Path -LiteralPath $root) { $x = Get-ChildItem -LiteralPath $root -Recurse -Filter 'HPImageAssistant.exe' -ErrorAction SilentlyContinue | Select-Object -First 1; if ($x) { return $x.FullName } } } }
        $exe = & $find
        if (-not $exe) {
            Update-Status "--> Instalando o HP Image Assistant (Chocolatey)..."
            & $choco install hpimageassistant -y --no-progress 2>&1 | ForEach-Object { Update-Status "   $_" }
            $exe = & $find
        }
        if (-not $exe) { throw "HP Image Assistant não encontrado após a instalação." }
        $rep = Join-Path $env:ProgramData 'AZTools\hpia'; New-Item -Path $rep -ItemType Directory -Force | Out-Null
        Update-Status "--> Analisando e instalando drivers com o HP Image Assistant (pode levar bastante tempo)..."
        $r = Invoke-NativeCapture -FilePath $exe -Arguments @('/Operation:Analyze', '/Action:Install', '/Category:Drivers', '/Selection:All', '/Silent', '/Noninteractive', "/ReportFolder:$rep", "/SoftpaqDownloadFolder:$rep\dl") -TimeoutSec 5400
        foreach ($l in (@($r.Lines) + @($r.ErrLines))) { if ("$l".Trim()) { Update-Status "   hpia: $l" } }
        switch ($r.ExitCode) {
            0     { Update-Status "HP Image Assistant: drivers instalados." }
            256   { Update-Status "HP Image Assistant: nenhuma atualização de driver pendente para este modelo." }
            3010  { Update-Status "HP Image Assistant: drivers instalados. É necessário REINICIAR."; $script:rebootRequired = $true }
            default { throw "HP Image Assistant terminou com o código $($r.ExitCode). Relatórios em $rep." }
        }
    }
    elseif ($Maker -eq 'Dell') {
        $exe = "$env:ProgramFiles\Dell\CommandUpdate\dcu-cli.exe"
        if (-not (Test-Path -LiteralPath $exe)) {
            Update-Status "--> Instalando o Dell Command | Update (Chocolatey)..."
            & $choco install dellcommandupdate -y --no-progress 2>&1 | ForEach-Object { Update-Status "   $_" }
        }
        if (-not (Test-Path -LiteralPath $exe)) { throw "Dell Command | Update (dcu-cli.exe) não encontrado após a instalação." }
        $log = Join-Path $env:ProgramData 'AZTools\dcu.log'; New-Item -Path (Split-Path $log) -ItemType Directory -Force | Out-Null
        Update-Status "--> Aplicando atualizações com o Dell Command | Update (pode levar bastante tempo)..."
        $r = Invoke-NativeCapture -FilePath $exe -Arguments @('/applyUpdates', '-silent', '-reboot=disable', "-outputLog=$log") -TimeoutSec 5400
        foreach ($l in (@($r.Lines) + @($r.ErrLines))) { if ("$l".Trim()) { Update-Status "   dcu: $l" } }
        switch ($r.ExitCode) {
            0 { Update-Status "Dell Command | Update: atualizações aplicadas." }
            1 { Update-Status "Dell Command | Update: atualizações aplicadas. É necessário REINICIAR."; $script:rebootRequired = $true }
            500 { Update-Status "Dell Command | Update: nenhuma atualização aplicável." }
            default { throw "Dell Command | Update terminou com o código $($r.ExitCode). Log em $log." }
        }
    }
    else { throw "Sem ferramenta automática para o fabricante '$Maker'." }
}

function Start-AZVendorDriverUpdate {
    $mf = "$($script:drvMachine.Manufacturer)"
    $maker = if ($mf -match 'HP|Hewlett') { 'HP' } elseif ($mf -match 'Dell') { 'Dell' } else { '' }
    if (-not $maker) {
        [System.Windows.Forms.MessageBox]::Show($form, "Não há ferramenta automática de fabricante para '$mf'.`n`nUse 'Escanear e verificar' + 'Instalar selecionados' (Windows Update e Catálogo da Microsoft) ou 'Site do fabricante'.", "Drivers", "OK", "Information") | Out-Null; return
    }
    $tool = if ($maker -eq 'HP') { 'HP Image Assistant' } else { 'Dell Command | Update' }
    if (-not (Confirm-Action "Atualizar os drivers pelo fabricante usando o ${tool}?`n`nO AZTools instala a ferramenta oficial pelo Chocolatey (se faltar), analisa este computador e instala os drivers recomendados em modo silencioso. Pode levar vários minutos e pedir reinício.`n`nAcompanhe e cancele no painel de execuções." "Drivers pelo fabricante")) { return }
    $tasks = [System.Collections.ArrayList]::new()
    [void]$tasks.Add(@{ Name = "Drivers pelo fabricante ($tool)"; Definition = [scriptblock]::Create("Update-AZVendorDrivers -Maker '$maker'") })
    Start-Execution -CustomTasks $tasks -Title "Drivers: $tool"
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
    $ui.List.View = "Details"; $ui.List.FullRowSelect = $true; $ui.List.HideSelection = $false; $ui.List.Location = New-Object System.Drawing.Point(15, 75); $ui.List.Size = New-Object System.Drawing.Size(860, 310)
    foreach ($c in @(@('Título', 380), @('Classe', 120), @('Atualizado', 85), @('Versão', 100), @('Tamanho', 70), @('Comparado ao instalado', 90))) { [void]$ui.List.Columns.Add($c[0], $c[1]) }
    # Comparacao lado a lado: instalado x selecionado (para validar antes de baixar)
    $ui.Cmp = New-Object System.Windows.Forms.Label
    $ui.Cmp.Location = New-Object System.Drawing.Point(15, 392); $ui.Cmp.Size = New-Object System.Drawing.Size(860, 66); $ui.Cmp.BorderStyle = 'FixedSingle'
    $ui.Cmp.Font = New-Object System.Drawing.Font("Consolas", 9); $ui.Cmp.Padding = New-Object System.Windows.Forms.Padding(6, 3, 6, 3)
    $ui.Cmp.Text = "Selecione um resultado para comparar com o driver instalado."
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
        $u.Cmp.Text = ("{0,-8}{1,-$w}{2,-14}{3}" -f '', 'VERSÃO', 'DATA', 'FABRICANTE/PROVEDOR') + "`n" +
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
    $bVendor = New-AZUiButton "Site do fabricante" 544 38 150
    $bCsv = New-AZUiButton "Exportar CSV" 702 38 120
    $bOem = New-AZUiButton "Atualizar pelo fabricante" 830 38 200
    foreach ($b in @($script:drvBtnScan, $script:drvBtnInstall, $bCat, $bVendor, $bCsv, $bOem)) { $b.Height = 30 }
    $script:drvHideMs = New-Object System.Windows.Forms.CheckBox; $script:drvHideMs.Text = "Ocultar drivers genéricos da Microsoft"; $script:drvHideMs.Checked = $true
    $script:drvHideMs.Location = New-Object System.Drawing.Point(10, 76); $script:drvHideMs.Width = 280
    $script:drvOnlyUpd = New-Object System.Windows.Forms.CheckBox; $script:drvOnlyUpd.Text = "Mostrar só com atualização disponível"
    $script:drvOnlyUpd.Location = New-Object System.Drawing.Point(300, 76); $script:drvOnlyUpd.Width = 280
    $top.Controls.AddRange(@($script:drvMachineLabel, $script:drvBtnScan, $script:drvBtnInstall, $bCat, $bVendor, $bCsv, $bOem, $script:drvHideMs, $script:drvOnlyUpd))

    $script:drvSummary = New-Object System.Windows.Forms.Label; $script:drvSummary.Dock = "Bottom"; $script:drvSummary.Height = 40; $script:drvSummary.TextAlign = "MiddleLeft"
    $script:drvSummary.Padding = New-Object System.Windows.Forms.Padding(8, 0, 0, 0)
    $script:drvSummary.Text = "Clique em 'Escanear e verificar': busca no Windows Update e, automaticamente, no Catálogo da Microsoft por hardware. Marque e use 'Instalar selecionados' (baixa, confere e instala). HP/Dell: 'Atualizar pelo fabricante'."

    $lv = New-Object System.Windows.Forms.ListView
    $lv.Dock = "Fill"; $lv.View = "Details"; $lv.FullRowSelect = $true; $lv.CheckBoxes = $true; $lv.HideSelection = $false; $lv.GridLines = $true
    foreach ($c in @(@('Dispositivo', 270), @('Classe', 100), @('Fabricante', 160), @('Versão atual', 110), @('Data atual', 80), @('Versão nova', 110), @('Data nova', 80), @('Idade', 55), @('Status', 360))) { [void]$lv.Columns.Add($c[0], $c[1]) }
    $script:drvList = $lv
    # so quem tem atualizacao disponivel pode ser marcado
    $lv.Add_ItemCheck({ param($s, $e) $it = $s.Items[$e.Index]; if ($e.NewValue -eq [System.Windows.Forms.CheckState]::Checked -and -not ($it.Tag.Update -or $it.Tag.Cat)) { $e.NewValue = [System.Windows.Forms.CheckState]::Unchecked } })
    $lv.Add_DoubleClick({ Show-AZDriverVendor })
    $page.Controls.Add($lv); $page.Controls.Add($script:drvSummary); $page.Controls.Add($top)

    $script:drvBtnScan.Add_Click({ Start-AZDriverScan })
    $script:drvBtnInstall.Add_Click({ Install-AZDriverUpdates })
    $bCat.Add_Click({ Show-AZDriverCatalog })
    $bVendor.Add_Click({ Show-AZDriverVendor })
    $bCsv.Add_Click({ Export-AZDriversCsv })
    $bOem.Add_Click({ Start-AZVendorDriverUpdate })
    $script:drvHideMs.Add_CheckedChanged({ Update-AZDriversList })
    $script:drvOnlyUpd.Add_CheckedChanged({ Update-AZDriversList })
    Apply-DarkTheme -Control $page
    if (Restore-AZDriversCache) { Update-AZDriversList }   # abre ja com o ultimo resultado (cache)
}
