Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$config = Get-Content (Join-Path $root 'badges.json') -Raw | ConvertFrom-Json

$categoryNames = @{
    gr = 'RESOLUTION'
    gq = 'SOURCE'
    ghdr = 'HDR'
    gau = 'AUDIO'
    gch = 'CHANNELS'
    gco = 'CODEC'
    ged = 'EDITION'
}

$categoryColors = @{
    gr = '#28C8F5'
    gq = '#F2A94A'
    ghdr = '#A879F5'
    gau = '#28D6AE'
    gch = '#36B9E8'
    gco = '#F06B83'
    ged = '#A9B6D4'
}

$labels = @{
    'nuvio-8k' = '8K UHD'
    'nuvio-4k' = '4K UHD'
    'nuvio-2k' = '2K QHD'
    'nuvio-1080p' = '1080p FHD'
    'nuvio-720p' = '720p HD'
    'nuvio-480p' = '480p SD'
    'nuvio-remux' = 'REMUX'
    'nuvio-bluray' = 'BLURAY'
    'nuvio-webdl' = 'WEB-DL'
    'nuvio-webrip' = 'WEBRIP'
    'nuvio-hdtv' = 'HDTV'
    'nuvio-hdcam' = 'HDCAM'
    'nuvio-dvdrip' = 'DVDRIP'
    'nuvio-dv' = 'DOLBY VISION'
    'nuvio-hdr10plus' = 'HDR10+'
    'nuvio-hdr10' = 'HDR10'
    'nuvio-hlg' = 'HLG'
    'nuvio-sdr' = 'SDR'
    'nuvio-atmos' = 'DOLBY ATMOS'
    'nuvio-dtsx' = 'DTS:X'
    'nuvio-truehd' = 'TRUEHD'
    'nuvio-dtshdma' = 'DTS-HD MA'
    'nuvio-ddplus' = 'DD+'
    'nuvio-dd' = 'DOLBY DIGITAL'
    'nuvio-aac' = 'AAC'
    'nuvio-dts' = 'DTS'
    'nuvio-flac' = 'FLAC'
    'nuvio-ch_7_1' = '7.1 CH'
    'nuvio-ch_6_1' = '6.1 CH'
    'nuvio-ch_5_1' = '5.1 CH'
    'nuvio-ch_2_0' = '2.0 CH'
    'nuvio-hevc' = 'HEVC'
    'nuvio-avc' = 'AVC'
    'nuvio-av1' = 'AV1'
    'nuvio-vp9' = 'VP9'
    'nuvio-imax' = 'IMAX'
    'nuvio-extended' = 'EXTENDED'
    'nuvio-dc' = 'DIRECTOR''S CUT'
    'nuvio-seadex' = 'SEADEX'
    'nuvio-proper' = 'PROPER'
    'nuvio-repack' = 'REPACK'
}

function Get-Color($hex, $alpha = 255) {
    $r = [Convert]::ToInt32($hex.Substring(1, 2), 16)
    $g = [Convert]::ToInt32($hex.Substring(3, 2), 16)
    $b = [Convert]::ToInt32($hex.Substring(5, 2), 16)
    return [System.Drawing.Color]::FromArgb($alpha, $r, $g, $b)
}

function New-RoundedPath($x, $y, $width, $height, $radius) {
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $diameter = $radius * 2
    $path.AddArc($x, $y, $diameter, $diameter, 180, 90)
    $path.AddArc($x + $width - $diameter, $y, $diameter, $diameter, 270, 90)
    $path.AddArc($x + $width - $diameter, $y + $height - $diameter, $diameter, $diameter, 0, 90)
    $path.AddArc($x, $y + $height - $diameter, $diameter, $diameter, 90, 90)
    $path.CloseFigure()
    return $path
}

function New-Badge($item, $outputPath) {
    $height = 270
    $fontSize = 86
    $label = $labels[$item.id]
    $measureBitmap = [System.Drawing.Bitmap]::new(1, 1)
    $measureGraphics = [System.Drawing.Graphics]::FromImage($measureBitmap)
    $measureFont = [System.Drawing.Font]::new('Segoe UI', $fontSize, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $labelWidth = $measureGraphics.MeasureString($label, $measureFont).Width
    $width = [Math]::Max(250, [int][Math]::Ceiling($labelWidth + 150))
    $measureFont.Dispose()
    $measureGraphics.Dispose()
    $measureBitmap.Dispose()

    $bitmap = [System.Drawing.Bitmap]::new($width, $height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $graphics.Clear([System.Drawing.Color]::Transparent)

    $accentHex = $categoryColors[$item.groupId]
    $accent = Get-Color $accentHex
    $path = New-RoundedPath 2 2 ($width - 4) ($height - 4) 20
    $base = [System.Drawing.Color]::FromArgb(255, 17, 24, 37)
    $tint = [System.Drawing.Color]::FromArgb(
        255,
        [int]($base.R * 0.82 + $accent.R * 0.18),
        [int]($base.G * 0.82 + $accent.G * 0.18),
        [int]($base.B * 0.82 + $accent.B * 0.18)
    )
    $bounds = [System.Drawing.RectangleF]::new(2, 2, $width - 4, $height - 4)
    $fill = [System.Drawing.Drawing2D.LinearGradientBrush]::new($bounds, $base, $tint, 0)
    $graphics.FillPath($fill, $path)
    $border = [System.Drawing.Pen]::new((Get-Color $accentHex 210), 2)
    $graphics.DrawPath($border, $path)

    $bar = New-RoundedPath 28 54 7 162 3.5
    $barBrush = [System.Drawing.SolidBrush]::new((Get-Color $accentHex))
    $graphics.FillPath($barBrush, $bar)

    $categoryFont = [System.Drawing.Font]::new('Segoe UI', 25, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $labelFont = [System.Drawing.Font]::new('Segoe UI', $fontSize, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $categoryBrush = [System.Drawing.SolidBrush]::new((Get-Color $accentHex))
    $labelBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 245, 248, 252))
    $format = [System.Drawing.StringFormat]::new()
    $format.Alignment = [System.Drawing.StringAlignment]::Near
    $format.LineAlignment = [System.Drawing.StringAlignment]::Center
    $textWidth = $width - 80
    $graphics.DrawString($categoryNames[$item.groupId], $categoryFont, $categoryBrush, [System.Drawing.RectangleF]::new(60, 42, $textWidth, 38), $format)
    $graphics.DrawString($label, $labelFont, $labelBrush, [System.Drawing.RectangleF]::new(60, 91, $textWidth, 120), $format)
    $bitmap.Save($outputPath, [System.Drawing.Imaging.ImageFormat]::Png)

    $format.Dispose()
    $labelBrush.Dispose()
    $categoryBrush.Dispose()
    $labelFont.Dispose()
    $categoryFont.Dispose()
    $barBrush.Dispose()
    $bar.Dispose()
    $border.Dispose()
    $fill.Dispose()
    $path.Dispose()
    $graphics.Dispose()
    $bitmap.Dispose()
}

$badgePaths = @{}
foreach ($item in $config.filters) {
    if (-not $labels.ContainsKey($item.id)) {
        throw "Missing badge label for $($item.id)"
    }
    $relativePath = $item.imageURL -replace '^https://raw\.githubusercontent\.com/IaemTary/nuvio-badges/main/', ''
    $outputPath = Join-Path $root ($relativePath -replace '/', '\')
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $outputPath) | Out-Null
    New-Badge $item $outputPath
    $badgePaths[$item.id] = $outputPath
}

$sectionData = foreach ($group in $config.groups) {
    $items = @($config.filters | Where-Object groupId -eq $group.id)
    $rows = 1
    $rowWidth = 0
    foreach ($item in $items) {
        $image = [System.Drawing.Image]::FromFile($badgePaths[$item.id])
        $displayWidth = [Math]::Ceiling($image.Width * 85 / $image.Height)
        $image.Dispose()
        if ($rowWidth -gt 0 -and $rowWidth + 14 + $displayWidth -gt 1540) {
            $rows += 1
            $rowWidth = $displayWidth
        } elseif ($rowWidth -eq 0) {
            $rowWidth = $displayWidth
        } else {
            $rowWidth += 14 + $displayWidth
        }
    }
    [pscustomobject]@{
        Id = $group.id
        Name = $group.name
        Items = $items
        Rows = $rows
        Height = 38 + $rows * 90 + 20
    }
}

$previewWidth = 1640
$previewHeight = 126 + ($sectionData | Measure-Object -Property Height -Sum).Sum + 52
$preview = [System.Drawing.Bitmap]::new($previewWidth, $previewHeight, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$canvas = [System.Drawing.Graphics]::FromImage($preview)
$canvas.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$canvas.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$canvas.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$canvas.Clear([System.Drawing.Color]::FromArgb(255, 10, 14, 22))

$titleFont = [System.Drawing.Font]::new('Segoe UI', 34, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$subtitleFont = [System.Drawing.Font]::new('Segoe UI', 16, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
$titleBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 243, 247, 252))
$mutedBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 145, 158, 178))
$canvas.DrawString('NUVIO BADGE PACK', $titleFont, $titleBrush, 52, 28)
$canvas.DrawString("$($config.filters.Count) badges  /  $($config.groups.Count) categories", $subtitleFont, $mutedBrush, 55, 75)

$y = 126
foreach ($section in $sectionData) {
    $accent = Get-Color $categoryColors[$section.Id]
    $sectionFont = [System.Drawing.Font]::new('Segoe UI', 17, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $sectionBrush = [System.Drawing.SolidBrush]::new($accent)
    $canvas.DrawString("$($section.Name.ToUpperInvariant())  ·  $($section.Items.Count)", $sectionFont, $sectionBrush, 54, $y)
    $sectionFont.Dispose()
    $sectionBrush.Dispose()
    $y += 34

    $x = 50
    $top = $y
    foreach ($item in $section.Items) {
        $image = [System.Drawing.Image]::FromFile($badgePaths[$item.id])
        $displayWidth = [int][Math]::Ceiling($image.Width * 85 / $image.Height)
        if ($x -gt 50 -and $x + $displayWidth -gt 1590) {
            $x = 50
            $top += 90
        }
        $canvas.DrawImage($image, [System.Drawing.Rectangle]::new($x, $top, $displayWidth, 85))
        $image.Dispose()
        $x += $displayWidth + 14
    }
    $y += $section.Rows * 90 + 24
}

$footerFont = [System.Drawing.Font]::new('Segoe UI', 14, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
$canvas.DrawString('github.com/IaemTary/nuvio-badges', $footerFont, $mutedBrush, 54, $previewHeight - 38)
$preview.Save((Join-Path $root 'preview.png'), [System.Drawing.Imaging.ImageFormat]::Png)

$footerFont.Dispose()
$mutedBrush.Dispose()
$titleBrush.Dispose()
$subtitleFont.Dispose()
$titleFont.Dispose()
$canvas.Dispose()
$preview.Dispose()
