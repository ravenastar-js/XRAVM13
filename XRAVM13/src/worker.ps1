<#
.SYNOPSIS
  ✦ worker.ps1 — Motor de verificação: roda em runspaces e no SelfTest.
#>

<#
.SYNOPSIS
  ✦ WorkerCode — verificação de um site, com classificação e confiança.
#>
$script:WorkerCode = @'
param(
    [string]$SiteJson, [string]$Username, [int]$TimeoutSeconds,
    [string]$UserAgent, [string]$Proxy, [bool]$BrowserHeaders,
    [string]$MockJson = ''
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
    username = $Username; site = [string]$site.name; category = [string]$site.category
    url = $profileUrl; probeUrl = $probeUrl; status = 'Inconclusive'; confidence = 0
    httpStatus = 0; finalUrl = ''; title = ''; description = ''; image = ''
    canonical = ''; linkedHandles = @(); signals = @(); error = ''
    elapsedMs = 0; bodySha256 = ''; checkedAt = $started.ToString('o')
    source = [string](Get-P $site 'source' 'xravm13')
}

$regex = [string](Get-P $site 'regex' '')
if ($regex) {
    try {
        if ($checkUser -notmatch $regex) {
            $result.status = 'Invalid'; $result.signals = @('regexCheck reprovou o formato')
            return [pscustomobject]$result
        }
    } catch { $result.signals += 'regexCheck inválida na base (ignorada)' }
}
if ($checkUser -notmatch '^[A-Za-z0-9][A-Za-z0-9\._\-]{0,63}$') {
    $result.status = 'Invalid'; $result.signals = @('formato de username não suportado')
    return [pscustomobject]$result
}

$statusCode = 0; $body = ''; $finalUrl = $probeUrl; $location = ''
if ($MockJson) {
    $mock = $MockJson | ConvertFrom-Json
    $statusCode = [int]$mock.status; $body = [string]$mock.body
    if ($mock.finalUrl) { $finalUrl = [string]$mock.finalUrl }
    if ($mock.location) { $location = [string]$mock.location }
} else {
    $handler = $null; $client = $null; $response = $null
    try {
        try { Add-Type -AssemblyName System.Net.Http -ErrorAction SilentlyContinue } catch {}
        $handler = New-Object System.Net.Http.HttpClientHandler
        $handler.AllowAutoRedirect = $false
        $handler.AutomaticDecompression = [System.Net.DecompressionMethods]::GZip -bor [System.Net.DecompressionMethods]::Deflate
        if ($Proxy) {
            $handler.UseProxy = $true
            $handler.Proxy = New-Object System.Net.WebProxy($Proxy)
        }
        $client = New-Object System.Net.Http.HttpClient($handler)
        $client.Timeout = [TimeSpan]::FromSeconds($TimeoutSeconds)
        $methodName = [string](Get-P $site 'method' 'GET')
        $method = New-Object System.Net.Http.HttpMethod($methodName)
        $request = New-Object System.Net.Http.HttpRequestMessage($method, $probeUrl)
        [void]$request.Headers.TryAddWithoutValidation('User-Agent', $UserAgent)
        [void]$request.Headers.TryAddWithoutValidation('Accept', 'text/html,application/json;q=0.9,*/*;q=0.5')
        [void]$request.Headers.TryAddWithoutValidation('Accept-Language', 'pt-BR,pt;q=0.9,en;q=0.7')
        if ($BrowserHeaders) {
            [void]$request.Headers.TryAddWithoutValidation('Sec-Fetch-Dest', 'document')
            [void]$request.Headers.TryAddWithoutValidation('Sec-Fetch-Mode', 'navigate')
            [void]$request.Headers.TryAddWithoutValidation('Upgrade-Insecure-Requests', '1')
        }
        $headers = Get-P $site 'headers' $null
        if ($headers) {
            foreach ($hp in $headers.PSObject.Properties) {
                # Nunca enviar credenciais vindas de base externa.
                if ($hp.Name -match '^(Authorization|Cookie|X-Api-Key)$') { continue }
                [void]$request.Headers.TryAddWithoutValidation($hp.Name, [string]$hp.Value)
            }
        }
        $payload = [string](Get-P $site 'payload' '')
        if ($payload -and $methodName -ne 'GET') {
            $payload = $payload.Replace('{username}', $checkUser)
            $contentType = 'application/json'
            if ($payload -notmatch '^\s*[\{\[]') { $contentType = 'application/x-www-form-urlencoded' }
            $request.Content = New-Object System.Net.Http.StringContent($payload, [Text.Encoding]::UTF8, $contentType)
        }
        $response = $client.SendAsync($request).GetAwaiter().GetResult()
        $statusCode = [int]$response.StatusCode
        if ($response.Headers.Location) {
            $location = $response.Headers.Location.ToString()
            try { $finalUrl = (New-Object Uri((New-Object Uri($probeUrl)), $location)).ToString() }
            catch { $finalUrl = $location }
        }
        if ($response.Content) {
            $bytes = $response.Content.ReadAsByteArrayAsync().GetAwaiter().GetResult()
            if ($bytes.Length -gt 524288) { $bytes = [byte[]]$bytes[0..524287] }
            $body = [Text.Encoding]::UTF8.GetString($bytes)
            $sha = [Security.Cryptography.SHA256]::Create()
            try {
                $result.bodySha256 = ([BitConverter]::ToString($sha.ComputeHash($bytes))).Replace('-', '').ToLowerInvariant()
            } finally { $sha.Dispose() }
        }
    } catch {
        $msg = $_.Exception.Message
        if ($_.Exception.InnerException) { $msg = $_.Exception.InnerException.Message }
        $result.status = 'Error'; $result.error = $msg
        $result.elapsedMs = [int]((Get-Date) - $started).TotalMilliseconds
        return [pscustomobject]$result
    } finally {
        if ($response) { $response.Dispose() }
        if ($client) { $client.Dispose() }
        if ($handler) { $handler.Dispose() }
    }
}

$result.httpStatus = $statusCode
$result.finalUrl = $finalUrl
$signals = @()
$score = 0
$check = [string](Get-P $site 'check' 'status_code')
$presence = @((Get-P $site 'presence' @()) | Where-Object { $_ })
$absence = @((Get-P $site 'absence' @()) | Where-Object { $_ })
$bodyLower = $body.ToLowerInvariant()
$userLower = $checkUser.ToLowerInvariant()

$presenceHit = $false; $absenceHit = $false
foreach ($p in $presence) {
    $needle = ([string]$p).Replace('{username}', $checkUser)
    if ($needle -and $bodyLower.Contains($needle.ToLowerInvariant())) { $presenceHit = $true }
}
foreach ($a in $absence) {
    $needle = ([string]$a).Replace('{username}', $checkUser)
    if ($needle -and $bodyLower.Contains($needle.ToLowerInvariant())) { $absenceHit = $true }
}
$genericAbsence = @('não está regist','nao esta regist','não possui uma página de usuário','nao possui uma pagina de usuario','user does not exist','username does not exist','no such user','user not found','profile not found','account does not exist','this user does not exist','usuário não encontrado','usuario nao encontrado','perfil não encontrado','conta não encontrada','não existe uma conta','page does not exist','página não existe','no existe','usuario no encontrado','utilisateur introuvable','benutzer nicht gefunden','não existe esta página','nao existe esta pagina','esta página não existe','страница не найдена','пользователь не найден','такой страницы нет','страница удалена','page not found','404 not found','this page does not exist','this page isn’t available','this page is not available','content not found','nothing found','nenhum resultado','sem resultados')
foreach ($needle in $genericAbsence) {
    if ($bodyLower.Contains($needle)) { $absenceHit = $true; $signals += 'filtro anti-vazio: texto de ausência genérico'; break }
}
$blockedWords = @('captcha', 'are you a robot', 'verify you are human', 'cloudflare',
    'attention required', 'access denied', 'please log in to continue',
    'sign in to continue', 'login required', 'rate limit', 'too many requests')
$blockedHit = $false
foreach ($w in $blockedWords) { if ($bodyLower.Contains($w)) { $blockedHit = $true; break } }

# Metadados públicos
if ($body -match '(?is)<title[^>]*>(.*?)</title>') { $result.title = Clean-Text $Matches[1] }
if ($body -match '(?is)<meta[^>]+(?:name|property)=["''](?:description|og:description)["''][^>]+content=["'']([^"'']+)') {
    $result.description = Clean-Text $Matches[1]
}
if ($body -match '(?is)<meta[^>]+property=["'']og:image["''][^>]+content=["'']([^"'']+)') {
    $result.image = Html-Decode $Matches[1]
}
if ($body -match '(?is)<link[^>]+rel=["'']canonical["''][^>]+href=["'']([^"'']+)') {
    $result.canonical = Html-Decode $Matches[1]
}

# Handles vinculados (pivot): domínios conhecidos citados na página pública.
$handlePatterns = @(
    'github\.com/([A-Za-z0-9\-]{1,39})', 'gitlab\.com/([A-Za-z0-9\._\-]{1,50})',
    'instagram\.com/([A-Za-z0-9\._]{1,30})', 'twitter\.com/([A-Za-z0-9_]{1,15})',
    'x\.com/([A-Za-z0-9_]{1,15})', 't\.me/([A-Za-z0-9_]{3,32})',
    'youtube\.com/@([A-Za-z0-9\._\-]{3,30})', 'twitch\.tv/([A-Za-z0-9_]{3,25})',
    'reddit\.com/user/([A-Za-z0-9_\-]{3,20})', 'linktr\.ee/([A-Za-z0-9\._\-]{1,30})',
    'bsky\.app/profile/([A-Za-z0-9\.\-]{3,60})', 'mastodon\.social/@([A-Za-z0-9_]{1,30})',
    'dev\.to/([A-Za-z0-9_]{1,30})', 'medium\.com/@([A-Za-z0-9_]{1,40})',
    'tabnews\.com\.br/([A-Za-z0-9_\-]{1,40})'
)
$reserved = @('login','signup','sign-up','about','help','support','explore','search',
    'settings','home','terms','privacy','features','pricing','blog','api','www')
$linked = @()
foreach ($pat in $handlePatterns) {
    foreach ($m in [regex]::Matches($body, $pat, 'IgnoreCase')) {
        $h = $m.Groups[1].Value.TrimEnd('.')
        if ($h -and $h.ToLowerInvariant() -ne $userLower -and $reserved -notcontains $h.ToLowerInvariant()) {
            if ($linked -notcontains $h) { $linked += $h }
        }
        if ($linked.Count -ge 12) { break }
    }
    if ($linked.Count -ge 12) { break }
}
$result.linkedHandles = @($linked)

$is2xx = ($statusCode -ge 200 -and $statusCode -lt 300)
$is3xx = ($statusCode -ge 300 -and $statusCode -lt 400)
$isMissingCode = ($statusCode -eq 404 -or $statusCode -eq 410)
$isBlockedCode = ($statusCode -eq 401 -or $statusCode -eq 403 -or $statusCode -eq 429 -or $statusCode -eq 451)

if ($isBlockedCode -or ($blockedHit -and -not $presenceHit -and $statusCode -ne 404)) {
    $result.status = 'Blocked'; $score = 0
    $signals += "bloqueio/login/captcha (HTTP $statusCode) - sem bypass, resultado inconclusivo"
} elseif ($check -eq 'wmn') {
    $eCode = [int](Get-P $site 'foundCode' 200); $mCode = [int](Get-P $site 'missingCode' 404)
    if ($statusCode -eq $eCode -and $presenceHit -and -not $absenceHit) {
        $score = 92; $signals += 'código + texto de existência'
    } elseif ($statusCode -eq $mCode -and $absenceHit) {
        $score = -92; $signals += 'código + texto de ausência'
    } elseif ($absenceHit) {
        $score = -75; $signals += 'texto de ausência presente'
    } elseif ($presenceHit -and $is2xx) {
        $score = 78; $signals += 'texto de existência presente'
    } elseif ($isMissingCode) {
        $score = -70; $signals += "HTTP $statusCode"
    } else {
        $score = 10; $signals += "sinais insuficientes (HTTP $statusCode)"
    }
} elseif ($check -eq 'message') {
    if ($absenceHit) {
        $score = -85; $signals += 'mensagem de ausência encontrada'
    } elseif ($presenceHit -and ($is2xx -or $is3xx)) {
        $score = 86; $signals += 'marcador de existência encontrado'
    } elseif ($isMissingCode) {
        $score = -78; $signals += "HTTP $statusCode"
    } elseif ($is2xx) {
        $score = 38; $signals += 'HTTP 2xx sem marcador (possível soft-404)'
    } else {
        $score = 5; $signals += "inconclusivo (HTTP $statusCode)"
    }
} elseif ($check -eq 'response_url') {
    $errorUrl = [string](Get-P $site 'errorUrl' '')
    if ($is3xx) {
        if ($errorUrl -and $finalUrl.ToLowerInvariant().Contains($errorUrl.ToLowerInvariant())) {
            $score = -85; $signals += 'redirect para URL de erro'
        } elseif ($finalUrl -match '/(login|signin|sign-in|signup|register)([/?#]|$)') {
            $result.status = 'Blocked'; $score = 0; $signals += 'redirect para login'
        } else {
            $score = -55; $signals += "redirect inesperado (HTTP $statusCode)"
        }
    } elseif ($is2xx -and -not $absenceHit) {
        $score = 72; $signals += 'sem redirect, HTTP 2xx'
    } elseif ($isMissingCode -or $absenceHit) {
        $score = -80; $signals += 'ausência indicada'
    } else {
        $score = 5; $signals += "inconclusivo (HTTP $statusCode)"
    }
} else {
    # status_code
    if ($isMissingCode) {
        $score = -82; $signals += "HTTP $statusCode"
    } elseif ($absenceHit) {
        $score = -80; $signals += 'mensagem de ausência em página 2xx (soft-404)'
    } elseif ($is2xx) {
        $score = 55; $signals += 'HTTP 2xx (sinal único)'
        if ($presenceHit) { $score += 30; $signals += 'marcador de existência' }
    } elseif ($is3xx) {
        if ($finalUrl -match '/(login|signin|sign-in|signup|register)([/?#]|$)') {
            $result.status = 'Blocked'; $score = 0; $signals += 'redirect para login'
        } elseif ($finalUrl.ToLowerInvariant().Contains($userLower)) {
            $score = 38; $signals += 'redirect mantendo o username (sinal fraco)'
        } else {
            $score = -45; $signals += 'redirect sem o username'
        }
    } else {
        $score = 5; $signals += "inconclusivo (HTTP $statusCode)"
    }
}

if ($result.status -ne 'Blocked') {
    if ($score -gt 0) {
        if ($result.title -and $result.title.ToLowerInvariant().Contains($userLower)) {
            $score += 18; $signals += 'username no título da página'
        }
        if ($result.canonical -and $result.canonical.ToLowerInvariant().Contains($userLower)) {
            $score += 12; $signals += 'username na URL canonica'
        }
        if ($result.description) { $score += 4; $signals += 'descrição pública presente' }
        if ($result.image) { $score += 4; $signals += 'imagem de perfil/OG presente' }
        $protection = [string](Get-P $site 'protection' '')
        if ($protection) { $score -= 12; $signals += "proteção anti-bot conhecida: $protection" }
    }
    $hasUserEvidence = $presenceHit -or ($result.title -and $result.title.ToLowerInvariant().Contains($userLower)) -or ($result.canonical -and $result.canonical.ToLowerInvariant().Contains($userLower)) -or ($result.description -and $result.description.ToLowerInvariant().Contains($userLower))
    if ($score -gt 39 -and -not $hasUserEvidence) { $score = 39; $signals += 'sem evidência do username no conteúdo (teto aplicado)' }
    if ($score -ge 70) { $result.status = 'Found' }
    elseif ($score -ge 40) { $result.status = 'Possible' }
    elseif ($score -le -60) { $result.status = 'NotFound' }
    elseif ($score -le -35) { $result.status = 'PossibleNotFound' }
    else { $result.status = 'Inconclusive' }
    $result.confidence = [Math]::Min(100, [Math]::Abs($score))
}
$result.signals = @($signals)
$result.elapsedMs = [int]((Get-Date) - $started).TotalMilliseconds
return [pscustomobject]$result
'@
$script:Worker = [scriptblock]::Create($script:WorkerCode)
