# Gera/atualiza AZTools-main.ps1.sha256. Rode apos QUALQUER alteracao no AZTools-main.ps1
# e faca commit do arquivo gerado junto com o script.
$dir  = $PSScriptRoot
$file = Join-Path $dir "AZTools-main.ps1"
$hash = (Get-FileHash -Path $file -Algorithm SHA256).Hash.ToLower()
[IO.File]::WriteAllText((Join-Path $dir "AZTools-main.ps1.sha256"), "$hash`n", (New-Object Text.UTF8Encoding($false)))
Write-Host "SHA256: $hash"
