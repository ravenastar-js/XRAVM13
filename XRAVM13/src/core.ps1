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
    $safe = $safe.Trim('.', ' ')
    if (-not $safe) { $safe = 'xravm13' }
    if ($safe -match '^(?i:con|prn|aux|nul|com[1-9]|lpt[1-9])(\..*)?$') { $safe = "_$safe" }
    if ($safe.Length -gt 60) { $safe = $safe.Substring(0, 60).TrimEnd('.', ' ') }
    return $safe
}

<#
.SYNOPSIS
  ◆ Get-UniqueStrings — Strings únicas sem pipeline caro em bases grandes.
#>
function Get-UniqueStrings {
    param($Values, [switch]$Trim, [int]$MaxLength = 0, [string]$Exclude = '')
    $items = @($Values)
    if ($items.Count -le 1) {
        if ($items.Count -eq 0 -or $null -eq $items[0]) { return @() }
        $single = [string]$items[0]
        if ($Trim) { $single = $single.Trim() }
        if (-not $single -or ($MaxLength -gt 0 -and $single.Length -gt $MaxLength) -or
            ($Exclude -and $single -ieq $Exclude)) { return @() }
        return @($single)
    }
    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    $out = New-Object System.Collections.Generic.List[string]
    foreach ($value in $items) {
        if ($null -eq $value) { continue }
        $text = [string]$value
        if ($Trim) { $text = $text.Trim() }
        if (-not $text) { continue }
        if ($MaxLength -gt 0 -and $text.Length -gt $MaxLength) { continue }
        if ($Exclude -and $text -ieq $Exclude) { continue }
        if ($seen.Add($text)) { $out.Add($text) }
    }
    return @($out.ToArray())
}

<#
.SYNOPSIS
  ◆ Get-Prop — Lê uma propriedade com valor padrão, sem erro se faltar.
#>
function Get-Prop {
    param($Obj, [string]$Name, $Default = $null)
    if ($null -eq $Obj) { return $Default }
    try {
        $value = $Obj.$Name
    } catch { return $Default }
    if ($null -eq $value) { return $Default }
    return $value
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
    if (-not $script:FingerprintData) {
        $path = Join-Path $script:AssetsDir 'fingerprint.json'
        if (-not (Test-Path -LiteralPath $path)) { return '' }
        $script:FingerprintData = [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8) | ConvertFrom-Json
    }
    $data = $script:FingerprintData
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
    if (-not $script:GlyphData) {
        $path = Join-Path $script:AssetsDir 'glifo.json'
        if (-not (Test-Path -LiteralPath $path)) { return '' }
        $script:GlyphData = [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8) | ConvertFrom-Json
    }
    $data = $script:GlyphData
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
    if (-not $script:GlyphData) {
        $path = Join-Path $script:AssetsDir 'glifo.json'
        if (-not (Test-Path -LiteralPath $path)) { return '' }
        $script:GlyphData = [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8) | ConvertFrom-Json
    }
    $data = $script:GlyphData
    $glyph = $data.glyphs.$Name
    if (-not $glyph) { return '' }
    $paths = (@($glyph.paths) | ForEach-Object { "<path d='$_'/>" }) -join ''
    return "<svg width='$Size' height='$Size' viewBox='$($glyph.viewBox)' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round' style='vertical-align:-2px'>$paths</svg>"
}

<#
.SYNOPSIS
  ◆ ConvertTo-BoolStrict — Booleanos de JSON sem transformar "false" em true.
#>
function ConvertTo-BoolStrict {
    param($Value, [bool]$Default = $false)
    if ($null -eq $Value) { return $Default }
    if ($Value -is [bool]) { return $Value }
    if ($Value -is [string]) {
        if ($Value -match '^(?i:true|1|yes|sim)$') { return $true }
        if ($Value -match '^(?i:false|0|no|nao|não|)$') { return $false }
        return $Default
    }
    try { return [bool]$Value } catch { return $Default }
}

<#
.SYNOPSIS
  ◆ ConvertTo-NumberOrDefault — Número de configuração/escopo com fallback seguro.
#>
function ConvertTo-NumberOrDefault {
    param($Value, [double]$Default = 0)
    if ($null -eq $Value -or [string]$Value -eq '') { return $Default }
    try {
        return [double]::Parse([string]$Value,
            [Globalization.NumberStyles]::Float,
            [Globalization.CultureInfo]::InvariantCulture)
    } catch { return $Default }
}

<#
.SYNOPSIS
  ⚿ Test-SafePublicUrl — Somente HTTP/HTTPS público, sem credencial nem destino local.
  A checagem é estrutural: ela não resolve DNS, portanto não substitui o
  cuidado com bases externas. Hostnames locais e IPs privados/reservados
  literais são recusados antes de qualquer requisição.
#>
function Test-SafePublicUrl {
    param([string]$Url)
    $result = [pscustomobject]@{ Ok = $false; Reason = 'URL vazia'; Uri = $null; Host = '' }
    if (-not $Url) { return $result }
    $candidate = $Url.Replace('{username}', 'xravm13test')
    $uri = $null
    if (-not [Uri]::TryCreate($candidate, [UriKind]::Absolute, [ref]$uri)) {
        $result.Reason = 'URL inválida'; return $result
    }
    $result.Uri = $uri; $result.Host = $uri.Host.ToLowerInvariant()
    if ($uri.Scheme -notin @('http', 'https')) {
        $result.Reason = "esquema não permitido: $($uri.Scheme)"; return $result
    }
    if ($uri.UserInfo) { $result.Reason = 'URL com credencial embutida'; return $result }
    if (-not $result.Host) { $result.Reason = 'URL sem host'; return $result }
    if ($result.Host -eq 'localhost' -or $result.Host.EndsWith('.localhost') -or
        $result.Host.EndsWith('.local') -or $result.Host.EndsWith('.internal') -or
        $result.Host.EndsWith('.home.arpa') -or $result.Host -eq 'metadata.google.internal') {
        $result.Reason = 'host local/interno'; return $result
    }
    $ip = $null
    if ([Net.IPAddress]::TryParse($result.Host.Trim('[', ']'), [ref]$ip)) {
        $bytes = $ip.GetAddressBytes()
        $private = $false
        if ($ip.AddressFamily -eq [Net.Sockets.AddressFamily]::InterNetwork) {
            $a = [int]$bytes[0]; $b = [int]$bytes[1]
            $private = ($a -eq 0 -or $a -eq 10 -or $a -eq 127 -or
                ($a -eq 169 -and $b -eq 254) -or
                ($a -eq 172 -and $b -ge 16 -and $b -le 31) -or
                ($a -eq 192 -and $b -eq 168) -or
                ($a -eq 100 -and $b -ge 64 -and $b -le 127) -or
                ($a -eq 198 -and ($b -eq 18 -or $b -eq 19)) -or
                $a -ge 224)
        } else {
            $private = [Net.IPAddress]::IsLoopback($ip) -or $ip.IsIPv6LinkLocal -or
                $ip.IsIPv6SiteLocal -or $ip.IsIPv6Multicast -or
                ($bytes[0] -band 0xfe) -eq 0xfc
        }
        if ($private) { $result.Reason = 'IP privado/reservado'; return $result }
    }
    $result.Ok = $true; $result.Reason = ''
    return $result
}

<#
.SYNOPSIS
  ◆ Get-UrlHostKey — Host normalizado para limite por domínio.
#>
function Get-UrlHostKey {
    param([string]$Url)
    $check = Test-SafePublicUrl $Url
    if ($check.Host) { return $check.Host }
    return 'invalid'
}

<#
.SYNOPSIS
  ◆ Get-CanonicalSiteKey — Chave de deduplicação por método e URL de sondagem.
#>
function Get-CanonicalSiteKey {
    param($Site)
    $method = ([string]$Site.method).ToUpperInvariant()
    if (-not $method) { $method = 'GET' }
    $url = [string]$Site.urlProbe
    if (-not $url) { $url = [string]$Site.url }
    $candidate = $url.Replace('{username}', 'xravm13test')
    $uri = $null
    if ([Uri]::TryCreate($candidate, [UriKind]::Absolute, [ref]$uri)) {
        $path = $uri.AbsolutePath
        if ($path.Length -gt 1) { $path = $path.TrimEnd('/') }
        $port = ''
        if (-not $uri.IsDefaultPort) { $port = ":$($uri.Port)" }
        $normalized = "$($uri.Scheme.ToLowerInvariant())://$($uri.Host.ToLowerInvariant())$port$path$($uri.Query)"
        $normalized = $normalized.Replace('xravm13test', '{username}')
    } else {
        $normalized = $url.Trim().ToLowerInvariant().TrimEnd('/')
    }
    $payload = [string]$Site.payload
    return "$method|$normalized|$payload"
}

<#
.SYNOPSIS
  ◆ Get-ResultKey — Identidade estável de um resultado para retomada/diff.
#>
function Get-ResultKey {
    param($Result)
    return ('{0}|{1}|{2}' -f ([string]$Result.username).ToLowerInvariant(),
        ([string]$Result.site).ToLowerInvariant(),
        ([string]$Result.url).ToLowerInvariant())
}

<#
.SYNOPSIS
  ✕ ConvertTo-CsvSafeText — Neutraliza fórmula de planilha em texto externo.
#>
function ConvertTo-CsvSafeText {
    param($Value)
    if ($null -eq $Value) { return '' }
    $text = [string]$Value
    if ($text -match '^\s*[=+\-@\t\r]') { return "'" + $text }
    return $text
}

<#
.SYNOPSIS
  ✕ ConvertTo-MarkdownSafe — Texto externo seguro para tabela Markdown.
#>
function ConvertTo-MarkdownSafe {
    param($Value)
    if ($null -eq $Value) { return '' }
    return (([string]$Value) -replace '[\r\n]+', ' ' -replace '\|', '\|' -replace '`', "'").Trim()
}

<#
.SYNOPSIS
  ⚿ Get-FileSha256 — SHA-256 de arquivo em hexadecimal minúsculo.
#>
function Get-FileSha256 {
    param([string]$Path)
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}

<#
.SYNOPSIS
  ▼ Write-TextAtomic — Grava em temporário no mesmo diretório e troca o destino.
#>
function Write-TextAtomic {
    param([string]$Path, [string]$Content)
    $full = [IO.Path]::GetFullPath($Path)
    $dir = Split-Path -Parent $full
    if ($dir -and -not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    $temp = Join-Path $dir ('.xravm13-' + [Guid]::NewGuid().ToString('N') + '.tmp')
    try {
        [IO.File]::WriteAllText($temp, $Content, (New-Object Text.UTF8Encoding($false)))
        if (Test-Path -LiteralPath $full) {
            try {
                [IO.File]::Replace($temp, $full, $null)
            } catch {
                $backup = "$full.bak-$([Guid]::NewGuid().ToString('N'))"
                Move-Item -LiteralPath $full -Destination $backup -Force
                try {
                    Move-Item -LiteralPath $temp -Destination $full -Force
                    Remove-Item -LiteralPath $backup -Force -ErrorAction SilentlyContinue
                } catch {
                    if (-not (Test-Path -LiteralPath $full)) {
                        Move-Item -LiteralPath $backup -Destination $full -Force
                    }
                    throw
                }
            }
        } else {
            Move-Item -LiteralPath $temp -Destination $full -Force
        }
    } finally {
        if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue }
    }
    return $full
}

<#
.SYNOPSIS
  ▼ Write-JsonAtomic — JSON atômico, compacto ou legível.
#>
function Write-JsonAtomic {
    param([string]$Path, $Value, [int]$Depth = 10, [switch]$Compress)
    $json = if ($Compress) {
        $Value | ConvertTo-Json -Depth $Depth -Compress
    } else {
        $Value | ConvertTo-Json -Depth $Depth
    }
    return Write-TextAtomic $Path ($json + "`n")
}
