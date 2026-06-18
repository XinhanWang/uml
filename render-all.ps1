# ============================================================
# render-all.ps1
# 批量将当前目录下所有 .uml 文件通过 PlantUML 公共服务器
# 渲染为 PNG / SVG, 与 render-plantuml.ps1 等价的批处理版本。
# 使用方法: powershell -ExecutionPolicy Bypass -File .\render-all.ps1
# ============================================================
param(
    [string[]]$Names = @()   # 可指定文件名(不含后缀); 为空则处理目录下全部 .uml
)

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$OutDir = $here

function Encode-6Bit([int]$b) {
    if ($b -lt 10) { return [char](48 + $b) }
    $b -= 10
    if ($b -lt 26) { return [char](65 + $b) }
    $b -= 26
    if ($b -lt 26) { return [char](97 + $b) }
    $b -= 26
    if ($b -eq 0)  { return '-' }
    if ($b -eq 1)  { return '_' }
    return '?'
}

function Encode-3Bytes([int]$b1, [int]$b2, [int]$b3) {
    $c1 = ($b1 -band 0xFF) -shr 2
    $c2 = (($b1 -band 0x3) -shl 4) -bor (($b2 -band 0xFF) -shr 4)
    $c3 = (($b2 -band 0xF) -shl 2) -bor (($b3 -band 0xFF) -shr 6)
    $c4 = $b3 -band 0x3F
    return (Encode-6Bit $c1) + (Encode-6Bit $c2) + (Encode-6Bit $c3) + (Encode-6Bit $c4)
}

function Get-PlantUmlUrl([string]$file, [string]$format) {
    $source = [System.IO.File]::ReadAllText($file, (New-Object System.Text.UTF8Encoding $false))
    $bytes  = [System.Text.Encoding]::UTF8.GetBytes($source)

    $ms = New-Object System.IO.MemoryStream
    $ds = New-Object System.IO.Compression.DeflateStream($ms, [System.IO.Compression.CompressionLevel]::Optimal, $false)
    $ds.Write($bytes, 0, $bytes.Length)
    $ds.Close()
    $deflated = $ms.ToArray()
    $ms.Close()

    $sb = New-Object System.Text.StringBuilder
    $i = 0
    while ($i -lt $deflated.Length) {
        $b1 = $deflated[$i]
        $b2 = if ($i + 1 -lt $deflated.Length) { $deflated[$i+1] } else { 0 }
        $b3 = if ($i + 2 -lt $deflated.Length) { $deflated[$i+2] } else { 0 }
        [void]$sb.Append((Encode-3Bytes $b1 $b2 $b3))
        $i += 3
    }
    return "https://www.plantuml.com/plantuml/$format/$($sb.ToString())"
}

# 选取要处理的文件
if ($Names -and $Names.Count -gt 0) {
    $files = $Names | ForEach-Object { Join-Path $here "$_.uml" }
} else {
    $files = Get-ChildItem -Path $here -Filter '*.uml' -File | Select-Object -ExpandProperty FullName
}

$base = "https://www.plantuml.com/plantuml"

foreach ($file in $files) {
    if (-not (Test-Path $file)) {
        Write-Warning "Skip (not found): $file"
        continue
    }
    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($file)
    $pngOut = Join-Path $OutDir "$baseName.png"
    $svgOut = Join-Path $OutDir "$baseName.svg"

    $pngUrl = Get-PlantUmlUrl $file 'png'
    $svgUrl = Get-PlantUmlUrl $file 'svg'

    Write-Host "PNG -> $pngOut"
    Invoke-WebRequest -Uri $pngUrl -OutFile $pngOut -UseBasicParsing
    Write-Host "SVG -> $svgOut"
    Invoke-WebRequest -Uri $svgUrl -OutFile $svgOut -UseBasicParsing
}

Write-Host "All done."
