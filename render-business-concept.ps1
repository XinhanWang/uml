$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$UmlPath = Join-Path $here 'microwave-business-concept-class.uml'
$OutDir  = $here

$source = [System.IO.File]::ReadAllText($UmlPath, (New-Object System.Text.UTF8Encoding $false))
$bytes  = [System.Text.Encoding]::UTF8.GetBytes($source)

$ms = New-Object System.IO.MemoryStream
$ds = New-Object System.IO.Compression.DeflateStream($ms, [System.IO.Compression.CompressionLevel]::Optimal, $false)
$ds.Write($bytes, 0, $bytes.Length)
$ds.Close()
$deflated = $ms.ToArray()
$ms.Close()

function Encode-6Bit([int]$b) {
    if ($b -lt 10)       { return [char](48 + $b) }
    $b -= 10
    if ($b -lt 26)       { return [char](65 + $b) }
    $b -= 26
    if ($b -lt 26)       { return [char](97 + $b) }
    $b -= 26
    if ($b -eq 0)        { return '-' }
    if ($b -eq 1)        { return '_' }
    return '?'
}

function Encode-3Bytes([int]$b1, [int]$b2, [int]$b3) {
    $c1 = ($b1 -band 0xFF) -shr 2
    $c2 = (($b1 -band 0x3) -shl 4) -bor (($b2 -band 0xFF) -shr 4)
    $c3 = (($b2 -band 0xF) -shl 2) -bor (($b3 -band 0xFF) -shr 6)
    $c4 = $b3 -band 0x3F
    return (Encode-6Bit $c1) + (Encode-6Bit $c2) + (Encode-6Bit $c3) + (Encode-6Bit $c4)
}

$sb = New-Object System.Text.StringBuilder
$i = 0
while ($i -lt $deflated.Length) {
    $b1 = $deflated[$i]
    $b2 = if ($i + 1 -lt $deflated.Length) { $deflated[$i+1] } else { 0 }
    $b3 = if ($i + 2 -lt $deflated.Length) { $deflated[$i+2] } else { 0 }
    [void]$sb.Append((Encode-3Bytes $b1 $b2 $b3))
    $i += 3
}
$encoded = $sb.ToString()

$base = "https://www.plantuml.com/plantuml"
$pngUrl = "$base/png/$encoded"
$svgUrl = "$base/svg/$encoded"

$pngOut = Join-Path $OutDir ([System.IO.Path]::GetFileNameWithoutExtension($UmlPath) + ".png")
$svgOut = Join-Path $OutDir ([System.IO.Path]::GetFileNameWithoutExtension($UmlPath) + ".svg")

Write-Host "Downloading PNG -> $pngOut"
Invoke-WebRequest -Uri $pngUrl -OutFile $pngOut -UseBasicParsing

Write-Host "Downloading SVG -> $svgOut"
Invoke-WebRequest -Uri $svgUrl -OutFile $svgOut -UseBasicParsing

Write-Host "Done."
