# Windows PowerShell. Regenerate only the launcher resources from the original PNG.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot
$res = Join-Path $root 'android/app/src/main/res'
[xml]$colors = Get-Content -Raw -LiteralPath (Join-Path $res 'values/colors.xml')
$navy = $colors.SelectSingleNode('/resources/color[@name="launcher_background"]').InnerText
$source = [System.Drawing.Bitmap]::FromFile((Join-Path $root 'assets/brand/logo.png'))

function Export-SuarLauncher {
    param([int]$Size, [string]$Destination, [switch]$Adaptive)
    $bitmap = [System.Drawing.Bitmap]::new($Size, $Size)
    $canvas = [System.Drawing.Graphics]::FromImage($bitmap)
    try {
        $canvas.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $canvas.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        $canvas.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
        # Adaptive layers need extra padding for launcher masks and motion.
        if ($Adaptive) {
            $edge = [math]::Round($Size * 0.53)
        } else {
            $edge = [math]::Round($Size * 0.84)
            $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
            $brush = [System.Drawing.SolidBrush]::new([System.Drawing.ColorTranslator]::FromHtml($navy))
            try {
                $d = [int]($Size * 0.4)
                $path.AddArc(0, 0, $d, $d, 180, 90)
                $path.AddArc(($Size-$d), 0, $d, $d, 270, 90)
                $path.AddArc(($Size-$d), ($Size-$d), $d, $d, 0, 90)
                $path.AddArc(0, ($Size-$d), $d, $d, 90, 90)
                $path.CloseFigure()
                $canvas.FillPath($brush, $path)
            } finally {
                $brush.Dispose()
                $path.Dispose()
            }
        }
        $start = [int](($Size-$edge)/2)
        $canvas.DrawImage($source, [System.Drawing.Rectangle]::new($start, $start, $edge, $edge))
        $bitmap.Save($Destination, [System.Drawing.Imaging.ImageFormat]::Png)
    } finally {
        $canvas.Dispose()
        $bitmap.Dispose()
    }
}

try {
    if ($source.Width -ne $source.Height) { throw 'Use a square logo.png' }
    $sizes = @{mdpi=48; hdpi=72; xhdpi=96; xxhdpi=144; xxxhdpi=192}
    foreach ($item in $sizes.GetEnumerator()) {
        $dir = Join-Path $res "mipmap-$($item.Key)"
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        Export-SuarLauncher -Size $item.Value -Destination "$dir/ic_launcher.png"
        Export-SuarLauncher -Size ($item.Value * 2.25) -Adaptive -Destination "$dir/ic_launcher_foreground.png"
    }
} finally {
    $source.Dispose()
}
