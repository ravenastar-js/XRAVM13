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
    $out = @(); $i = 0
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
        $out += New-SiteRecord -Name $s.name -Category $cat -Url $url -UrlProbe $probe `
            -Check 'wmn' -Presence @([string](Get-Prop $s 'e_string' '')) `
            -Absence @([string](Get-Prop $s 'm_string' '')) `
            -FoundCode ([int](Get-Prop $s 'e_code' 200)) -MissingCode ([int](Get-Prop $s 'm_code' 404)) `
            -KnownClaimed $known -Rank (1000 + $i) `
            -Nsfw ($cat -match 'adult|dating|porn') `
            -Protection ([string](Get-Prop $s 'protection' '')) `
            -Method $(if ($payload) { 'POST' } else { 'GET' }) -Payload $payload `
            -Headers (Get-Prop $s 'headers' $null) `
            -StripBadChar ([string](Get-Prop $s 'strip_bad_char' '')) -Source 'fonte-2'
    }
    return $out
}

<#
.SYNOPSIS
  ↻ ConvertFrom-FormatBDb — Converte base externa (formato B) para o formato interno.
#>
function ConvertFrom-FormatBDb {
    param($Json)
    $out = @(); $i = 0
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
        $out += New-SiteRecord -Name $prop.Name -Category 'sherlock' `
            -Url ([string]$s.url).Replace('{}', '{username}') `
            -UrlProbe ([string](Get-Prop $s 'urlProbe' '')).Replace('{}', '{username}') `
            -UrlMain ([string](Get-Prop $s 'urlMain' '')) -Check $check -Absence $absence `
            -ErrorUrl ([string](Get-Prop $s 'errorUrl' '')) `
            -Regex ([string](Get-Prop $s 'regexCheck' '')) `
            -KnownClaimed ([string](Get-Prop $s 'username_claimed' '')) `
            -Rank ([int]$rank) -Nsfw ([bool](Get-Prop $s 'isNSFW' $false)) `
            -Method ([string](Get-Prop $s 'request_method' 'GET')) -Payload $payload `
            -Headers (Get-Prop $s 'headers' $null) -Source 'fonte-1'
    }
    return $out
}

<#
.SYNOPSIS
  ↻ ConvertFrom-FormatCDb — Converte a base externa (formato C) para o formato interno.
#>
function ConvertFrom-FormatCDb {
    param($Json)
    $out = @(); $i = 0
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
        if ($reqPayload) { $payload = ($reqPayload | ConvertTo-Json -Compress -Depth 6) }
        $rank = Get-Prop $s 'alexaRank' $null
        if ($null -eq $rank) { $rank = 3000 + $i }
        $protection = @((Get-Prop $s 'protection' @())) -join ','
        $out += New-SiteRecord -Name $prop.Name -Category $cat `
            -Url ([string]$s.url) -UrlProbe ([string](Get-Prop $s 'urlProbe' '')) `
            -UrlMain ([string](Get-Prop $s 'urlMain' '')) `
            -Check ([string](Get-Prop $s 'checkType' 'message')) `
            -Presence $presence -Absence $absence `
            -Regex ([string](Get-Prop $s 'regexCheck' '')) `
            -KnownClaimed ([string](Get-Prop $s 'usernameClaimed' '')) `
            -Rank ([int]$rank) -Nsfw (($tags -join ' ') -match 'adult|dating|porn') `
            -Protection $protection `
            -Method ([string](Get-Prop $s 'requestMethod' 'GET')) -Payload $payload `
            -Headers (Get-Prop $s 'headers' $null) -Source 'fonte-3'
    }
    return $out
}

<#
.SYNOPSIS
  ↻ ConvertFrom-FormatDDb — Converte a base externa (formato D) para o formato interno.
#>
function ConvertFrom-FormatDDb {
    param($Json)
    $out = @()
    foreach ($s in @((Get-Prop $Json 'websites_entries' @()))) {
        $absence = @(@((Get-Prop $s 'detections' @())) |
            Where-Object { (Get-Prop $_ 'type' '') -eq 'advanced' -and (Get-Prop $_ 'string' '') } |
            ForEach-Object { [string](Get-Prop $_ 'string' '') })
        $url = [string](Get-Prop $s 'url' '')
        $hostName = ($url -replace '^https?://(www\.)?', '' -split '/')[0]
        $cat = (([string](Get-Prop $s 'type' 'geral')) -split ' > ')[0].ToLower()
        $out += New-SiteRecord -Name $hostName -Category $cat -Url $url `
            -Check $(if ($absence.Count) { 'message' } else { 'status_code' }) `
            -Absence $absence -Rank ([int](Get-Prop $s 'global_rank' 0)) `
            -Nsfw (([string](Get-Prop $s 'nsfw' 'false')) -eq 'true') -Source 'fonte-4'
    }
    return $out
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
    $sites = switch ($detected) {
        'FormatA' { ConvertFrom-FormatADb $json }
        'FormatB'    { ConvertFrom-FormatBDb $json }
        'FormatC'     { ConvertFrom-FormatCDb $json }
        'FormatD' { ConvertFrom-FormatDDb $json }
        default       { ConvertFrom-XRAVM13Db $json }
    }
    $seen = @{}; $unique = @()
    foreach ($s in ($sites | Sort-Object rank)) {
        $key = "$($s.name.ToLowerInvariant())|$($s.url.ToLowerInvariant())"
        if (-not $seen.ContainsKey($key) -and $s.url -match '\{username\}') {
            $seen[$key] = $true; $unique += $s
        }
    }
    return [pscustomobject]@{
        Sites = $unique; Format = $detected; Path = (Resolve-Path -LiteralPath $Path).Path
        Sha256 = (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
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
    $doc | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $OutPath -Encoding UTF8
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
    $db = Read-DatabaseFile $path 'Auto'
    if ($Sources -and $Sources.Count -gt 0) {
        $db.Sites = @($db.Sites | Where-Object {
            $siteSources = @($_.sources)
            if ($siteSources.Count -eq 0) { $siteSources = @([string]$_.source) }
            @($siteSources | Where-Object { $Sources -contains $_ }).Count -gt 0
        })
    }
    $db.Format = $Label
    return $db
}

<#
.SYNOPSIS
  ▼ Merge-IntoUnifiedDatabase — Funde sites novos na base única, por origem.
#>
function Merge-IntoUnifiedDatabase {
    param($Sites, [string]$SourceName, [string]$SourceUrl, [string]$SourceHash)
    $path = Get-DefaultDatabasePath
    $existing = @()
    if (Test-Path -LiteralPath $path) { $existing = @((Read-DatabaseFile $path 'Auto').Sites) }
    $byKey = [ordered]@{}
    foreach ($site in $existing) {
        $siteSources = @($site.sources | Where-Object { $_ -ne $SourceName })
        if ($siteSources.Count -eq 0 -and [string]$site.source -eq $SourceName) { continue }
        $site.sources = $siteSources
        $byKey["$(([string]$site.name).ToLowerInvariant())|$(([string]$site.url).ToLowerInvariant())"] = $site
    }
    foreach ($site in $Sites) {
        $key = "$(([string]$site.name).ToLowerInvariant())|$(([string]$site.url).ToLowerInvariant())"
        if ($byKey.Contains($key)) {
            $kept = $byKey[$key]
            if (@($kept.sources) -notcontains $SourceName) { $kept.sources = @($kept.sources) + $SourceName }
        } else {
            $site.source = $SourceName
            $site | Add-Member -NotePropertyName sources -NotePropertyValue @($SourceName) -Force
            $byKey[$key] = $site
        }
    }
    $doc = [ordered]@{
        schema = 'xravm13-database/1'; name = 'xravm13'
        note = 'Base única da XRAVM13, sem duplicados.'
        generatedAt = (Get-Date).ToString('o')
        lastUpdate = [ordered]@{ source = $SourceName; sourceUrl = $SourceUrl; sourceSha256 = $SourceHash }
        sites = @($byKey.Values)
    }
    $doc | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $path -Encoding UTF8
    return $path
}
