# Draws the pixel art icons of the smaller challenge mods, straight into each mod's folder.
Add-Type -AssemblyName System.Drawing
$colors = New-Object Collections.Hashtable ([StringComparer]::Ordinal) # g and G are two colors
('d#6b4a32 b#86603f g#5fae3d G#7cd04f w#f4f1ea k#221c26 c#4ed7de C#a6f3f2 t#2a9aa8 r#d8322f R#ff6b5e m#8e1c22 ' +
    'y#f2c14a o#a86b2d O#c98a43 n#5b3a1a s#8b8b93 S#c6c6cf p#6a55d8 P#a493ff').Split(' ') | ForEach-Object { $colors[$_.Substring(0, 1)] = $_.Substring(1) }
$icons = @{
'random-drops' = @('#2b4a5e','#121c28',@(
'................','..GGgGGgGG......','..gGGgGggG......','..dgddgdgd......','..bddwwwdb......','..dbwbddwd......','..ddbddwdb......','..bddbwddd......','..dddddbbd......','..dbdwddbd..CC..','...........CccC.','..........CcccccC','..........tcccct','...........tcct.','............tt..','................'))
'damage-swap' = @('#4a2b5e','#1a1024',@(
'................','.........PP.....','..PPPPPPPPPP....','..PPPPPPPPPPP...','..PPPPPPPPPP....','.........PP.....','.....RR..rr.....','....RRRrrrrr....','....RRrrrrrr....','.....rrrrrr.....','.....pprrm......','....pp..m.......','...ppppppppppp..','..pppppppppppp..','...ppppppppppp..','....pp..........'))
'health-trouble' = @('#5e2b33','#1f0f14',@(
'................','................','...RRR...rrr....','..RRRRr.rrrrr...','.RRwRrr..rrrrr..','.RRRRrrr.rrrrr..','.RRrrrr..rrrrr..','.Rrrrrrr.rrrrm..','..rrrrr..rrrm...','...rrrrr.rrm....','....rrr..rm.....','.....rrr.m......','......r.........','................','................','................'))
'inventory-trouble' = @('#5e4a2b','#1f170d',@(
'................','..nnnnnnnnnnnn..','.nOOOOOOOOOOOOn.','.nOooooooooooon.','.nOooooooooooon.','.nnnnnnSSnnnnnn.','.nOooooSsooooon.','.nOooooooooooon.','.nOoyooooooroon.','.nOyyyoooorrron.','.nOoyooooooroon.','.nOoyyyyrrrroon.','.noooooooooooon.','..nnnnnnnnnnnn..','................','................'))
}
foreach ($id in $icons.Keys) {
    $top, $bottom, $rows = $icons[$id]
    $bmp = New-Object Drawing.Bitmap 512, 512
    $g = [Drawing.Graphics]::FromImage($bmp); $g.SmoothingMode = 'AntiAlias'
    $path = New-Object Drawing.Drawing2D.GraphicsPath
    foreach ($a in @(0,0,180), @(312,0,270), @(312,312,0), @(0,312,90)) { $path.AddArc($a[0], $a[1], 200, 200, $a[2], 90) }
    $path.CloseFigure()
    $brush = New-Object Drawing.Drawing2D.LinearGradientBrush (New-Object Drawing.Rectangle 0, 0, 512, 512), ([Drawing.ColorTranslator]::FromHtml($top)), ([Drawing.ColorTranslator]::FromHtml($bottom)), 90
    $g.FillPath($brush, $path); $g.SmoothingMode = 'None'
    for ($y = 0; $y -lt 16; $y++) { for ($x = 0; $x -lt [Math]::Min(16, $rows[$y].Length); $x++) {
        $key = $rows[$y].Substring($x, 1); if ($key -eq '.') { continue }
        $hex = $colors[$key]
        $b = New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml($hex)); $g.FillRectangle($b, 48 + $x * 26, 48 + $y * 26, 26, 26); $b.Dispose()
    } }
    $out = Join-Path $PSScriptRoot "..\..\$id\src\main\resources\assets\$id\icon.png"
    $bmp.Save([IO.Path]::GetFullPath($out)); $g.Dispose(); $bmp.Dispose()
}