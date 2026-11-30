<#
.SYNOPSIS  Gera launcher\AZTools.ico (icone padrao: quadrado arredondado roxo com "AZ"). Troque pelo seu .ico quando quiser.
#>
[CmdletBinding()]
param([Parameter(Mandatory)][string]$Path, [string]$Source)

Add-Type -AssemblyName System.Drawing
if ($Source) { $srcImg = [System.Drawing.Image]::FromFile((Resolve-Path -LiteralPath $Source).Path) }
$sizes = 16, 24, 32, 48, 64, 128, 256
$pngs = foreach ($s in $sizes) {
    $bmp = New-Object System.Drawing.Bitmap($s, $s, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
    $g.Clear([System.Drawing.Color]::Transparent)
    if ($Source) {
        # icone a partir de uma imagem (PNG/JPG/BMP/GIF): cabe no quadrado, mantendo a proporcao e o fundo transparente
        $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'
        $k = [math]::Min($s / $srcImg.Width, $s / $srcImg.Height); $w2 = [int][math]::Round($srcImg.Width * $k); $h2 = [int][math]::Round($srcImg.Height * $k)
        $g.DrawImage($srcImg, [int](($s - $w2) / 2), [int](($s - $h2) / 2), $w2, $h2); $g.Dispose()
        $ms = New-Object System.IO.MemoryStream; $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
        , @{ Size = $s; Data = $ms.ToArray() }; continue
    }
    $r = [int]($s * 0.22)
    $gp = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $r * 2; $m = [int]($s * 0.04); $w = $s - 2 * $m
    $gp.AddArc($m, $m, $d, $d, 180, 90); $gp.AddArc($m + $w - $d, $m, $d, $d, 270, 90)
    $gp.AddArc($m + $w - $d, $m + $w - $d, $d, $d, 0, 90); $gp.AddArc($m, $m + $w - $d, $d, $d, 90, 90); $gp.CloseFigure()
    $g.FillPath((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(109, 0, 239))), $gp)
    $font = New-Object System.Drawing.Font('Segoe UI', [single]($s * 0.42), [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $sf = New-Object System.Drawing.StringFormat; $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
    $g.DrawString('AZ', $font, [System.Drawing.Brushes]::White, (New-Object System.Drawing.RectangleF(0, 0, $s, $s)), $sf)
    $g.Dispose()
    $ms = New-Object System.IO.MemoryStream
    $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
    , @{ Size = $s; Data = $ms.ToArray() }
}
# Formato ICO com imagens PNG embutidas (Vista+)
$fs = [System.IO.File]::Create($Path)
$bw = New-Object System.IO.BinaryWriter($fs)
$bw.Write([uint16]0); $bw.Write([uint16]1); $bw.Write([uint16]$pngs.Count)
$offset = 6 + 16 * $pngs.Count
foreach ($p in $pngs) {
    $dim = if ($p.Size -ge 256) { 0 } else { $p.Size }
    $bw.Write([byte]$dim); $bw.Write([byte]$dim); $bw.Write([byte]0); $bw.Write([byte]0)
    $bw.Write([uint16]1); $bw.Write([uint16]32); $bw.Write([uint32]$p.Data.Length); $bw.Write([uint32]$offset)
    $offset += $p.Data.Length
}
foreach ($p in $pngs) { $bw.Write($p.Data) }
$bw.Flush(); $bw.Close(); $fs.Close()
Write-Host "Icone gerado: $Path"
