<#
.SYNOPSIS
  ✦ worker.ps1 — Motor de verificação: roda em runspaces e no SelfTest.
#>

<#
.SYNOPSIS
  ✦ WorkerCode — verificação pública de um site, com evidência e confiança.
  Sem login, cookies ou credenciais. Bloqueio firme é inconclusivo.
#>
$script:WorkerCode = @'
param(
    [string]$SiteJson, [string]$Username, [int]$TimeoutSeconds,
    [string]$UserAgent, [string]$Proxy, [bool]$BrowserHeaders,
    [string]$MockJson = '', [bool]$FollowRedirects = $false, [int]$Attempt = 1
)

function Get-P($o, $n, $d) {
    if ($null -eq $o) { return $d }
    $p = $o.PSObject.Properties[$n]
    if ($null -eq $p -or $null -eq $p.Value) { return $d }
    return $p.Value
}
function Html-Decode([string]$t) {
    if (-not $t) { return '' }
    try { return [System.Net.WebUtility]::HtmlDecode($t) } catch { return $t }
}
function Clean-Text([string]$t) {
    if (-not $t) { return '' }
    $t = Html-Decode ($t -replace '<[^>]+>', ' ')
    $t = ($t -replace '\s+', ' ').Trim()
    if ($t.Length -gt 300) { $t = $t.Substring(0, 300) }
    return $t
}
function Normalize-ForMatch([string]$t) {
    if (-not $t) { return '' }
    $decomposed = $t.Normalize([Text.NormalizationForm]::FormD)
    $withoutMarks = $decomposed -replace '\p{Mn}', ''
    $lower = $withoutMarks.ToLowerInvariant()
    return (($lower -replace '[^a-z0-9]+', ' ') -replace '\s+', ' ').Trim()
}
function Test-PublicUrl([string]$Url) {
    $candidate = $Url.Replace('{username}', 'xravm13test')
    $uri = $null
    if (-not [Uri]::TryCreate($candidate, [UriKind]::Absolute, [ref]$uri)) {
        return [pscustomobject]@{ Ok = $false; Reason = 'URL inválida'; Uri = $null; Host = '' }
    }
    $hostName = $uri.Host.ToLowerInvariant()
    if ($uri.Scheme -notin @('http', 'https')) {
        return [pscustomobject]@{ Ok = $false; Reason = "esquema não permitido: $($uri.Scheme)"; Uri = $uri; Host = $hostName }
    }
    if ($uri.UserInfo) {
        return [pscustomobject]@{ Ok = $false; Reason = 'URL com credencial embutida'; Uri = $uri; Host = $hostName }
    }
    if ($hostName -eq 'localhost' -or $hostName.EndsWith('.localhost') -or
        $hostName.EndsWith('.local') -or $hostName.EndsWith('.internal') -or
        $hostName.EndsWith('.home.arpa') -or $hostName -eq 'metadata.google.internal') {
        return [pscustomobject]@{ Ok = $false; Reason = 'host local/interno'; Uri = $uri; Host = $hostName }
    }
    $ip = $null
    if ([Net.IPAddress]::TryParse($hostName.Trim('[', ']'), [ref]$ip)) {
        $bytes = $ip.GetAddressBytes(); $private = $false
        if ($ip.AddressFamily -eq [Net.Sockets.AddressFamily]::InterNetwork) {
            $a = [int]$bytes[0]; $b = [int]$bytes[1]
            $private = ($a -eq 0 -or $a -eq 10 -or $a -eq 127 -or
                ($a -eq 169 -and $b -eq 254) -or
                ($a -eq 172 -and $b -ge 16 -and $b -le 31) -or
                ($a -eq 192 -and $b -eq 168) -or
                ($a -eq 100 -and $b -ge 64 -and $b -le 127) -or
                ($a -eq 198 -and ($b -eq 18 -or $b -eq 19)) -or $a -ge 224)
        } else {
            $private = [Net.IPAddress]::IsLoopback($ip) -or $ip.IsIPv6LinkLocal -or
                $ip.IsIPv6SiteLocal -or $ip.IsIPv6Multicast -or
                ($bytes[0] -band 0xfe) -eq 0xfc
        }
        if ($private) {
            return [pscustomobject]@{ Ok = $false; Reason = 'IP privado/reservado'; Uri = $uri; Host = $hostName }
        }
    }
    return [pscustomobject]@{ Ok = $true; Reason = ''; Uri = $uri; Host = $hostName }
}
function Test-UsernameToken([string]$Text, [string]$User) {
    if (-not $Text -or -not $User) { return $false }
    $pattern = '(?i)(?<![A-Za-z0-9._\-])@?' + [regex]::Escape($User) + '(?![A-Za-z0-9._\-])'
    return $Text -match $pattern
}
function Get-TagAttributes([string]$Tag) {
    $attrs = @{}
    foreach ($m in [regex]::Matches($Tag, '([A-Za-z_:][A-Za-z0-9_:.\-]*)\s*=\s*(?:"([^"]*)"|''([^'']*)''|([^\s>]+))')) {
        $value = $m.Groups[2].Value
        if (-not $value) { $value = $m.Groups[3].Value }
        if (-not $value) { $value = $m.Groups[4].Value }
        $attrs[$m.Groups[1].Value.ToLowerInvariant()] = Html-Decode $value
    }
    return $attrs
}
function Resolve-PublicUrl([string]$Base, [string]$Value) {
    if (-not $Value) { return '' }
    try {
        $resolved = (New-Object Uri((New-Object Uri($Base)), $Value)).ToString()
        if ((Test-PublicUrl $resolved).Ok) { return $resolved }
    } catch {}
    return ''
}

$site = $SiteJson | ConvertFrom-Json
$started = Get-Date
$checkUser = $Username
$strip = [string](Get-P $site 'stripBadChar' '')
foreach ($ch in $strip.ToCharArray()) { $checkUser = $checkUser.Replace([string]$ch, '') }
$encoded = [Uri]::EscapeDataString($checkUser)
$profileUrl = ([string]$site.url).Replace('{username}', $encoded)
$probeTemplate = [string](Get-P $site 'urlProbe' '')
$probeUrl = $profileUrl
if ($probeTemplate) { $probeUrl = $probeTemplate.Replace('{username}', $encoded) }

$result = [ordered]@{
    username = $Username; site = [string]$site.name; aliases = @((Get-P $site 'aliases' @()))
    category = [string]$site.category; url = $profileUrl; probeUrl = $probeUrl
    status = 'Inconclusive'; confidence = 0; httpStatus = 0; finalUrl = ''
    title = ''; description = ''; image = ''; canonical = ''
    linkedHandles = @(); pivotDetails = @(); signals = @()
    evidence = [ordered]@{ positive = @(); negative = @(); caps = @() }
    blockReason = ''; error = ''; errorKind = ''; retryable = $false
    retryAfterSeconds = 0; attempts = [Math]::Max(1, $Attempt)
    redirectChain = @(); contentType = ''; bytesRead = 0; bodyTruncated = $false
    elapsedMs = 0; bodySha256 = ''; checkedAt = $started.ToString('o')
    source = [string](Get-P $site 'source' 'xravm13')
    sources = @((Get-P $site 'sources' @([string](Get-P $site 'source' 'xravm13'))))
}
$positive = New-Object System.Collections.Generic.List[string]
$negative = New-Object System.Collections.Generic.List[string]
$caps = New-Object System.Collections.Generic.List[string]
$addSignal = {
    param($List, [string]$Text)
    if ($Text -and -not $List.Contains($Text)) { $List.Add($Text) }
}

$regex = [string](Get-P $site 'regex' '')
if ($regex) {
    try {
        if ($checkUser -notmatch $regex) {
            $result.status = 'Invalid'
            $result.signals = @('regexCheck reprovou o formato')
            $result.evidence.negative = @($result.signals)
            $result.elapsedMs = [int]((Get-Date) - $started).TotalMilliseconds
            return [pscustomobject]$result
        }
    } catch { & $addSignal $caps 'regexCheck inválida na base (ignorada)' }
}
if ($checkUser -notmatch '^[A-Za-z0-9][A-Za-z0-9\._\-]{0,63}$') {
    $result.status = 'Invalid'; $result.signals = @('formato de username não suportado')
    $result.evidence.negative = @($result.signals)
    $result.elapsedMs = [int]((Get-Date) - $started).TotalMilliseconds
    return [pscustomobject]$result
}
$urlCheck = Test-PublicUrl $probeUrl
if (-not $urlCheck.Ok) {
    $result.status = 'Invalid'; $result.error = $urlCheck.Reason; $result.errorKind = 'unsafe_url'
    $result.signals = @("URL recusada antes da requisição: $($urlCheck.Reason)")
    $result.evidence.negative = @($result.signals)
    $result.elapsedMs = [int]((Get-Date) - $started).TotalMilliseconds
    return [pscustomobject]$result
}

$statusCode = 0; $body = ''; $finalUrl = $probeUrl; $location = ''
$redirectChain = @(); $contentType = ''; $retryAfterSeconds = 0
$bytesRead = 0; $bodyTruncated = $false; $bodyError = ''
if ($MockJson) {
    $mock = $MockJson | ConvertFrom-Json
    $statusCode = [int]$mock.status; $body = [string]$mock.body
    if ($mock.finalUrl) { $finalUrl = [string]$mock.finalUrl }
    if ($mock.location) { $location = [string]$mock.location }
    if ($mock.contentType) { $contentType = [string]$mock.contentType }
    if ($mock.retryAfterSeconds) { $retryAfterSeconds = [int]$mock.retryAfterSeconds }
    $bytesRead = [Text.Encoding]::UTF8.GetByteCount($body)
    if ($body) {
        $sha = [Security.Cryptography.SHA256]::Create()
        try {
            $result.bodySha256 = ([BitConverter]::ToString(
                $sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($body)))).Replace('-', '').ToLowerInvariant()
        } finally { $sha.Dispose() }
    }
} else {
    $client = $null; $cts = $null
    try {
        try { Add-Type -AssemblyName System.Net.Http -ErrorAction SilentlyContinue } catch {}
        if (-not $global:XravHttpClients) { $global:XravHttpClients = @{} }
        $clientKey = if ($Proxy) { "proxy:$Proxy" } else { 'system-proxy' }
        if (-not $global:XravHttpClients.ContainsKey($clientKey)) {
            $handler = New-Object System.Net.Http.HttpClientHandler
            $handler.AllowAutoRedirect = $false
            $handler.UseCookies = $false
            $decompression = [System.Net.DecompressionMethods]::GZip -bor
                [System.Net.DecompressionMethods]::Deflate
            try {
                $brotli = [Enum]::Parse([System.Net.DecompressionMethods], 'Brotli')
                $decompression = $decompression -bor $brotli
            } catch {}
            $handler.AutomaticDecompression = $decompression
            if ($handler.PSObject.Properties['MaxConnectionsPerServer']) {
                try { $handler.MaxConnectionsPerServer = 4 } catch {}
            }
            if ($Proxy) {
                $proxyCheck = Test-PublicUrl $Proxy
                # Proxy local explicitamente informado pelo operador é permitido;
                # a validação acima só barra esquema/credencial quando aplicável.
                $proxyUri = $null
                if (-not [Uri]::TryCreate($Proxy, [UriKind]::Absolute, [ref]$proxyUri) -or
                    $proxyUri.Scheme -notin @('http', 'https') -or $proxyUri.UserInfo) {
                    throw 'Proxy inválido: use http://host:porta ou https://host:porta, sem credencial embutida'
                }
                $handler.UseProxy = $true
                $handler.Proxy = New-Object System.Net.WebProxy($Proxy)
            }
            $newClient = New-Object System.Net.Http.HttpClient($handler)
            $newClient.Timeout = [TimeSpan]::FromMilliseconds(-1)
            $global:XravHttpClients[$clientKey] = $newClient
        }
        $client = $global:XravHttpClients[$clientKey]
        $cts = New-Object Threading.CancellationTokenSource(
            [TimeSpan]::FromSeconds([Math]::Max(1, $TimeoutSeconds)))
        $methodName = ([string](Get-P $site 'method' 'GET')).ToUpperInvariant()
        if ($methodName -notin @('GET', 'HEAD', 'POST')) { $methodName = 'GET' }
        $currentUrl = $probeUrl
        for ($hop = 0; $hop -le 3; $hop++) {
            $currentCheck = Test-PublicUrl $currentUrl
            if (-not $currentCheck.Ok) {
                throw "Redirect recusado: $($currentCheck.Reason)"
            }
            $request = New-Object System.Net.Http.HttpRequestMessage(
                (New-Object System.Net.Http.HttpMethod($methodName)), $currentUrl)
            if ($request.PSObject.Properties['VersionPolicy']) {
                try {
                    $request.Version = [Version]'2.0'
                    $request.VersionPolicy = [Enum]::Parse(
                        $request.VersionPolicy.GetType(), 'RequestVersionOrLower')
                } catch {}
            }
            $response = $null
            try {
                [void]$request.Headers.TryAddWithoutValidation('User-Agent', $UserAgent)
                [void]$request.Headers.TryAddWithoutValidation('Accept',
                    'text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8')
                [void]$request.Headers.TryAddWithoutValidation('Accept-Language',
                    'pt-BR,pt;q=0.9,en-US;q=0.8,en;q=0.7')
                if ($BrowserHeaders) {
                    [void]$request.Headers.TryAddWithoutValidation('Sec-Fetch-Dest', 'document')
                    [void]$request.Headers.TryAddWithoutValidation('Sec-Fetch-Mode', 'navigate')
                    [void]$request.Headers.TryAddWithoutValidation('Sec-Fetch-Site',
                        $(if ($hop -gt 0 -or $Attempt -gt 1) { 'same-origin' } else { 'none' }))
                    if ($methodName -eq 'GET') {
                        [void]$request.Headers.TryAddWithoutValidation('Sec-Fetch-User', '?1')
                    }
                    [void]$request.Headers.TryAddWithoutValidation('Upgrade-Insecure-Requests', '1')
                    if ($UserAgent -match 'Chrome/(\d+)') {
                        $chromeMajor = $Matches[1]
                        [void]$request.Headers.TryAddWithoutValidation('Sec-CH-UA',
                            "`"Chromium`";v=`"$chromeMajor`", `"Google Chrome`";v=`"$chromeMajor`", `"Not_A Brand`";v=`"24`"")
                        [void]$request.Headers.TryAddWithoutValidation('Sec-CH-UA-Mobile', '?0')
                        $platform = if ($UserAgent -match 'Windows') { 'Windows' }
                            elseif ($UserAgent -match 'Android') { 'Android' }
                            elseif ($UserAgent -match 'Macintosh') { 'macOS' }
                            else { 'Linux' }
                        [void]$request.Headers.TryAddWithoutValidation('Sec-CH-UA-Platform',
                            "`"$platform`"")
                    }
                    # Segunda tentativa após 403 leve: navegação a partir da
                    # página inicial pública do próprio site, sem cookies.
                    if ($Attempt -gt 1 -and $methodName -eq 'GET') {
                        $origin = '{0}://{1}/' -f $currentCheck.Uri.Scheme, $currentCheck.Uri.Authority
                        [void]$request.Headers.TryAddWithoutValidation('Referer', $origin)
                    }
                }
                $headers = Get-P $site 'headers' $null
                if ($headers) {
                    $allowedHeaders = @('accept', 'accept-language', 'content-type', 'x-requested-with')
                    foreach ($hp in $headers.PSObject.Properties) {
                        if ($allowedHeaders -notcontains $hp.Name.ToLowerInvariant()) { continue }
                        $value = ([string]$hp.Value).Trim()
                        if ($value -and $value.Length -le 300 -and $value -notmatch '[\r\n]') {
                            [void]$request.Headers.TryAddWithoutValidation($hp.Name, $value)
                        }
                    }
                }
                $payload = [string](Get-P $site 'payload' '')
                if ($payload -and $methodName -eq 'POST') {
                    if ($payload.Length -gt 16384) { throw 'Payload da base excede 16 KB' }
                    $isJson = $payload -match '^\s*[\{\[]'
                    if ($isJson) {
                        $jsonUser = ($checkUser | ConvertTo-Json -Compress)
                        $jsonUser = $jsonUser.Substring(1, $jsonUser.Length - 2)
                        $payload = $payload.Replace('{username}', $jsonUser)
                    } else {
                        $payload = $payload.Replace('{username}',
                            [Uri]::EscapeDataString($checkUser))
                    }
                    $payloadType = if ($isJson) { 'application/json' } else {
                        'application/x-www-form-urlencoded' }
                    $request.Content = New-Object System.Net.Http.StringContent(
                        $payload, [Text.Encoding]::UTF8, $payloadType)
                }
                $response = $client.SendAsync($request,
                    [System.Net.Http.HttpCompletionOption]::ResponseHeadersRead,
                    $cts.Token).GetAwaiter().GetResult()
                $statusCode = [int]$response.StatusCode
                $finalUrl = $currentUrl
                $location = ''
                if ($response.Headers.Location) {
                    $location = $response.Headers.Location.ToString()
                    try {
                        $finalUrl = (New-Object Uri((New-Object Uri($currentUrl)), $location)).ToString()
                    } catch { $finalUrl = $location }
                }
                if ($response.Headers.RetryAfter) {
                    if ($response.Headers.RetryAfter.Delta) {
                        $retryAfterSeconds = [int][Math]::Ceiling(
                            $response.Headers.RetryAfter.Delta.TotalSeconds)
                    } elseif ($response.Headers.RetryAfter.Date) {
                        $retryAfterSeconds = [int][Math]::Ceiling(
                            ($response.Headers.RetryAfter.Date.UtcDateTime - [DateTime]::UtcNow).TotalSeconds)
                    }
                    if ($retryAfterSeconds -lt 0) { $retryAfterSeconds = 0 }
                }
                if ($response.Content -and $response.Content.Headers.ContentType) {
                    $contentType = $response.Content.Headers.ContentType.ToString()
                }
                $isRedirect = $statusCode -ge 300 -and $statusCode -lt 400 -and $location
                if ($isRedirect) {
                    $redirectChain += [ordered]@{
                        from = $currentUrl; to = $finalUrl; httpStatus = $statusCode }
                    $nextCheck = Test-PublicUrl $finalUrl
                    $sameHost = $nextCheck.Ok -and (
                        $nextCheck.Host -eq $currentCheck.Host -or
                        $nextCheck.Host.EndsWith('.' + $currentCheck.Host) -or
                        $currentCheck.Host.EndsWith('.' + $nextCheck.Host))
                    # Migração de domínio do mesmo serviço (threads.net ->
                    # threads.com): mesmo nome, outro TLD, caminho com o
                    # username. Segue para ler a página final de verdade.
                    if (-not $sameHost -and $nextCheck.Ok) {
                        $curLabel = ($currentCheck.Host -replace '^www\.', '') -split '\.' | Select-Object -First 1
                        $nextLabel = ($nextCheck.Host -replace '^www\.', '') -split '\.' | Select-Object -First 1
                        if ($curLabel -and $curLabel -eq $nextLabel -and
                            (Test-UsernameToken $finalUrl $checkUser)) { $sameHost = $true }
                    }
                    $loginPath = $finalUrl -match '/(login|signin|sign-in|signup|register)([/?#]|$)'
                    if ($FollowRedirects -and $hop -lt 3 -and $methodName -in @('GET', 'HEAD') -and
                        $sameHost -and -not $loginPath) {
                        $currentUrl = $finalUrl
                        continue
                    }
                }
                if ($response.Content -and $methodName -ne 'HEAD') {
                    $stream = $null; $memory = $null; $sha = $null
                    try {
                        $stream = $response.Content.ReadAsStreamAsync().GetAwaiter().GetResult()
                        $memory = New-Object IO.MemoryStream
                        $sha = [Security.Cryptography.SHA256]::Create()
                        $buffer = New-Object byte[] 8192
                        $limit = 524288
                        while ($true) {
                            $read = $stream.ReadAsync($buffer, 0, $buffer.Length, $cts.Token).
                                GetAwaiter().GetResult()
                            if ($read -le 0) { break }
                            $bytesRead += $read
                            $remaining = $limit - [int]$memory.Length
                            if ($remaining -gt 0) {
                                $take = [Math]::Min($read, $remaining)
                                $memory.Write($buffer, 0, $take)
                                [void]$sha.TransformBlock($buffer, 0, $take, $buffer, 0)
                                if ($take -lt $read) { $bodyTruncated = $true; break }
                            } else {
                                $bodyTruncated = $true; break
                            }
                        }
                        [void]$sha.TransformFinalBlock((New-Object byte[] 0), 0, 0)
                        $result.bodySha256 = ([BitConverter]::ToString($sha.Hash)).
                            Replace('-', '').ToLowerInvariant()
                        $encoding = [Text.Encoding]::UTF8
                        if ($contentType -match '(?i)charset=([A-Za-z0-9._\-]+)') {
                            try { $encoding = [Text.Encoding]::GetEncoding($Matches[1]) } catch {}
                        }
                        $body = $encoding.GetString($memory.ToArray())
                    } catch {
                        $bodyError = $_.Exception.Message
                        if ($_.Exception.InnerException) {
                            $bodyError = $_.Exception.InnerException.Message
                        }
                    } finally {
                        if ($sha) { $sha.Dispose() }
                        if ($memory) { $memory.Dispose() }
                        if ($stream) { $stream.Dispose() }
                    }
                }
                break
            } finally {
                if ($response) { $response.Dispose() }
                $request.Dispose()
            }
        }
    } catch {
        $msg = $_.Exception.Message
        $inner = $_.Exception.InnerException
        while ($inner) { $msg = $inner.Message; $inner = $inner.InnerException }
        $result.status = 'Error'; $result.error = $msg
        $result.errorKind = if ($cts -and $cts.IsCancellationRequested) { 'timeout' }
            elseif ($msg -match '(?i)name or service|no such host|dns|nodename') { 'dns' }
            elseif ($msg -match '(?i)ssl|tls|certificate') { 'tls' }
            elseif ($msg -match '(?i)proxy') { 'proxy' }
            else { 'network' }
        $result.retryable = $result.errorKind -in @('timeout', 'dns', 'network')
        $result.httpStatus = $statusCode; $result.finalUrl = $finalUrl
        $result.redirectChain = @($redirectChain)
        $result.signals = @("erro de rede ($($result.errorKind)): $msg")
        $result.evidence.negative = @($result.signals)
        $result.elapsedMs = [int]((Get-Date) - $started).TotalMilliseconds
        return [pscustomobject]$result
    } finally {
        if ($cts) { $cts.Dispose() }
    }
}

$result.httpStatus = $statusCode
$result.finalUrl = $finalUrl
$result.redirectChain = @($redirectChain)
$result.contentType = $contentType
$result.bytesRead = $bytesRead
$result.bodyTruncated = $bodyTruncated
$result.retryAfterSeconds = $retryAfterSeconds
if ($bodyError) {
    & $addSignal $caps "corpo interrompido após HTTP $statusCode; classificação usa o trecho recebido"
    $result.error = $bodyError; $result.errorKind = 'body_read'
}
if ($bodyTruncated) {
    & $addSignal $caps 'corpo truncado em 512 KB para limitar memória e banda'
}

$check = [string](Get-P $site 'check' 'status_code')
$presence = @((Get-P $site 'presence' @()) | Where-Object { $_ })
$absence = @((Get-P $site 'absence' @()) | Where-Object { $_ })
$bodyLower = $body.ToLowerInvariant()
$userLower = $checkUser.ToLowerInvariant()
$presenceHit = $false; $presenceSpecificHit = $false; $absenceHit = $false
$presenceGenericHit = $false; $presenceSubstantiveHit = $false
$genericPresenceTerms = @('simple machines', 'powered by', 'phpbb', 'xenforo',
    'vbulletin', 'mybb', 'discourse', 'wordpress', 'copyright',
    'all rights reserved', 'forum software', 'community forum')
$normalizedSiteName = Normalize-ForMatch ([string]$site.name)
foreach ($p in $presence) {
    $needle = ([string]$p).Replace('{username}', $checkUser)
    if ($needle -and $bodyLower.Contains($needle.ToLowerInvariant())) {
        $presenceHit = $true
        if (([string]$p).Contains('{username}') -or
            $needle.ToLowerInvariant().Contains($userLower)) {
            $presenceSpecificHit = $true
        }
        $normalizedNeedle = Normalize-ForMatch $needle
        $isGenericPresence = $normalizedNeedle -eq $normalizedSiteName
        if (-not $isGenericPresence) {
            foreach ($term in $genericPresenceTerms) {
                if ($normalizedNeedle.Contains($term)) {
                    $isGenericPresence = $true; break
                }
            }
        }
        if ($isGenericPresence) { $presenceGenericHit = $true }
        else { $presenceSubstantiveHit = $true }
    }
}
foreach ($a in $absence) {
    $needle = ([string]$a).Replace('{username}', $checkUser)
    if ($needle -and $bodyLower.Contains($needle.ToLowerInvariant())) { $absenceHit = $true }
}

# Metadados públicos, com atributos em qualquer ordem.
if ($body -match '(?is)<title[^>]*>(.*?)</title>') { $result.title = Clean-Text $Matches[1] }
$meta = @{}
foreach ($tagMatch in [regex]::Matches($body, '(?is)<meta\b[^>]*>')) {
    $attrs = Get-TagAttributes $tagMatch.Value
    $key = ''
    if ($attrs.ContainsKey('property')) { $key = $attrs['property'].ToLowerInvariant() }
    elseif ($attrs.ContainsKey('name')) { $key = $attrs['name'].ToLowerInvariant() }
    if ($key -and $attrs.ContainsKey('content') -and -not $meta.ContainsKey($key)) {
        $meta[$key] = $attrs['content']
    }
}
if (-not $result.title -and $meta.ContainsKey('og:title')) {
    $result.title = Clean-Text $meta['og:title']
}
if (-not $result.title -and $meta.ContainsKey('twitter:title')) {
    $result.title = Clean-Text $meta['twitter:title']
}
foreach ($key in @('description', 'og:description', 'twitter:description')) {
    if (-not $result.description -and $meta.ContainsKey($key)) {
        $result.description = Clean-Text $meta[$key]
    }
}
foreach ($key in @('og:image', 'twitter:image', 'twitter:image:src')) {
    if (-not $result.image -and $meta.ContainsKey($key)) {
        $result.image = Resolve-PublicUrl $finalUrl $meta[$key]
    }
}
foreach ($tagMatch in [regex]::Matches($body, '(?is)<link\b[^>]*>')) {
    $attrs = Get-TagAttributes $tagMatch.Value
    if ($attrs.ContainsKey('rel') -and $attrs['rel'] -match '(?i)(^|\s)canonical(\s|$)' -and
        $attrs.ContainsKey('href')) {
        $result.canonical = Resolve-PublicUrl $finalUrl $attrs['href']
        break
    }
}

$titleEvidence = Test-UsernameToken $result.title $checkUser
$titleExactEvidence = $result.title -match ('(?i)^@?' + [regex]::Escape($checkUser) +
    '(\s|[·|:\-–—(]|$)')
$descriptionEvidence = Test-UsernameToken $result.description $checkUser
$canonicalEvidence = $false
if ($result.canonical) {
    try {
        $canonicalUri = New-Object Uri($result.canonical)
        $segments = @($canonicalUri.AbsolutePath -split '/' |
            ForEach-Object { [Uri]::UnescapeDataString($_).TrimStart('@') })
        $canonicalEvidence = $segments -contains $checkUser -or
            $canonicalUri.Query -match ('(?i)(^|[?&])(user|username|handle)=' +
                [regex]::Escape($encoded) + '(&|$)')
    } catch {}
}
$userEvidence = $presenceHit -or $titleEvidence -or $canonicalEvidence -or $descriptionEvidence
# Evidência específica é a que liga a página ao username. Marcador genérico
# da plataforma (ex.: "Simple Machines" no rodapé) não salva página de erro.
# Canonical autorreferente aparece até em soft-404: sozinho, não é evidência
# específica para salvar página de erro.
$specificEvidence = $presenceSpecificHit -or $titleEvidence -or
    $descriptionEvidence

# Filtro anti-vazio: termos normalizados (sem acento/pontuação) de ausência
# e de página de erro. Perfil inexistente não deve ser informado como achado.
$normalizedBody = Normalize-ForMatch $body
$normalizedTitle = Normalize-ForMatch $result.title
# Texto visível: sem script/style/svg. Página de erro de SPA vem com bundle
# gigante, mas a frase de 404 está no texto que a pessoa vê.
$visibleHtml = [regex]::Replace($body, '(?is)<(script|style|noscript|svg)\b.*?</\1>', ' ')
$visibleText = [regex]::Replace($visibleHtml, '(?is)<[^>]+>', ' ')
$normalizedVisible = Normalize-ForMatch ([Net.WebUtility]::HtmlDecode($visibleText))
$genericStrong = @('user does not exist', 'username does not exist', 'no such user',
    'user not found', 'profile not found', 'account does not exist',
    'this user does not exist', 'member does not exist', 'member not found',
    'requested member could not be found', 'requested user does not exist',
    'requested user could not be found', 'user profile not found',
    'profile could not be found', 'account not found', 'no user found',
    'no profile found', 'unknown user', 'invalid user',
    'the user whose profile you are trying to view does not exist',
    'usuario nao encontrado', 'perfil nao encontrado', 'conta nao encontrada',
    'nao existe uma conta', 'usuario inexistente', 'perfil inexistente',
    'conta inexistente', 'esse usuario nao existe', 'este perfil nao existe',
    'perfil nao existe', 'conta nao existe', 'usuario nao existe',
    'nao encontramos esse usuario', 'nao encontramos esse perfil',
    'nao foi possivel encontrar o perfil', 'nao foi possivel encontrar o usuario',
    'usuario no encontrado', 'perfil no encontrado', 'utilisateur introuvable',
    'benutzer nicht gefunden', 'procurando alguem', 'looking for someone',
    'a pessoa que voce esta procurando', 'the person you are looking for',
    'esta pagina nao esta disponivel',
    'nem todos os que vagueiam estao perdidos',
    'mas esta pagina esta', 'o link nao esta funcionando ou a pagina nao existe',
    'not all those who wander are lost', 'but this page is',
    'the link you followed may be broken', 'sorry this page isnt available',
    'desculpe esta pagina nao esta disponivel')
$genericError = @('an error has occurred', 'error has occurred',
    'ocorreu um erro', 'ha ocurrido un error', 'something went wrong',
    'algo deu errado', 'an unexpected error occurred', 'unexpected error',
    'erro inesperado', 'page not found', 'pagina nao encontrada',
    '404 not found', 'error 404', 'http 404', 'this page does not exist',
    'page does not exist', 'pagina nao existe', 'this page is not available',
    'page not available', 'pagina nao disponivel', 'content not found',
    'content unavailable', 'this content is not available',
    'conteudo nao disponivel', 'nothing found', 'nenhum resultado',
    'sem resultados', 'the page you requested does not exist',
    'the requested page could not be found',
    'we could not find the page you were looking for',
    'could not find the page you were looking for',
    'we couldnt find the page', 'we cant find that page',
    'sorry we couldnt find', 'page you were looking for could not be found',
    'nao conseguimos encontrar a pagina', 'pagina que voce procura nao',
    'oops page not found', '404 page not found', 'http 404 page not found')
$genericStrongHit = $false; $genericErrorHit = $false; $genericTerm = ''
foreach ($needle in $genericStrong) {
    if ($normalizedBody.Contains($needle)) {
        $genericStrongHit = $true; $genericTerm = $needle; break
    }
}
if (-not $genericStrongHit -and
    ($bodyLower.Contains('пользователь не найден') -or
     $bodyLower.Contains('такой страницы нет'))) {
    $genericStrongHit = $true; $genericTerm = 'ausência genérica'
}
if (-not $genericStrongHit) {
    foreach ($needle in $genericError) {
        if ($normalizedTitle.Contains($needle) -or
            $normalizedVisible.Contains($needle) -or
            ($body.Length -lt 30000 -and $normalizedBody.Contains($needle))) {
            $genericErrorHit = $true; $genericTerm = $needle; break
        }
    }
}
if (-not $genericStrongHit -and -not $genericErrorHit -and
    $normalizedTitle -match '^(error|erro|oops|404|not found|nao encontrado)( |$)' -or
    $normalizedTitle -match '(^| )(404|page not found)( |$)' -or
    $normalizedVisible -match '(^| )404 (we could not find|page not found|not found)( |$)') {
    $genericErrorHit = $true; $genericTerm = $normalizedTitle
}
$genericAbsenceHit = $genericStrongHit -or $genericErrorHit
if ($genericAbsenceHit -and -not $specificEvidence) {
    $absenceHit = $true
    & $addSignal $negative "filtro anti-vazio: página de ausência/erro ('$genericTerm')"
    if ($presenceHit) {
        & $addSignal $caps 'marcador genérico da plataforma ignorado diante da página de ausência/erro'
    }
} elseif ($genericAbsenceHit -and $specificEvidence) {
    & $addSignal $caps 'texto genérico de ausência/erro ignorado porque há evidência específica do username'
}

$strongBlocked = @('client challenge', 'checking your browser', 'verify you are human',
    'are you a robot', 'attention required', 'complete the captcha',
    'just a moment', 'um momento, por favor', 'aguarde um momento',
    'checking if the site connection is secure',
    'please wait while we verify', 'verifying you are human',
    'please enable javascript and cookies to continue', 'please log in to continue',
    'sign in to continue', 'login required', 'access to this page has been denied')
$weakBlocked = @('captcha', 'cloudflare', 'access denied', 'rate limit',
    'too many requests', 'bot detection')
$strongBlockedHit = $false; $weakBlockedHit = $false
foreach ($word in $strongBlocked) {
    if ($bodyLower.Contains($word)) { $strongBlockedHit = $true; break }
}
foreach ($word in $weakBlocked) {
    if ($bodyLower.Contains($word)) { $weakBlockedHit = $true; break }
}

# Pivots estruturados: somente links declarados como rel="me" ou URLs na
# descrição pública. Links de navegação/rodapé não viram pivot.
$pivotPatterns = @(
    @{ Platform = 'GitHub'; Pattern = 'github\.com/([A-Za-z0-9\-]{1,39})'; Url = 'https://github.com/{handle}' },
    @{ Platform = 'GitLab'; Pattern = 'gitlab\.com/([A-Za-z0-9\._\-]{1,50})'; Url = 'https://gitlab.com/{handle}' },
    @{ Platform = 'Instagram'; Pattern = 'instagram\.com/([A-Za-z0-9\._]{1,30})'; Url = 'https://instagram.com/{handle}' },
    @{ Platform = 'X'; Pattern = '(?:twitter|x)\.com/([A-Za-z0-9_]{1,15})'; Url = 'https://x.com/{handle}' },
    @{ Platform = 'Telegram'; Pattern = 't\.me/([A-Za-z0-9_]{3,32})'; Url = 'https://t.me/{handle}' },
    @{ Platform = 'YouTube'; Pattern = 'youtube\.com/@([A-Za-z0-9\._\-]{3,30})'; Url = 'https://youtube.com/@{handle}' },
    @{ Platform = 'Twitch'; Pattern = 'twitch\.tv/([A-Za-z0-9_]{3,25})'; Url = 'https://twitch.tv/{handle}' },
    @{ Platform = 'Reddit'; Pattern = 'reddit\.com/user/([A-Za-z0-9_\-]{3,20})'; Url = 'https://reddit.com/user/{handle}' },
    @{ Platform = 'Linktree'; Pattern = 'linktr\.ee/([A-Za-z0-9\._\-]{1,30})'; Url = 'https://linktr.ee/{handle}' },
    @{ Platform = 'Bluesky'; Pattern = 'bsky\.app/profile/([A-Za-z0-9\.\-]{3,60})'; Url = 'https://bsky.app/profile/{handle}' },
    @{ Platform = 'Mastodon'; Pattern = 'mastodon\.social/@([A-Za-z0-9_]{1,30})'; Url = 'https://mastodon.social/@{handle}' },
    @{ Platform = 'dev.to'; Pattern = 'dev\.to/([A-Za-z0-9_]{1,30})'; Url = 'https://dev.to/{handle}' },
    @{ Platform = 'Medium'; Pattern = 'medium\.com/@([A-Za-z0-9_]{1,40})'; Url = 'https://medium.com/@{handle}' },
    @{ Platform = 'TabNews'; Pattern = 'tabnews\.com\.br/([A-Za-z0-9_\-]{1,40})'; Url = 'https://tabnews.com.br/{handle}' }
)
$reserved = @('login','signup','sign-up','about','help','support','explore','search',
    'settings','home','terms','privacy','features','pricing','blog','api','www',
    'share','intent','oauth','auth','account','accounts','profile','user','users',
    'channel','watch','results','status','hashtag','p','reel','stories','direct',
    'marketplace','trending','topics','collections','events','sponsors','security',
    'enterprise','team','solutions','resources','open-source','get-started','skills')
$pivotSources = New-Object System.Collections.Generic.List[string]
foreach ($tagMatch in [regex]::Matches($body, '(?is)<a\b[^>]*>')) {
    $attrs = Get-TagAttributes $tagMatch.Value
    if ($attrs.ContainsKey('rel') -and $attrs['rel'] -match '(?i)(^|\s)me(\s|$)' -and
        $attrs.ContainsKey('href')) {
        $pivotSources.Add([Net.WebUtility]::HtmlDecode($attrs['href']))
    }
}
if ($result.description) { $pivotSources.Add($result.description) }
$pivotText = $pivotSources -join "`n"
$pivotDetails = @(); $pivotKeys = @{}; $sameHandleSeen = $false
foreach ($definition in $pivotPatterns) {
    foreach ($match in [regex]::Matches($pivotText, $definition.Pattern, 'IgnoreCase')) {
        $handle = $match.Groups[1].Value.TrimEnd('.')
        $handleLower = $handle.ToLowerInvariant()
        if (-not $handle -or $reserved -contains $handleLower) { continue }
        if ($handleLower -eq $userLower) { $sameHandleSeen = $true; continue }
        $key = "$($definition.Platform)|$handleLower"
        if ($pivotKeys.ContainsKey($key)) { continue }
        $pivotKeys[$key] = $true
        $pivotDetails += [ordered]@{
            platform = $definition.Platform; handle = $handle
            url = $definition.Url.Replace('{handle}', [Uri]::EscapeDataString($handle))
            sourceSite = [string]$site.name; sourceUrl = $profileUrl
        }
        if ($pivotDetails.Count -ge 12) { break }
    }
    if ($pivotDetails.Count -ge 12) { break }
}
if ($sameHandleSeen) {
    & $addSignal $positive 'mesmo handle em link rel=me/descrição pública'
}

$is2xx = $statusCode -ge 200 -and $statusCode -lt 300
$is3xx = $statusCode -ge 300 -and $statusCode -lt 400
$isMissingCode = $statusCode -in @(404, 410)
$isBlockedCode = $statusCode -in @(401, 403, 429, 451)
$score = 0

# HTTP 403 com evidência pública específica do username, ou com marcador
# de ausência, não é bloqueio cego: classifica pelo conteúdo recebido.
$blockedCodeWithContent = $statusCode -eq 403 -and -not $strongBlockedHit -and
    ($specificEvidence -or $absenceHit)
if ($statusCode -ge 500 -or $statusCode -in @(408, 425)) {
    $result.status = 'Error'; $result.errorKind = 'http_transient'
    $result.error = "HTTP $statusCode"
    $result.retryable = $true
    & $addSignal $negative "falha transitória do servidor (HTTP $statusCode)"
} elseif ((($isBlockedCode -and -not $blockedCodeWithContent) -or $strongBlockedHit -or
    ($weakBlockedHit -and -not $userEvidence -and $statusCode -ne 404 -and
     ($result.title -match '(?i)challenge|captcha|access denied|attention required' -or
      $body.Length -lt 30000)))) {
    $result.status = 'Blocked'; $score = 0
    $result.blockReason = if ($statusCode -eq 429) { 'rate_limit' }
        elseif ($statusCode -eq 401) { 'login_required' }
        elseif ($statusCode -eq 451) { 'legal_or_geo' }
        elseif ($strongBlockedHit) { 'challenge_or_login_wall' }
        else { 'anti_bot_or_access_denied' }
    # Uma nova tentativa espaçada só para rate limit e 403 leve, sem
    # CAPTCHA/login: a segunda sondagem usa Referer da página inicial.
    $result.retryable = $statusCode -eq 429 -or
        ($statusCode -eq 403 -and -not $strongBlockedHit)
    & $addSignal $negative "bloqueio/login/challenge (HTTP $statusCode; $($result.blockReason))"
} elseif ($genericAbsenceHit -and -not $specificEvidence -and
    ($genericErrorHit -or -not $presenceSubstantiveHit)) {
    $score = if ($genericStrongHit) { -88 } else { -58 }
} elseif ($absenceHit -and -not $specificEvidence -and $presenceHit -and
    -not $presenceSubstantiveHit) {
    $score = -82
    & $addSignal $negative 'marcador de ausência presente'
    & $addSignal $caps 'marcador genérico da plataforma ignorado diante do marcador de ausência'
} elseif ($presenceHit -and $absenceHit) {
    $score = 45
    & $addSignal $positive 'marcador de existência presente'
    & $addSignal $negative 'marcador de ausência também presente'
    & $addSignal $caps 'sinais conflitantes limitam a confiança'
} elseif ($check -eq 'wmn') {
    $eCode = [int](Get-P $site 'foundCode' 200)
    $mCode = [int](Get-P $site 'missingCode' 404)
    if ($statusCode -eq $eCode -and $presenceHit) {
        $score = 94; & $addSignal $positive 'código esperado + marcador de existência'
    } elseif ($statusCode -eq $mCode -and $absenceHit) {
        $score = -94; & $addSignal $negative 'código esperado + marcador de ausência'
    } elseif ($statusCode -eq $mCode -and $is3xx -and
        $finalUrl -match '/(login|signin|sign-in)([/?#]|$)') {
        $score = -82; & $addSignal $negative 'redirect para login no lugar do perfil (ausência)'
    } elseif ($absenceHit) {
        $score = -82; & $addSignal $negative 'marcador de ausência presente'
    } elseif ($presenceHit -and $is2xx) {
        $score = 82; & $addSignal $positive 'marcador de existência presente'
    } elseif ($is2xx -and $presence.Count -gt 0 -and -not $userEvidence) {
        $score = -52; & $addSignal $negative 'marcador de existência ausente em página genérica (soft-404 provável)'
    } elseif ($isMissingCode) {
        $score = -76; & $addSignal $negative "HTTP $statusCode"
    } elseif ($statusCode -eq $eCode) {
        $score = 35; & $addSignal $caps 'código esperado sem marcador textual'
    } else {
        $score = 10; & $addSignal $caps "sinais insuficientes (HTTP $statusCode)"
    }
} elseif ($check -eq 'message') {
    if ($absenceHit) {
        $score = -88; & $addSignal $negative 'mensagem de ausência encontrada'
    } elseif ($presenceHit -and ($is2xx -or $is3xx)) {
        $score = 88; & $addSignal $positive 'marcador de existência encontrado'
    } elseif ($isMissingCode) {
        $score = -80; & $addSignal $negative "HTTP $statusCode"
    } elseif ($is2xx -and $presence.Count -gt 0 -and -not $userEvidence) {
        $score = -48; & $addSignal $negative 'marcador de existência ausente em página genérica (soft-404 provável)'
    } elseif ($is2xx) {
        $score = 24; & $addSignal $caps 'HTTP 2xx sem marcador (possível soft-404)'
    } else {
        $score = 5; & $addSignal $caps "inconclusivo (HTTP $statusCode)"
    }
} elseif ($check -eq 'response_url') {
    $errorUrl = [string](Get-P $site 'errorUrl' '')
    if ($is3xx) {
        if ($errorUrl -and $finalUrl.ToLowerInvariant().Contains($errorUrl.ToLowerInvariant())) {
            $score = -88; & $addSignal $negative 'redirect para URL de erro'
        } elseif ($finalUrl -match '/(login|signin|sign-in|signup|register)([/?#]|$)') {
            $result.status = 'Blocked'; $result.blockReason = 'login_required'; $score = 0
            & $addSignal $negative 'redirect para login'
        } elseif (Test-UsernameToken $finalUrl $checkUser) {
            $score = 58; & $addSignal $positive 'redirect mantém o username no destino'
        } else {
            $score = -58; & $addSignal $negative 'redirect sem o username'
        }
    } elseif ($is2xx -and $absenceHit) {
        $score = -85; & $addSignal $negative 'ausência indicada em página 2xx'
    } elseif ($is2xx) {
        $score = 49; & $addSignal $positive 'sem redirect de erro, HTTP 2xx'
        & $addSignal $caps 'método response_url sem evidência textual tem teto de Possible'
    } elseif ($isMissingCode) {
        $score = -82; & $addSignal $negative "HTTP $statusCode"
    } else {
        $score = 5; & $addSignal $caps "inconclusivo (HTTP $statusCode)"
    }
} else {
    if ($isMissingCode) {
        $score = -84; & $addSignal $negative "HTTP $statusCode"
    } elseif ($absenceHit) {
        $score = -84; & $addSignal $negative 'mensagem de ausência em página 2xx (soft-404)'
    } elseif ($is2xx) {
        $score = 30; & $addSignal $positive 'HTTP 2xx (sinal fraco isolado)'
        if ($presenceHit) { $score += 42; & $addSignal $positive 'marcador de existência' }
    } elseif ($is3xx) {
        if ($finalUrl -match '/(login|signin|sign-in|signup|register)([/?#]|$)') {
            $result.status = 'Blocked'; $result.blockReason = 'login_required'; $score = 0
            & $addSignal $negative 'redirect para login'
        } elseif (Test-UsernameToken $finalUrl $checkUser) {
            $score = 52; & $addSignal $positive 'redirect mantém o username no destino'
        } elseif ($finalUrl -match '^https?://[^/]+/?([?#].*)?$') {
            $score = -52; & $addSignal $negative 'redirect para a página inicial'
        } else {
            $score = -45; & $addSignal $negative 'redirect sem o username'
        }
    } else {
        $score = 5; & $addSignal $caps "inconclusivo (HTTP $statusCode)"
    }
}

if ($result.status -notin @('Blocked', 'Error')) {
    if ($score -gt 0) {
        if ($titleExactEvidence) {
            $score += 45; & $addSignal $positive 'username exato no início do título'
        } elseif ($titleEvidence) {
            $score += 25; & $addSignal $positive 'username como token no título'
        }
        if ($canonicalEvidence) {
            $score += 25; & $addSignal $positive 'username exato na URL canônica'
        }
        if ($descriptionEvidence) {
            $score += 8; & $addSignal $positive 'username como token na descrição pública'
        }
        $protection = [string](Get-P $site 'protection' '')
        if ($protection) {
            & $addSignal $caps "proteção anti-bot conhecida: $protection"
            if (-not ($presenceHit -and ($titleEvidence -or $canonicalEvidence))) {
                if ($score -gt 69) { $score = 69 }
            }
        }
        $contentEvidence = $presenceHit -or $titleEvidence -or $descriptionEvidence
        if (-not $contentEvidence -and $canonicalEvidence -and $score -gt 39) {
            $score = 39
            & $addSignal $caps 'canonical exato sem evidência no conteúdo visível (soft-404 possível, teto aplicado)'
        }
        if (-not $userEvidence -and $score -gt 39) {
            $methodCap = if ($check -eq 'response_url' -or $is3xx) { 49 } else { 39 }
            if ($score -gt $methodCap) { $score = $methodCap }
            & $addSignal $caps 'sem evidência do username no conteúdo (teto aplicado)'
        }
    }
    if ($score -ge 70) { $result.status = 'Found' }
    elseif ($score -ge 40) { $result.status = 'Possible' }
    elseif ($score -le -60) { $result.status = 'NotFound' }
    elseif ($score -le -35) { $result.status = 'PossibleNotFound' }
    else { $result.status = 'Inconclusive' }
    $result.confidence = [Math]::Min(100, [Math]::Abs($score))
}
if ($bodyError -and $statusCode -notin @(401, 451) -and -not $strongBlockedHit) {
    $result.retryable = $true
}
if ($result.status -in @('Found', 'Possible')) {
    $result.pivotDetails = @($pivotDetails)
    $result.linkedHandles = @($pivotDetails | ForEach-Object { $_.handle } | Sort-Object -Unique)
} else {
    $result.pivotDetails = @(); $result.linkedHandles = @()
}
$result.evidence.positive = @($positive)
$result.evidence.negative = @($negative)
$result.evidence.caps = @($caps)
$result.signals = @(@($positive) + @($negative) + @($caps) | Sort-Object -Unique)
$result.elapsedMs = [int]((Get-Date) - $started).TotalMilliseconds
return [pscustomobject]$result
'@
$script:Worker = [scriptblock]::Create($script:WorkerCode)
