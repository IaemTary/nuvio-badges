Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$config = Get-Content (Join-Path $root 'badges.json') -Raw | ConvertFrom-Json

$badgeStyles = @{
    'nuvio-hdtv' = @{ Label = 'HDTV'; Accent = '#FF5A12'; Base = '#251208'; MinWidth = 330; FontSize = 130 }
    'nuvio-dts' = @{ Label = 'DTS'; Accent = '#00DCA0'; Base = '#051311'; MinWidth = 330; FontSize = 130 }
    'nuvio-flac' = @{ Label = 'FLAC'; Accent = '#00DCA0'; Base = '#051311'; MinWidth = 330; FontSize = 130 }
    'nuvio-ch_2_0' = @{ Label = '2.0'; Subtitle = 'CH'; Accent = '#00C8F0'; Base = '#061D27'; MinWidth = 330; FontSize = 90 }
    'nuvio-hevc' = @{ Label = 'HEVC'; Subtitle = 'H.265'; Accent = '#FF3355'; Base = '#241018'; MinWidth = 330; FontSize = 110 }
    'nuvio-avc' = @{ Label = 'AVC'; Subtitle = 'H.264'; Accent = '#FF6644'; Base = '#28150F'; MinWidth = 330; FontSize = 110 }
    'nuvio-av1' = @{ Label = 'AV1'; Accent = '#FF9922'; Base = '#251B0C'; MinWidth = 330; FontSize = 110 }
    'nuvio-vp9' = @{ Label = 'VP9'; Accent = '#FFBB11'; Base = '#251F0B'; MinWidth = 330; FontSize = 110 }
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
    $style = $badgeStyles[$item.id]
    $fontSize = $style.FontSize
    $subtitleFontSize = 50
    $label = $style.Label
    $subtitle = $style.Subtitle
    $measureBitmap = [System.Drawing.Bitmap]::new(1, 1)
    $measureGraphics = [System.Drawing.Graphics]::FromImage($measureBitmap)
    $measureFont = [System.Drawing.Font]::new('Segoe UI', $fontSize, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $labelWidth = $measureGraphics.MeasureString($label, $measureFont).Width
    $subtitleWidth = 0
    if ($subtitle) {
        $measureSubtitleFont = [System.Drawing.Font]::new('Segoe UI', $subtitleFontSize, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
        $subtitleWidth = $measureGraphics.MeasureString($subtitle, $measureSubtitleFont).Width
        $measureSubtitleFont.Dispose()
    }
    $width = [Math]::Max($style.MinWidth, [int][Math]::Ceiling([Math]::Max($labelWidth, $subtitleWidth) + 190))
    $measureFont.Dispose()
    $measureGraphics.Dispose()
    $measureBitmap.Dispose()

    $bitmap = [System.Drawing.Bitmap]::new($width, $height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $graphics.Clear([System.Drawing.Color]::Transparent)

    $accentHex = $style.Accent
    $accent = Get-Color $accentHex
    $path = New-RoundedPath 2 2 ($width - 4) ($height - 4) 30

    $base = Get-Color $style.Base
    $edge = [System.Drawing.Color]::FromArgb(
        255,
        [int]($base.R * 0.60 + $accent.R * 0.40),
        [int]($base.G * 0.60 + $accent.G * 0.40),
        [int]($base.B * 0.60 + $accent.B * 0.40)
    )
    $fill = [System.Drawing.Drawing2D.PathGradientBrush]::new($path)
    $fill.CenterColor = $base
    $fill.SurroundColors = [System.Drawing.Color[]]@($edge)
    $fill.CenterPoint = [System.Drawing.PointF]::new($width / 2, $height / 2)
    $fill.FocusScales = [System.Drawing.PointF]::new(0.9, 0.9)
    $graphics.FillPath($fill, $path)

    $border = [System.Drawing.Pen]::new((Get-Color $accentHex 225), 2)
    $graphics.DrawPath($border, $path)
    $topLine = [System.Drawing.Pen]::new((Get-Color $accentHex 95), 3)
    $graphics.DrawLine($topLine, 56, 8, $width - 56, 8)
    $topLine.Dispose()

    $barPath = New-RoundedPath 39 42 25 187 6
    $barFill = [System.Drawing.Drawing2D.LinearGradientBrush]::new([System.Drawing.RectangleF]::new(39, 42, 25, 187), (Get-Color $accentHex), (Get-Color $accentHex 160), 90)
    $graphics.FillPath($barFill, $barPath)
    $barTicks = [System.Drawing.Pen]::new((Get-Color $accentHex 125), 1)
    for ($tickY = 47; $tickY -lt 226; $tickY += 6) {
        $graphics.DrawLine($barTicks, 40, $tickY, 62, $tickY)
    }

    $labelFont = [System.Drawing.Font]::new('Segoe UI', $fontSize, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $labelBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 245, 248, 252))
    $format = [System.Drawing.StringFormat]::new()
    $format.Alignment = [System.Drawing.StringAlignment]::Center
    $format.LineAlignment = [System.Drawing.StringAlignment]::Center
    $textBounds = [System.Drawing.RectangleF]::new(90, 38, $width - 110, 194)
    if ($subtitle) {
        $textBounds = [System.Drawing.RectangleF]::new(90, 35, $width - 110, 125)
    }
    $graphics.DrawString($label, $labelFont, $labelBrush, $textBounds, $format)
    if ($subtitle) {
        $subtitleFont = [System.Drawing.Font]::new('Segoe UI', $subtitleFontSize, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
        $subtitleBrush = [System.Drawing.SolidBrush]::new((Get-Color $accentHex))
        $subtitleBounds = [System.Drawing.RectangleF]::new(90, 144, $width - 110, 72)
        $graphics.DrawString($subtitle, $subtitleFont, $subtitleBrush, $subtitleBounds, $format)
        $subtitleBrush.Dispose()
        $subtitleFont.Dispose()
    }
    $bitmap.Save($outputPath, [System.Drawing.Imaging.ImageFormat]::Png)

    $format.Dispose()
    $labelBrush.Dispose()
    $labelFont.Dispose()
    $barTicks.Dispose()
    $barFill.Dispose()
    $barPath.Dispose()
    $border.Dispose()
    $fill.Dispose()
    $path.Dispose()
    $graphics.Dispose()
    $bitmap.Dispose()
}

$badgePaths = @{}
foreach ($item in $config.filters) {
    $relativePath = $item.imageURL -replace '^https://raw\.githubusercontent\.com/IaemTary/nuvio-badges/main/', ''
    $outputPath = Join-Path $root ($relativePath -replace '/', '\')
    if ($badgeStyles.ContainsKey($item.id)) {
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $outputPath) | Out-Null
        New-Badge $item $outputPath
    }
    $badgePaths[$item.id] = $outputPath
}

$categoryColors = @{
    gr = '#00C8FF'
    gq = '#FF9500'
    ghdr = '#CC44FF'
    gau = '#00E5A0'
    gch = '#00DDFF'
    gco = '#FF4466'
    ged = '#AABBCC'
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
