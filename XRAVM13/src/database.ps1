<#
.SYNOPSIS
  ▤ database.ps1 — Bases de sites: leitura, conversão e gravação.
#>

<#
.SYNOPSIS
  ▣ New-SiteRecord — Registro normalizado de site, formato único interno.
#>
function New-SiteRecord {
    param(
        [string]$Name, [string]$Category = 'misc', [string]$Url,
        [string]$UrlProbe = '', [string]$UrlMain = '',
        [string]$Check = 'status_code',
        [string[]]$Presence = @(), [string[]]$Absence = @(),
        [int]$FoundCode = 200, [int]$MissingCode = 404,
        [string]$ErrorUrl = '', [string]$Regex = '',
        [string]$KnownClaimed = '', [int]$Rank = 9999,
        [bool]$Nsfw = $false, [string]$Protection = '',
        [string]$Method = 'GET', [string]$Payload = '',
        $Headers = $null, [string]$StripBadChar = '',
        [string]$Source = 'xravm13'
    )
    if (-not $UrlMain -and $Url -match '^(https?://[^/]+)') { $UrlMain = $Matches[1] }
    return [pscustomobject][ordered]@{
        name = $Name; category = $Category.ToLowerInvariant()
        url = $Url; urlProbe = $UrlProbe; urlMain = $UrlMain
        check = $Check; presence = @($Presence); absence = @($Absence)
        foundCode = $FoundCode; missingCode = $MissingCode
        errorUrl = $ErrorUrl; regex = $Regex; knownClaimed = $KnownClaimed
        rank = $Rank; nsfw = $Nsfw; protection = $Protection
        method = $Method.ToUpperInvariant(); payload = $Payload
        headers = $Headers; stripBadChar = $StripBadChar; source = $Source
        sources = @($Source); aliases = @(); enabled = $true
        lastValidatedAt = ''; validationStatus = 'unknown'
    }
}

<#
.SYNOPSIS
  ▣ ConvertFrom-XRAVM13Db — Base já normalizada: usa os registros como estão.
#>
function ConvertFrom-XRAVM13Db {
    param($Json)
    return @($Json.sites)
}

<#
.SYNOPSIS
  ↻ ConvertFrom-FormatADb — Converte a base externa (formato A) para o formato interno.
#>
function ConvertFrom-FormatADb {
    param($Json)
    $out = New-Object System.Collections.Generic.List[object]; $i = 0
    foreach ($s in @($Json.sites)) {
        $i++
        if ((Get-Prop $s 'valid' $true) -eq $false) { continue }
        $url = [string]$s.uri_check
        $pretty = Get-Prop $s 'uri_pretty' ''
        $probe = ''
        if ($pretty) { $probe = $url; $url = [string]$pretty }
        $url = $url.Replace('{account}', '{username}')
        $probe = $probe.Replace('{account}', '{username}')
        $payload = ''
        if (Get-Prop $s 'post_body' '') {
            $payload = ([string]$s.post_body).Replace('{account}', '{username}')
        }
        $known = ''
        $knownList = @((Get-Prop $s 'known' @()))
        if ($knownList.Count -gt 0) { $known = [string]$knownList[0] }
        $cat = [string](Get-Prop $s 'cat' 'misc')
        $out.Add((New-SiteRecord -Name $s.name -Category $cat -Url $url -UrlProbe $probe `
            -Check 'wmn' -Presence @([string](Get-Prop $s 'e_string' '')) `
            -Absence @([string](Get-Prop $s 'm_string' '')) `
            -FoundCode ([int](Get-Prop $s 'e_code' 200)) -MissingCode ([int](Get-Prop $s 'm_code' 404)) `
            -KnownClaimed $known -Rank (1000 + $i) `
            -Nsfw ($cat -match 'adult|dating|porn') `
            -Protection ([string](Get-Prop $s 'protection' '')) `
            -Method $(if ($payload) { 'POST' } else { 'GET' }) -Payload $payload `
            -Headers (Get-Prop $s 'headers' $null) `
            -StripBadChar ([string](Get-Prop $s 'strip_bad_char' '')) -Source 'fonte-2'))
    }
    return @($out.ToArray())
}

<#
.SYNOPSIS
  ↻ ConvertFrom-FormatBDb — Converte base externa (formato B) para o formato interno.
#>
function ConvertFrom-FormatBDb {
    param($Json)
    $out = New-Object System.Collections.Generic.List[object]; $i = 0
    foreach ($prop in $Json.PSObject.Properties) {
        $i++; $s = $prop.Value
        $check = [string](Get-Prop $s 'errorType' 'status_code')
        $absence = @()
        $errMsg = Get-Prop $s 'errorMsg' $null
        if ($errMsg) { $absence = @($errMsg | ForEach-Object { [string]$_ }) }
        $payload = ''
        $reqPayload = Get-Prop $s 'request_payload' $null
        if ($reqPayload) {
            $payload = ($reqPayload | ConvertTo-Json -Compress -Depth 6).Replace('{}', '{username}')
        }
        $rank = Get-Prop $s 'rank' $null
        if ($null -eq $rank) { $rank = 2000 + $i }
        $out.Add((New-SiteRecord -Name $prop.Name -Category 'sherlock' `
            -Url ([string]$s.url).Replace('{}', '{username}') `
            -UrlProbe ([string](Get-Prop $s 'urlProbe' '')).Replace('{}', '{username}') `
            -UrlMain ([string](Get-Prop $s 'urlMain' '')) -Check $check -Absence $absence `
            -ErrorUrl ([string](Get-Prop $s 'errorUrl' '')) `
            -Regex ([string](Get-Prop $s 'regexCheck' '')) `
            -KnownClaimed ([string](Get-Prop $s 'username_claimed' '')) `
            -Rank ([int]$rank) -Nsfw ([bool](Get-Prop $s 'isNSFW' $false)) `
            -Method ([string](Get-Prop $s 'request_method' 'GET')) -Payload $payload `
            -Headers (Get-Prop $s 'headers' $null) -Source 'fonte-1'))
    }
    return @($out.ToArray())
}

<#
.SYNOPSIS
  ↻ ConvertFrom-FormatCDb — Converte a base externa (formato C) para o formato interno.
#>
function ConvertFrom-FormatCDb {
    param($Json)
    $out = New-Object System.Collections.Generic.List[object]; $i = 0
    $sitesObj = Get-Prop $Json 'sites' $Json
    $engines = Get-Prop $Json 'engines' $null
    foreach ($prop in $sitesObj.PSObject.Properties) {
        $i++; $s = $prop.Value
        $engineName = [string](Get-Prop $s 'engine' '')
        if ($engineName -and $engines) {
            $engineSite = Get-Prop (Get-Prop $engines $engineName $null) 'site' $null
            if ($engineSite) {
                foreach ($ep in $engineSite.PSObject.Properties) {
                    if ($null -eq (Get-Prop $s $ep.Name $null)) {
                        $s | Add-Member -NotePropertyName $ep.Name -NotePropertyValue $ep.Value -Force
                    }
                }
            }
        }
        $urlMain = ([string](Get-Prop $s 'urlMain' '')).TrimEnd('/')
        $urlSub = [string](Get-Prop $s 'urlSubpath' '')
        foreach ($field in @('url', 'urlProbe')) {
            $val = [string](Get-Prop $s $field '')
            if ($val) {
                $val = $val.Replace('{urlMain}', $urlMain).Replace('{urlSubpath}', $urlSub)
                $s | Add-Member -NotePropertyName $field -NotePropertyValue $val -Force
            }
        }
        if (([string](Get-Prop $s 'url' '')) -notmatch '\{username\}') { continue }
        if ((Get-Prop $s 'disabled' $false) -eq $true) { continue }
        $tags = @((Get-Prop $s 'tags' @()) | ForEach-Object { [string]$_ })
        $cat = 'maigret'
        foreach ($t in $tags) { if ($t.Length -gt 2) { $cat = $t; break } }
        $presence = @(@((Get-Prop $s 'presenseStrs' @())) + @((Get-Prop $s 'presenceStrs' @())) |
            ForEach-Object { [string]$_ } | Where-Object { $_ })
        $absence = @((Get-Prop $s 'absenceStrs' @()) | ForEach-Object { [string]$_ })
        $payload = ''
        $reqPayload = Get-Prop $s 'requestPayload' $null
        if ($reqPayload) {
            $payload = ($reqPayload | ConvertTo-Json -Compress -Depth 6).Replace('{}', '{username}')
        }
        $rank = Get-Prop $s 'alexaRank' $null
        if ($null -eq $rank) { $rank = 3000 + $i }
        $protection = @((Get-Prop $s 'protection' @())) -join ','
        $out.Add((New-SiteRecord -Name $prop.Name -Category $cat `
            -Url ([string]$s.url) -UrlProbe ([string](Get-Prop $s 'urlProbe' '')) `
            -UrlMain ([string](Get-Prop $s 'urlMain' '')) `
            -Check ([string](Get-Prop $s 'checkType' 'message')) `
            -Presence $presence -Absence $absence `
            -Regex ([string](Get-Prop $s 'regexCheck' '')) `
            -KnownClaimed ([string](Get-Prop $s 'usernameClaimed' '')) `
            -Rank ([int]$rank) -Nsfw (($tags -join ' ') -match 'adult|dating|porn') `
            -Protection $protection `
            -Method ([string](Get-Prop $s 'requestMethod' 'GET')) -Payload $payload `
            -Headers (Get-Prop $s 'headers' $null) -Source 'fonte-3'))
    }
    return @($out.ToArray())
}

<#
.SYNOPSIS
  ↻ ConvertFrom-FormatDDb — Converte a base externa (formato D) para o formato interno.
#>
function ConvertFrom-FormatDDb {
    param($Json)
    $out = New-Object System.Collections.Generic.List[object]; $i = 0
    foreach ($s in @((Get-Prop $Json 'websites_entries' @()))) {
        $i++
        $absence = @(@((Get-Prop $s 'detections' @())) |
            Where-Object { (Get-Prop $_ 'type' '') -eq 'advanced' -and (Get-Prop $_ 'string' '') } |
            ForEach-Object { [string](Get-Prop $_ 'string' '') })
        $url = [string](Get-Prop $s 'url' '')
        $hostName = ($url -replace '^https?://(www\.)?', '' -split '/')[0]
        $cat = (([string](Get-Prop $s 'type' 'geral')) -split ' > ')[0].ToLower()
        $out.Add((New-SiteRecord -Name $hostName -Category $cat -Url $url `
            -Check $(if ($absence.Count) { 'message' } else { 'status_code' }) `
            -Absence $absence -Rank $(if ([int](Get-Prop $s 'global_rank' 0) -gt 0) { [int]$s.global_rank } else { 9000 + $i }) `
            -Nsfw (([string](Get-Prop $s 'nsfw' 'false')) -eq 'true') -Source 'fonte-4'))
    }
    return @($out.ToArray())
}

<#
.SYNOPSIS
  ▤ Read-DatabaseFile — Lê e detecta o formato de uma base, deduplicando sites.
#>
function Read-DatabaseFile {
    param([string]$Path, [string]$Format = 'Auto')
    if (-not (Test-Path -LiteralPath $Path)) { throw "Base não encontrada: $Path" }
    $raw = Get-Content -LiteralPath $Path -Raw -Encoding UTF8
    $json = $raw | ConvertFrom-Json
    $detected = $Format
    if ($detected -eq 'Auto') {
        if (Get-Prop $json 'sites' $null) {
            $first = @($json.sites)[0]
            if ($first -and (Get-Prop $first 'uri_check' '')) { $detected = 'FormatA' }
            elseif ($json.sites -is [System.Array]) { $detected = 'XRAVM13' }
            else { $detected = 'FormatC' }
        } elseif ((Get-Prop $json 'websites_entries' $null)) { $detected = 'FormatD' }
        elseif ((Get-Prop $json 'engines' $null)) { $detected = 'FormatC' }
        else { $detected = 'FormatB' }
    }
    $resolvedPath = (Resolve-Path -LiteralPath $Path).Path
    $fileHash = (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($detected -eq 'XRAVM13' -and (Get-Prop $json 'schema' '') -eq 'xravm13-database/1') {
        $manifest = Get-DatabaseManifest
        $entry = if ($manifest -and $manifest.files) {
            Get-Prop $manifest.files ([IO.Path]::GetFileName($resolvedPath)) $null
        } else { $null }
        $inDatabaseDir = [IO.Path]::GetDirectoryName($resolvedPath) -ieq
            [IO.Path]::GetFullPath($script:DatabasesDir)
        if ($inDatabaseDir -and $entry -and [string]$entry.sha256 -eq $fileHash) {
            $trusted = @($json.sites | Where-Object {
                (ConvertTo-BoolStrict (Get-Prop $_ 'enabled' $true) $true) } |
                ForEach-Object { Normalize-SiteRecord $_ })
            return [pscustomobject]@{
                Sites = $trusted; Format = $detected; Path = $resolvedPath
                Sha256 = $fileHash; RawCount = @($json.sites).Count; Rejected = @()
                DuplicateCount = 0; Manifest = $manifest
            }
        }
    }
    $sites = switch ($detected) {
        'FormatA' { ConvertFrom-FormatADb $json }
        'FormatB'    { ConvertFrom-FormatBDb $json }
        'FormatC'     { ConvertFrom-FormatCDb $json }
        'FormatD' { ConvertFrom-FormatDDb $json }
        default       { ConvertFrom-XRAVM13Db $json }
    }
    $normalized = New-Object System.Collections.Generic.List[object]
    $rejected = New-Object System.Collections.Generic.List[object]
    foreach ($site in @($sites)) {
        $record = Normalize-SiteRecord $site
        $urlCheck = Test-SafePublicUrl ([string]$record.url)
        $probeCheck = if ($record.urlProbe) { Test-SafePublicUrl ([string]$record.urlProbe) } else { $urlCheck }
        if ($record.url -notmatch '\{username\}' -and $record.urlProbe -notmatch '\{username\}') {
            $rejected.Add([pscustomobject]@{ name = $record.name; url = $record.url; reason = 'sem placeholder {username}' })
        } elseif (-not $urlCheck.Ok) {
            $rejected.Add([pscustomobject]@{ name = $record.name; url = $record.url; reason = $urlCheck.Reason })
        } elseif (-not $probeCheck.Ok) {
            $rejected.Add([pscustomobject]@{ name = $record.name; url = $record.urlProbe; reason = $probeCheck.Reason })
        } elseif (-not (ConvertTo-BoolStrict (Get-Prop $record 'enabled' $true) $true)) {
            $rejected.Add([pscustomobject]@{ name = $record.name; url = $record.url; reason = 'site desabilitado na base' })
        } else {
            $normalized.Add($record)
        }
    }
    $deduped = Dedupe-SiteRecords @($normalized.ToArray())
    return [pscustomobject]@{
        Sites = @($deduped.Sites); Format = $detected
        Path = $resolvedPath; Sha256 = $fileHash
        RawCount = @($sites).Count; Rejected = @($rejected.ToArray())
        DuplicateCount = [int]$deduped.DuplicateCount; Manifest = $null
    }
}

<#
.SYNOPSIS
  ⚑ Get-DefaultDatabasePath — Caminho da base única xravm13.json.
#>
function Get-DefaultDatabasePath {
    $candidates = @(
        (Join-Path $script:DatabasesDir 'xravm13.json')
    )
    foreach ($c in $candidates) { if (Test-Path -LiteralPath $c) { return $c } }
    return $candidates[0]
}

<#
.SYNOPSIS
  ▼ Save-ConvertedDatabase — Salva base convertida com origem e hash no cabeçalho.
#>
function Save-ConvertedDatabase {
    param($Sites, [string]$OutPath, [string]$SourceName, [string]$SourceUrl, [string]$SourceHash)
    $dir = Split-Path -Parent $OutPath
    if ($dir -and -not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    $doc = [ordered]@{
        schema = 'xravm13-sites/1'; generatedAt = (Get-Date).ToString('o')
        source = $SourceName; sourceUrl = $SourceUrl; sourceSha256 = $SourceHash
        note = 'Base convertida localmente. Respeite a licença e a atribuição do projeto de origem.'
        sites = @($Sites)
    }
    [void](Write-JsonAtomic $OutPath $doc 8 -Compress)
    return $OutPath
}

<#
.SYNOPSIS
  ▦ Read-UnifiedDatabase — Lê a base única xravm13.json filtrando pelas origens.
#>
function Read-UnifiedDatabase {
    param([string[]]$Sources, [string]$Label)
    $path = Get-DefaultDatabasePath
    $sig = (@($Sources) | Sort-Object) -join ','
    $subset = switch ($sig) {
        'xravm13' { 'rapido.json' }
        'fonte-1,fonte-2,xravm13' { 'medio.json' }
        default { $null }
    }
    if ($subset) {
        $candidate = Join-Path (Split-Path $path) $subset
        if (Test-Path -LiteralPath $candidate) { $path = $candidate }
    }
    $manifest = Get-DatabaseManifest
    if ($subset -and $manifest -and $manifest.files) {
        $entry = Get-Prop $manifest.files $subset $null
        $candidate = Join-Path (Split-Path $path) $subset
        if (-not $entry -or -not (Test-Path -LiteralPath $candidate) -or
            (Get-FileSha256 $candidate) -ne [string]$entry.sha256) {
            $path = Get-DefaultDatabasePath
        }
    }
    if (-not (Test-Path -LiteralPath $path)) {
        throw 'Base completa (M13) não baixada nesta instalação leve. Rode git sparse-checkout disable na pasta XRAVM13 para baixar tudo, ou use -Scan Fast/Caçada.'
    }
    $db = Read-DatabaseFile $path 'Auto'
    $db.Manifest = $manifest
    if ($Sources -and $Sources.Count -gt 0) {
        $wanted = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
        foreach ($source in $Sources) { [void]$wanted.Add([string]$source) }
        $filtered = New-Object System.Collections.Generic.List[object]
        foreach ($site in @($db.Sites)) {
            $siteSources = @($site.sources)
            if ($siteSources.Count -eq 0) { $siteSources = @([string]$site.source) }
            foreach ($source in $siteSources) {
                if ($wanted.Contains([string]$source)) { $filtered.Add($site); break }
            }
        }
        $db.Sites = @($filtered.ToArray())
    }
    $db.Format = $Label
    return $db
}

<#
.SYNOPSIS
  ▣ Normalize-SiteRecord — Normaliza e saneia um registro vindo de qualquer base.
  Headers de credencial/impersonação são descartados aqui, antes do worker.
#>
function Normalize-SiteRecord {
    param($Site)
    $source = [string]$Site.source
    if (-not $source) { $source = 'xravm13' }
    $sources = @(Get-UniqueStrings $Site.sources)
    if ($sources.Count -eq 0) { $sources = @($source) }
    $url = ([string]$Site.url).Trim()
    $urlProbe = ([string]$Site.urlProbe).Trim()
    $urlMain = ([string]$Site.urlMain).Trim()
    if ($url -match '\{urlMain\}') { $url = $url.Replace('{urlMain}', $urlMain) }
    if ($urlProbe -match '\{urlMain\}') { $urlProbe = $urlProbe.Replace('{urlMain}', $urlMain) }
    if ($url -match '^\{username\}\.') { $url = "https://$url" }
    elseif ($url -and $url -notmatch '^[a-z][a-z0-9+.-]*://' -and $url -match '\.') { $url = "https://$url" }
    if ($urlProbe -match '^\{username\}\.') { $urlProbe = "https://$urlProbe" }
    elseif ($urlProbe -and $urlProbe -notmatch '^[a-z][a-z0-9+.-]*://' -and $urlProbe -match '\.') { $urlProbe = "https://$urlProbe" }
    if (-not $urlMain -and $url -match '^(https?://[^/]+)') { $urlMain = $Matches[1] }
    $name = ([string]$Site.name).Trim()
    if (-not $name) { $name = Get-UrlHostKey $url }
    $category = ([string]$Site.category).Trim().ToLowerInvariant()
    if (-not $category) { $category = 'misc' }
    $check = ([string]$Site.check).Trim().ToLowerInvariant()
    if ($check -match 'message' -and $check -match 'status_code') { $check = 'message' }
    elseif ($check -match 'response_url') { $check = 'response_url' }
    elseif ($check -notin @('message', 'status_code', 'wmn', 'response_url')) { $check = 'status_code' }
    $method = ([string]$Site.method).Trim().ToUpperInvariant()
    if ($method -notin @('GET', 'HEAD', 'POST')) { $method = 'GET' }
    $presence = @(Get-UniqueStrings $Site.presence -Trim -MaxLength 500)
    $absence = @(Get-UniqueStrings $Site.absence -Trim -MaxLength 500)
    $headers = $null
    $rawHeaders = $Site.headers
    if ($rawHeaders) {
        $clean = [ordered]@{}
        foreach ($prop in $rawHeaders.PSObject.Properties) {
            $headerName = $prop.Name.ToLowerInvariant()
            if ($headerName -eq 'accept' -or $headerName -eq 'accept-language' -or
                $headerName -eq 'content-type' -or $headerName -eq 'x-requested-with') {
                $value = ([string]$prop.Value).Trim()
                if ($value -and $value.Length -le 300 -and $value -notmatch '[\r\n]') {
                    $clean[$prop.Name] = $value
                }
            }
        }
        if ($clean.Count -gt 0) { $headers = [pscustomobject]$clean }
    }
    $regex = [string]$Site.regex
    if ($regex) {
        try { [void][regex]::new($regex, [Text.RegularExpressions.RegexOptions]::None,
            [TimeSpan]::FromMilliseconds(100)) } catch { $regex = '' }
    }
    $known = ([string]$Site.knownClaimed).Trim()
    if ($known -notmatch '^[A-Za-z0-9][A-Za-z0-9\._\-]{0,63}$') { $known = '' }
    $rankValue = $Site.rank
    $rank = if ($null -eq $rankValue -or [string]$rankValue -eq '') { 9999 } else {
        try { [int][double]::Parse([string]$rankValue, [Globalization.CultureInfo]::InvariantCulture) } catch { 9999 }
    }
    if ($rank -le 0) { $rank = 9999 }
    if ($rank -gt 999999) { $rank = 999999 }
    $foundValue = $Site.foundCode
    $foundCode = if ($null -eq $foundValue -or [string]$foundValue -eq '') { 200 } else {
        try { [int][double]::Parse([string]$foundValue, [Globalization.CultureInfo]::InvariantCulture) } catch { 200 }
    }
    $missingValue = $Site.missingCode
    $missingCode = if ($null -eq $missingValue -or [string]$missingValue -eq '') { 404 } else {
        try { [int][double]::Parse([string]$missingValue, [Globalization.CultureInfo]::InvariantCulture) } catch { 404 }
    }
    $payload = [string]$Site.payload
    if ($payload.Length -gt 16384) { $payload = '' }
    $nsfwValue = $Site.nsfw
    $nsfw = if ($nsfwValue -is [bool]) { $nsfwValue } elseif ($nsfwValue -is [string]) {
        $nsfwValue -match '^(?i:true|1|yes|sim)$'
    } elseif ($null -eq $nsfwValue) { $false } else { [bool]$nsfwValue }
    $enabledValue = $Site.enabled
    $enabled = if ($enabledValue -is [bool]) { $enabledValue } elseif ($enabledValue -is [string]) {
        if ($enabledValue -match '^(?i:false|0|no|nao|não|)$') { $false }
        elseif ($enabledValue -match '^(?i:true|1|yes|sim)$') { $true } else { $true }
    } elseif ($null -eq $enabledValue) { $true } else { [bool]$enabledValue }
    # HackerRank: a página de perfil responde 200 genérico (soft-404) para
    # username inexistente. A sonda certa é a API pública de perfil.
    if ($name -eq 'HackerRank' -and $url -eq 'https://www.hackerrank.com/profile/{username}') {
        $urlProbe = 'https://www.hackerrank.com/rest/contests/master/hackers/{username}/profile'
        $check = 'wmn'; $presence = @('"model":'); $absence = @('"error":"Not Found"')
    }
    # Threads: perfil existente responde 200 com "username": no corpo;
    # inexistente redireciona para login ou mostra a página de erro
    # "Nem todos os que vagueiam estão perdidos".
    if ($name -eq 'Threads' -and $url -match 'threads\.(net|com)/@\{username\}') {
        $check = 'wmn'; $presence = @('"username":"')
        $absence = @("Sorry, this page isn't available",
            'Nem todos os que vagueiam estão perdidos',
            'O link não está funcionando ou a página não existe mais',
            'Not all those who wander are lost')
        $missingCode = 302
    }
    return [pscustomobject][ordered]@{
        name = $name; category = $category; url = $url; urlProbe = $urlProbe; urlMain = $urlMain
        check = $check; presence = @($presence); absence = @($absence)
        foundCode = $foundCode; missingCode = $missingCode
        errorUrl = [string]$Site.errorUrl; regex = $regex; knownClaimed = $known
        rank = $rank; nsfw = $nsfw; protection = [string]$Site.protection
        method = $method; payload = $payload; headers = $headers
        stripBadChar = [string]$Site.stripBadChar; source = $source; sources = @($sources)
        aliases = @(Get-UniqueStrings $Site.aliases -Exclude $name)
        enabled = $enabled; lastValidatedAt = [string]$Site.lastValidatedAt
        validationStatus = if ($Site.validationStatus) { [string]$Site.validationStatus } else { 'unknown' }
    }
}

<#
.SYNOPSIS
  ▣ Get-SiteRichness — Pontua a regra mais completa ao deduplicar URLs iguais.
#>
function Get-SiteRichness {
    param($Site)
    $score = 0
    $score += @($Site.presence).Count * 4
    $score += @($Site.absence).Count * 4
    if ($Site.knownClaimed) { $score += 3 }
    if ($Site.regex) { $score += 2 }
    if ($Site.urlProbe) { $score += 2 }
    if ($Site.check -in @('message', 'wmn')) { $score += 3 }
    if ($Site.source -eq 'xravm13') { $score += 5 }
    if ($Site.category -notin @('misc', 'geral')) { $score += 1 }
    return $score
}

<#
.SYNOPSIS
  ▣ Merge-SiteRecords — Funde aliases/fontes/marcadores de registros equivalentes.
#>
function Merge-SiteRecords {
    param($Preferred, $Other)
    $Preferred.sources = @(Get-UniqueStrings (@($Preferred.sources) + @($Other.sources)))
    $aliases = @(Get-UniqueStrings (@($Preferred.aliases) + @($Other.aliases) + @($Other.name)) -Exclude $Preferred.name)
    $Preferred.aliases = @($aliases)
    $Preferred.presence = @(Get-UniqueStrings (@($Preferred.presence) + @($Other.presence)))
    $Preferred.absence = @(Get-UniqueStrings (@($Preferred.absence) + @($Other.absence)))
    if (-not $Preferred.knownClaimed) { $Preferred.knownClaimed = $Other.knownClaimed }
    if (-not $Preferred.regex) { $Preferred.regex = $Other.regex }
    if (-not $Preferred.errorUrl) { $Preferred.errorUrl = $Other.errorUrl }
    if (-not $Preferred.urlMain) { $Preferred.urlMain = $Other.urlMain }
    if ($Preferred.category -in @('misc', 'geral') -and $Other.category -notin @('misc', 'geral')) {
        $Preferred.category = $Other.category
    }
    $protections = @(Get-UniqueStrings (((@($Preferred.protection, $Other.protection) -join ',') -split ',')) -Trim)
    $Preferred.protection = $protections -join ','
    $Preferred.rank = [Math]::Min([int]$Preferred.rank, [int]$Other.rank)
    $Preferred.nsfw = [bool]($Preferred.nsfw -or $Other.nsfw)
    return $Preferred
}

<#
.SYNOPSIS
  ▣ Dedupe-SiteRecords — Uma sondagem por método+URL, sem perder fontes/aliases.
#>
function Dedupe-SiteRecords {
    param($Sites)
    $byKey = [ordered]@{}
    $duplicates = 0
    foreach ($site in @($Sites)) {
        $key = Get-CanonicalSiteKey $site
        if (-not $byKey.Contains($key)) {
            $byKey[$key] = $site
        } else {
            $duplicates++
            $kept = $byKey[$key]
            if ((Get-SiteRichness $site) -gt (Get-SiteRichness $kept)) {
                $byKey[$key] = Merge-SiteRecords $site $kept
            } else {
                $byKey[$key] = Merge-SiteRecords $kept $site
            }
        }
    }
    return [pscustomobject]@{
        Sites = @($byKey.Values | Sort-Object rank, name)
        DuplicateCount = $duplicates
    }
}

<#
.SYNOPSIS
  ▦ Get-DatabaseCounts — Contagens reproduzíveis da base e dos modos.
#>
function Get-DatabaseCounts {
    param($Sites)
    $allTotal = 0; $allNsfw = 0; $fastTotal = 0; $fastNsfw = 0
    $huntTotal = 0; $huntNsfw = 0
    foreach ($site in @($Sites)) {
        $allTotal++; if ($site.nsfw) { $allNsfw++ }
        $isFast = $false; $isHunt = $false
        foreach ($source in @($site.sources)) {
            if ($source -eq 'xravm13') { $isFast = $true; $isHunt = $true }
            elseif ($source -eq 'fonte-1' -or $source -eq 'fonte-2') { $isHunt = $true }
        }
        if ($isFast) { $fastTotal++; if ($site.nsfw) { $fastNsfw++ } }
        if ($isHunt) { $huntTotal++; if ($site.nsfw) { $huntNsfw++ } }
    }
    $all = [ordered]@{ total = $allTotal; nonNsfw = $allTotal - $allNsfw; nsfw = $allNsfw }
    return [ordered]@{
        all = $all
        fast = [ordered]@{ total = $fastTotal; nonNsfw = $fastTotal - $fastNsfw; nsfw = $fastNsfw }
        cacada = [ordered]@{ total = $huntTotal; nonNsfw = $huntTotal - $huntNsfw; nsfw = $huntNsfw }
        m13 = $all
    }
}

<#
.SYNOPSIS
  ▦ Get-DatabaseManifest — Manifesto local da base, se existir e for legível.
#>
function Get-DatabaseManifest {
    $path = Join-Path $script:DatabasesDir 'manifest.json'
    if (-not (Test-Path -LiteralPath $path)) { return $null }
    try {
        return [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8) | ConvertFrom-Json
    } catch { return $null }
}

<#
.SYNOPSIS
  ▼ Save-DatabasePackage — Salva base única, subconjuntos e manifesto com hashes.
  A troca é atômica por arquivo; com -Backup, o pacote anterior é preservado.
#>
function Save-DatabasePackage {
    param($Sites, [string]$SourceName = 'repair', [string]$SourceUrl = '',
        [string]$SourceHash = '', [switch]$Backup, [switch]$AlreadyNormalized)
    $records = if ($AlreadyNormalized) { @($Sites) } else {
        @($Sites | ForEach-Object { Normalize-SiteRecord $_ })
    }
    $deduped = Dedupe-SiteRecords $records
    $all = @($deduped.Sites)
    $dir = $script:DatabasesDir
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    if ($Backup) {
        $backupDir = Join-Path $dir ('backups\' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
        New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
        foreach ($name in @('xravm13.json', 'rapido.json', 'medio.json', 'manifest.json')) {
            $existing = Join-Path $dir $name
            if (Test-Path -LiteralPath $existing) {
                Copy-Item -LiteralPath $existing -Destination (Join-Path $backupDir $name) -Force
            }
        }
    }
    $generatedAt = (Get-Date).ToUniversalTime().ToString('o')
    $sourceCounts = @($all | Group-Object { [string]$_.source } | Sort-Object Name | ForEach-Object {
        [ordered]@{ name = $_.Name; sites = $_.Count }
    })
    $fullDoc = [ordered]@{
        schema = 'xravm13-database/1'; name = 'xravm13'
        note = 'Base única da XRAVM13, deduplicada por método e URL de sondagem.'
        generatedAt = $generatedAt; toolVersion = $script:ToolVersion
        counts = Get-DatabaseCounts $all; sources = $sourceCounts
        lastUpdate = [ordered]@{ source = $SourceName; sourceUrl = $SourceUrl; sourceSha256 = $SourceHash }
        sites = $all
    }
    $fast = @($all | Where-Object { @($_.sources) -contains 'xravm13' })
    $hunt = @($all | Where-Object {
        @($_.sources | Where-Object { $_ -in @('xravm13', 'fonte-1', 'fonte-2') }).Count -gt 0 })
    $files = [ordered]@{}
    foreach ($entry in @(
        @{ Name = 'xravm13.json'; Doc = $fullDoc; Sites = $all },
        @{ Name = 'rapido.json'; Sites = $fast; Doc = [ordered]@{
            schema = 'xravm13-database/1'; name = 'xravm13'; level = 'rapido'
            generatedAt = $generatedAt; sites = $fast } },
        @{ Name = 'medio.json'; Sites = $hunt; Doc = [ordered]@{
            schema = 'xravm13-database/1'; name = 'xravm13'; level = 'medio'
            generatedAt = $generatedAt; sites = $hunt } }
    )) {
        $path = Join-Path $dir $entry.Name
        [void](Write-JsonAtomic $path $entry.Doc 8 -Compress)
        $files[$entry.Name] = [ordered]@{
            sha256 = Get-FileSha256 $path; bytes = (Get-Item -LiteralPath $path).Length
            total = @($entry.Sites).Count
            nonNsfw = @($entry.Sites | Where-Object { -not $_.nsfw }).Count
            nsfw = @($entry.Sites | Where-Object { $_.nsfw }).Count
        }
    }
    $manifest = [ordered]@{
        schema = 'xravm13-database-manifest/1'; generatedAt = $generatedAt
        toolVersion = $script:ToolVersion; counts = Get-DatabaseCounts $all
        sources = $sourceCounts; files = $files
        lastUpdate = [ordered]@{ source = $SourceName; sourceUrl = $SourceUrl; sourceSha256 = $SourceHash }
    }
    [void](Write-JsonAtomic (Join-Path $dir 'manifest.json') $manifest 8)
    return [pscustomobject]@{
        Path = Join-Path $dir 'xravm13.json'; Sites = $all
        DuplicateCount = $deduped.DuplicateCount; Manifest = $manifest
    }
}

<#
.SYNOPSIS
  ⚗︎ Test-DatabaseQuality — Auditoria offline da base, sem requisições.
#>
function Test-DatabaseQuality {
    param($Database)
    $sites = @($Database.Sites)
    $issues = New-Object System.Collections.Generic.List[object]
    $add = {
        param($Severity, $Code, $Count, $Detail)
        if ($Count -gt 0) {
            $issues.Add([pscustomobject]@{
                severity = $Severity; code = $Code; count = [int]$Count; detail = $Detail })
        }
    }
    & $add 'error' 'rejected' @($Database.Rejected).Count 'registros recusados na leitura/normalização'
    & $add 'warning' 'duplicate-probe-url' $Database.DuplicateCount 'sondagens duplicadas fundidas por método+URL'
    & $add 'warning' 'http' @($sites | Where-Object { $_.url -match '^http://' }).Count 'URLs HTTP sem TLS'
    & $add 'warning' 'no-markers' @($sites | Where-Object {
        @($_.presence).Count -eq 0 -and @($_.absence).Count -eq 0 }).Count 'sites sem marcador de presença/ausência'
    & $add 'info' 'no-known-claimed' @($sites | Where-Object { -not $_.knownClaimed }).Count 'sites sem username conhecido para calibração'
    & $add 'info' 'known-protection' @($sites | Where-Object { $_.protection }).Count 'sites com proteção anti-bot conhecida'
    & $add 'info' 'post' @($sites | Where-Object { $_.method -eq 'POST' }).Count 'sondagens POST para APIs públicas'
    $nameGroups = @($sites | Group-Object { $_.name.ToLowerInvariant() } | Where-Object Count -gt 1)
    & $add 'info' 'duplicate-names' $nameGroups.Count 'nomes repetidos com URLs diferentes'
    $checkSummary = @($sites | Group-Object { [string]$_.check } | Sort-Object Name |
        ForEach-Object { [ordered]@{ name = $_.Name; sites = $_.Count } })
    $sourceSummary = @($sites | Group-Object { [string]$_.source } | Sort-Object Name |
        ForEach-Object { [ordered]@{ name = $_.Name; sites = $_.Count } })
    $counts = Get-DatabaseCounts $sites
    $rejectedPreview = @($Database.Rejected | Select-Object -First 100)
    return [ordered]@{
        schema = 'xravm13-database-validation/1'
        generatedAt = (Get-Date).ToUniversalTime().ToString('o')
        path = $Database.Path; sha256 = $Database.Sha256
        rawCount = $Database.RawCount; siteCount = $sites.Count
        rejectedCount = @($Database.Rejected).Count
        duplicateCount = $Database.DuplicateCount
        counts = $counts; checks = $checkSummary; sources = $sourceSummary
        issues = @($issues.ToArray()); rejected = $rejectedPreview
    }
}

<#
.SYNOPSIS
  ▼ Repair-DatabasePackage — Normaliza, deduplica e regenera subconjuntos/manifesto.
#>
function Repair-DatabasePackage {
    $path = Get-DefaultDatabasePath
    $db = Read-DatabaseFile $path 'Auto'
    $saved = Save-DatabasePackage $db.Sites 'repair' ([IO.Path]::GetFileName($path)) $db.Sha256 -Backup -AlreadyNormalized
    $db.Sites = $saved.Sites
    return [pscustomobject]@{
        Database = $db; Saved = $saved; Validation = Test-DatabaseQuality $db
    }
}

<#
.SYNOPSIS
  ▼ Merge-IntoUnifiedDatabase — Funde uma origem, com backup e pacote regenerado.
#>
function Merge-IntoUnifiedDatabase {
    param($Sites, [string]$SourceName, [string]$SourceUrl, [string]$SourceHash)
    $path = Get-DefaultDatabasePath
    $existing = @()
    if (Test-Path -LiteralPath $path) { $existing = @((Read-DatabaseFile $path 'Auto').Sites) }
    $incoming = @($Sites | ForEach-Object {
        $record = Normalize-SiteRecord $_
        $record.source = $SourceName
        $record.sources = @($SourceName)
        $record
    })
    $incomingByKey = @{}
    foreach ($site in $incoming) { $incomingByKey[(Get-CanonicalSiteKey $site)] = $site }
    $merged = New-Object System.Collections.Generic.List[object]
    $seenIncoming = @{}
    foreach ($site in $existing) {
        $key = Get-CanonicalSiteKey $site
        $otherSources = @($site.sources | Where-Object { $_ -ne $SourceName })
        if ($incomingByKey.ContainsKey($key)) {
            $new = $incomingByKey[$key]
            $new.sources = @($otherSources + $SourceName | Sort-Object -Unique)
            $merged.Add((Merge-SiteRecords $new $site))
            $seenIncoming[$key] = $true
        } elseif ($otherSources.Count -gt 0) {
            $site.sources = @($otherSources)
            if ($site.source -eq $SourceName) { $site.source = $otherSources[0] }
            $merged.Add($site)
        }
    }
    foreach ($site in $incoming) {
        $key = Get-CanonicalSiteKey $site
        if (-not $seenIncoming.ContainsKey($key)) { $merged.Add($site) }
    }
    $saved = Save-DatabasePackage @($merged.ToArray()) $SourceName $SourceUrl $SourceHash -Backup -AlreadyNormalized
    return $saved.Path
}
