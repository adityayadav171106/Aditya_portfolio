Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$sourcePath = Join-Path $repo 'dist\hero_new.png'
$outputDirectory = Join-Path $repo 'public\hero-layers'

if (-not (Test-Path -LiteralPath $sourcePath)) {
    throw "Source hero image not found at '$sourcePath'. Note: 'npm run build' clears dist/, so keep a copy of hero_new.png before building."
}

New-Item -ItemType Directory -Path $outputDirectory -Force | Out-Null

$extractor = @'
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;

public static class HeroLayerExtractor {
    public static void ExtractEllipse(Bitmap source, string outputPath, Rectangle crop, int inset) {
        Extract(source, outputPath, crop, false, g => {
            // Inset avoids pulling dark sky pixels into the moon's anti-aliased edge.
            g.FillEllipse(Brushes.White, inset, inset, crop.Width - inset * 2, crop.Height - inset * 2);
        });
    }

    public static void ExtractPolygon(Bitmap source, string outputPath, Rectangle crop, PointF[] outline, bool neutralMatte) {
        if (outline == null || outline.Length < 3) {
            throw new ArgumentException("Polygon outline needs at least 3 points.", "outline");
        }
        Extract(source, outputPath, crop, neutralMatte, g => g.FillPolygon(Brushes.White, outline));
    }

    private static void Extract(Bitmap source, string outputPath, Rectangle crop, bool neutralMatte, Action<Graphics> fillMask) {
        if (crop.X < 0 || crop.Y < 0 || crop.Width <= 0 || crop.Height <= 0 || crop.Right > source.Width || crop.Bottom > source.Height) {
            throw new ArgumentOutOfRangeException("crop", "Crop rectangle exceeds source image bounds.");
        }

        using (var maskLarge = new Bitmap(crop.Width * 4, crop.Height * 4, PixelFormat.Format32bppArgb))
        using (var mask = new Bitmap(crop.Width, crop.Height, PixelFormat.Format32bppArgb))
        using (var output = new Bitmap(crop.Width, crop.Height, PixelFormat.Format32bppArgb)) {
            using (var maskGraphics = Graphics.FromImage(maskLarge)) {
                maskGraphics.Clear(Color.Transparent);
                maskGraphics.SmoothingMode = SmoothingMode.AntiAlias;
                maskGraphics.PixelOffsetMode = PixelOffsetMode.HighQuality;
                maskGraphics.ScaleTransform(4f, 4f);
                fillMask(maskGraphics);
            }

            using (var graphics = Graphics.FromImage(mask)) {
                graphics.InterpolationMode = InterpolationMode.HighQualityBicubic;
                graphics.DrawImage(maskLarge, new Rectangle(0, 0, crop.Width, crop.Height));
            }

            for (var py = 0; py < crop.Height; py++) {
                for (var px = 0; px < crop.Width; px++) {
                    var coverage = mask.GetPixel(px, py).A;
                    var original = source.GetPixel(crop.X + px, crop.Y + py);
                    if (neutralMatte) {
                        // Fade saturated blue backdrop pixels while keeping neutral gray/white cat fur opaque.
                        var chroma = Math.Max(original.R, Math.Max(original.G, original.B)) - Math.Min(original.R, Math.Min(original.G, original.B));
                        var neutralCoverage = chroma <= 12 ? 255 : chroma >= 44 ? 0 : (44 - chroma) * 255 / 32;
                        coverage = (byte)(coverage * neutralCoverage / 255);
                    }
                    output.SetPixel(px, py, Color.FromArgb(coverage, original.R, original.G, original.B));
                }
            }

            output.Save(outputPath, ImageFormat.Png);
        }
    }
}
'@

# Collect both Windows PowerShell (.NET Framework) and PowerShell 7 (System.Drawing.Common) assemblies.
$references = [AppDomain]::CurrentDomain.GetAssemblies() |
    Where-Object { $_.GetName().Name -like 'System.Drawing*' -or $_.GetName().Name -like 'System.Private.Windows.*' } |
    ForEach-Object { $_.Location } |
    Select-Object -Unique
Add-Type -TypeDefinition $extractor -ReferencedAssemblies $references

$moonPath = Join-Path $outputDirectory 'moon.png'
$catPath = Join-Path $outputDirectory 'cat.png'

[System.Drawing.PointF[]]$catOutline = @(
    @( 26,168), @( 45,175), @( 75,185), @(100,186), @(125,182), @(150,170),
    @(180,155), @(210,145), @(240,135), @(270,125), @(300,112), @(330,100),
    @(360, 82), @(390, 65), @(420, 48), @(445, 35), @(473, 25),
    @(478, 45), @(482, 70), @(485, 95), @(475,115),
    @(472,140), @(478,165), @(476,200), @(482,240), @(485,275), @(484,310),
    @(482,350), @(482,390), @(482,430), @(480,470), @(478,510), @(476,550),
    @(473,590), @(470,630), @(466,670), @(460,710), @(458,745), @(455,775),
    @(420,775), @(400,775), @(350,775), @(300,775), @(250,775), @(210,775),
    @(170,775), @(135,775), @(100,775), @( 60,775), @( 70,760), @( 70,720),
    @( 80,680), @( 90,640), @(100,600), @(110,550), @(120,510), @(125,475),
    @(120,440), @(110,400), @( 95,360), @( 80,330), @( 65,300), @( 55,275),
    @( 45,245), @( 40,215), @( 32,190)
) | ForEach-Object { [System.Drawing.PointF]::new($_[0], $_[1]) }

$source = [System.Drawing.Bitmap]::new($sourcePath)
try {
    if ($source.Width -ne 2752 -or $source.Height -ne 1536) {
        throw "Expected the current 2752x1536 hero source; found $($source.Width)x$($source.Height). Re-measure the crop coordinates before extracting."
    }

    [HeroLayerExtractor]::ExtractEllipse($source, $moonPath, [System.Drawing.Rectangle]::new(1627, 428, 334, 334), 8)
    [HeroLayerExtractor]::ExtractPolygon($source, $catPath, [System.Drawing.Rectangle]::new(1330, 760, 510, 776), $catOutline, $true)
} finally {
    $source.Dispose()
}

Write-Output "Prepared $moonPath and $catPath from $sourcePath"
