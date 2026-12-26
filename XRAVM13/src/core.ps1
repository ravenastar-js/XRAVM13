<#
.SYNOPSIS
  ◆ core.ps1 — Núcleo: utilidades pequenas e sem dependência.
#>

<#
.SYNOPSIS
  ⚿ Get-Sha256Text — Hash SHA-256 de um texto, em hexadecimal minúsculo.
#>
function Get-Sha256Text {
    param([string]$Text)
    $sha = [Security.Cryptography.SHA256]::Create()
    try {
        $bytes = [Text.Encoding]::UTF8.GetBytes($Text)
        return ([BitConverter]::ToString($sha.ComputeHash($bytes))).Replace('-', '').ToLowerInvariant()
    } finally { $sha.Dispose() }
}

<#
.SYNOPSIS
  ✕ ConvertTo-SafeName — Nome seguro para pasta de relatório.
#>
function ConvertTo-SafeName {
    param([string]$Name)
    $safe = $Name -replace '[^\w\.\-]', '_'
    if ($safe.Length -gt 60) { $safe = $safe.Substring(0, 60) }
    return $safe
}

<#
.SYNOPSIS
  ◆ Get-Prop — Lê uma propriedade com valor padrão, sem erro se faltar.
#>
function Get-Prop {
    param($Obj, [string]$Name, $Default = $null)
    if ($null -eq $Obj) { return $Default }
    $p = $Obj.PSObject.Properties[$Name]
    if ($null -eq $p -or $null -eq $p.Value) { return $Default }
    return $p.Value
}

<#
.SYNOPSIS
  ★ Get-Symbol — símbolo monocromático do dataset assets/symbols.json.
#>
function Get-Symbol {
    param([string]$Category, [string]$Name)
    try { return $script:Symbols.$Category.$Name.symbol } catch { return '•' }
}

<#
.SYNOPSIS
  ◎ Get-FingerprintSvg — Digital do xrav.win (assets/fingerprint.json) como SVG animado.
#>
function Get-FingerprintSvg {
    param([string]$Class = 'trace', [string]$Fill = '#2ee6a6')
    $path = Join-Path $script:AssetsDir 'fingerprint.json'
    if (-not (Test-Path -LiteralPath $path)) { return '' }
    $data = [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8) | ConvertFrom-Json
    $paths = ''
    $index = 0
    foreach ($ridge in @($data.ridges)) {
        $delay = [Math]::Round($index * 0.18, 2).ToString([Globalization.CultureInfo]::InvariantCulture)
        $paths += "<path class='ridge' style='animation-delay:${delay}s' d='$ridge'/>"
        $index++
    }
    return "<svg class='$Class' viewBox='$($data.viewBox)' fill='$Fill' aria-hidden='true'>$paths</svg>"
}

<#
.SYNOPSIS
  ▦ Get-BannerText — Banner ASCII em blocos (assets/banner.txt), fonte única.
#>
function Get-BannerText {
    $path = Join-Path $script:AssetsDir 'banner.txt'
    if (-not (Test-Path -LiteralPath $path)) { return '' }
    return [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8).TrimEnd()
}

<#
.SYNOPSIS
  ✦ Get-GlyphSprite — Sprite SVG dos glifos (assets/glifo.json) para report e GUI.
#>
function Get-GlyphSprite {
    $path = Join-Path $script:AssetsDir 'glifo.json'
    if (-not (Test-Path -LiteralPath $path)) { return '' }
    $data = [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8) | ConvertFrom-Json
    $symbols = ''
    foreach ($prop in $data.glyphs.PSObject.Properties) {
        $paths = (@($prop.Value.paths) | ForEach-Object { "<path d='$_'/>" }) -join ''
        $symbols += "<symbol id='i-$($prop.Name)' viewBox='$($prop.Value.viewBox)'>$paths</symbol>"
    }
    return "<svg width='0' height='0' style='position:absolute' aria-hidden='true'><defs>$symbols</defs></svg>"
}

<#
.SYNOPSIS
  ✦ Get-Glyph — Um glifo inline (assets/glifo.json), para botões da GUI.
#>
function Get-Glyph {
    param([string]$Name, [int]$Size = 15)
    $path = Join-Path $script:AssetsDir 'glifo.json'
    if (-not (Test-Path -LiteralPath $path)) { return '' }
    $data = [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8) | ConvertFrom-Json
    $glyph = $data.glyphs.$Name
    if (-not $glyph) { return '' }
    $paths = (@($glyph.paths) | ForEach-Object { "<path d='$_'/>" }) -join ''
    return "<svg width='$Size' height='$Size' viewBox='$($glyph.viewBox)' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round' style='vertical-align:-2px'>$paths</svg>"
}
