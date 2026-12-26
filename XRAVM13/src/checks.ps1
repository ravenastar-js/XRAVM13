<#
.SYNOPSIS
  ➜ checks.ps1 — Consulta: scheduler, retry, journal, calibração, dorks e domínios.
#>

<#
.SYNOPSIS
  ▤ Write-ResultLine — Linha de resultado em tempo real, com cor por status.
#>
function Write-ResultLine {
    param($R)
    $symbol = switch ($R.status) {
        'Found' { Get-Symbol 'status' 'found' }
        'Possible' { Get-Symbol 'status' 'possible' }
        'NotFound' { Get-Symbol 'status' 'notFound' }
        'PossibleNotFound' { Get-Symbol 'status' 'possibleNotFound' }
        'Blocked' { Get-Symbol 'status' 'blocked' }
        'Invalid' { Get-Symbol 'status' 'invalid' }
        'Error' { Get-Symbol 'status' 'error' }
        default { Get-Symbol 'status' 'inconclusive' }
    }
    $color = switch ($R.status) {
        'Found' { 'Green' } 'Possible' { 'Yellow' } 'NotFound' { 'DarkGray' }
        'Blocked' { 'Magenta' } 'Error' { 'Red' } default { 'DarkYellow' }
    }
    if ($PrintAll -or $R.status -in @('Found', 'Possible', 'Blocked', 'Error')) {
        $conf = if ($R.confidence) { " $($R.confidence)%" } else { '' }
        $detail = ''
        if ($R.blockReason) { $detail = " [$($R.blockReason)]" }
        elseif ($R.errorKind) { $detail = " [$($R.errorKind)]" }
        Write-Link ("  {0} {1,-22} {2,-16}{3}{4}  {5}" -f $symbol, $R.site,
            $R.status, $conf, $detail, $R.url) $R.url $color
    }
}

<#
.SYNOPSIS
  ➜ New-CheckJob — Trabalho unitário username × site.
#>
function New-CheckJob {
    param([string]$Username, $Site, [string]$SiteJson = '')
    if (-not $SiteJson) { $SiteJson = $Site | ConvertTo-Json -Compress -Depth 8 }
    $probe = [string](Get-Prop $Site 'urlProbe' '')
    if (-not $probe) { $probe = [string]$Site.url }
    return [pscustomobject]@{
        Username = $Username; Site = $Site; SiteJson = $SiteJson
        Host = Get-UrlHostKey $probe; Attempt = 1; ReadyAt = [DateTime]::UtcNow
        Key = "$($Username.ToLowerInvariant())|$(Get-CanonicalSiteKey $Site)"
    }
}

<#
.SYNOPSIS
  ➜ Invoke-JobList — Scheduler com janela limitada, token bucket e journal.
  Nunca enfileira 30 mil runspaces de uma vez: no máximo MaxConcurrency
  trabalhos estão vivos, cada tentativa consome token global e respeita
  o teto por host. Retry só para falha transitória, com backoff/Retry-After.
#>
function Invoke-JobList {
    param(
        $Jobs, [int]$MaxConcurrency = 16, [double]$MaxRate = 10,
        [string]$JournalPath = '', $ExistingResults = @(),
        [int]$Retries = 1, [int]$MaxPerHost = 2, [bool]$FollowRedirects = $false
    )
    if ($MaxConcurrency -lt 1) { $MaxConcurrency = 1 }
    if ($MaxRate -lt 0.1) { $MaxRate = 0.1 }
    if ($MaxPerHost -lt 1) { $MaxPerHost = 1 }
    if ($Retries -lt 0) { $Retries = 0 }

    $results = New-Object System.Collections.Generic.List[object]
    $existingKeys = @{}
    foreach ($existing in @($ExistingResults)) {
        $results.Add($existing)
        $existingKeys[(Get-ResultKey $existing)] = $true
    }
    $queue = New-Object System.Collections.Generic.List[object]
    $seenJobs = @{}
    foreach ($job in @($Jobs)) {
        $profileUrl = ([string]$job.Site.url).Replace('{username}',
            [Uri]::EscapeDataString($job.Username))
        $resultKey = ('{0}|{1}|{2}' -f $job.Username.ToLowerInvariant(),
            ([string]$job.Site.name).ToLowerInvariant(), $profileUrl.ToLowerInvariant())
        if (-not $seenJobs.ContainsKey($job.Key) -and -not $existingKeys.ContainsKey($resultKey)) {
            $seenJobs[$job.Key] = $true; $queue.Add($job)
        }
    }
    $total = $results.Count + $queue.Count
    if ($queue.Count -eq 0) { return $results.ToArray() }

    $journal = $null
    if ($JournalPath) {
        $journalDir = Split-Path -Parent $JournalPath
        if ($journalDir -and -not (Test-Path -LiteralPath $journalDir)) {
            New-Item -ItemType Directory -Path $journalDir -Force | Out-Null
        }
        $journal = New-Object IO.StreamWriter($JournalPath, $true,
            (New-Object Text.UTF8Encoding($false)))
        $journal.AutoFlush = $true
    }
    $pool = [runspacefactory]::CreateRunspacePool(1, $MaxConcurrency)
    $pool.Open()
    $pending = New-Object System.Collections.Generic.List[object]
    $hostActive = @{}
    $done = $results.Count
    $progress = New-ProgressState $total
    $progress.Done = $done
    $progress.Found = @($results | Where-Object { $_.status -in @('Found', 'Possible') }).Count
    $nextStart = [DateTime]::UtcNow
    $intervalMs = 1000.0 / $MaxRate
    $random = New-Object Random
    Write-ProgressBar $progress
    try {
        while ($queue.Count -gt 0 -or $pending.Count -gt 0) {
            $harvested = $false
            for ($i = $pending.Count - 1; $i -ge 0; $i--) {
                if (-not $pending[$i].Handle.IsCompleted) { continue }
                $item = $pending[$i]; $pending.RemoveAt($i); $harvested = $true
                $hostActive[$item.Job.Host] = [Math]::Max(0,
                    [int](Get-Prop $hostActive $item.Job.Host 1) - 1)
                try {
                    $returned = @($item.PS.EndInvoke($item.Handle))
                    if ($returned.Count -eq 0) { throw 'Worker não retornou resultado' }
                    foreach ($r in $returned) {
                        if ($r.retryable -and $item.Job.Attempt -le $Retries) {
                            $retryAfter = [int](Get-Prop $r 'retryAfterSeconds' 0)
                            if ($retryAfter -le 60) {
                                $delay = if ($retryAfter -gt 0) { [double]$retryAfter } else {
                                    [Math]::Min(30.0,
                                        1.5 * [Math]::Pow(2, $item.Job.Attempt - 1) +
                                        $random.NextDouble() * 0.5)
                                }
                                $item.Job.Attempt++
                                $item.Job.ReadyAt = [DateTime]::UtcNow.AddSeconds($delay)
                                $queue.Add($item.Job)
                                continue
                            }
                            $r.signals = @(@($r.signals) +
                                'Retry-After acima de 60s; sem nova tentativa automática') |
                                Sort-Object -Unique
                        }
                        if ($item.Job.Attempt -gt 1) {
                            $r.attempts = $item.Job.Attempt
                            $r.signals = @(@($r.signals) +
                                "resultado após $($item.Job.Attempt) tentativas") |
                                Sort-Object -Unique
                        }
                        $results.Add($r); $done++
                        if ($journal) {
                            $journal.WriteLine(($r | ConvertTo-Json -Compress -Depth 10))
                        }
                        $progress.Done = $done
                        if ($r.status -in @('Found', 'Possible')) { $progress.Found++ }
                        Clear-ProgressBar $progress
                        Write-ResultLine $r
                    }
                } catch {
                    $r = [pscustomobject][ordered]@{
                        username = $item.Job.Username; site = $item.Job.Site.name
                        aliases = @($item.Job.Site.aliases); category = $item.Job.Site.category
                        url = ''; probeUrl = ''; status = 'Error'; confidence = 0
                        httpStatus = 0; finalUrl = ''; title = ''; description = ''
                        image = ''; canonical = ''; linkedHandles = @(); pivotDetails = @()
                        signals = @("falha interna do worker: $($_.Exception.Message)")
                        evidence = [ordered]@{ positive = @(); negative = @(); caps = @() }
                        blockReason = ''; error = $_.Exception.Message
                        errorKind = 'worker'; retryable = $false; retryAfterSeconds = 0
                        attempts = $item.Job.Attempt; redirectChain = @()
                        contentType = ''; bytesRead = 0; bodyTruncated = $false
                        elapsedMs = 0; bodySha256 = ''; checkedAt = (Get-Date).ToString('o')
                        source = $item.Job.Site.source; sources = @($item.Job.Site.sources)
                    }
                    $results.Add($r); $done++
                    if ($journal) {
                        $journal.WriteLine(($r | ConvertTo-Json -Compress -Depth 10))
                    }
                    $progress.Done = $done
                    Clear-ProgressBar $progress
                    Write-ResultLine $r
                } finally {
                    $item.PS.Dispose()
                }
            }

            $startedAny = $false
            while ($pending.Count -lt $MaxConcurrency -and $queue.Count -gt 0 -and
                [DateTime]::UtcNow -ge $nextStart) {
                $eligibleIndex = -1
                $now = [DateTime]::UtcNow
                for ($i = 0; $i -lt $queue.Count; $i++) {
                    $candidate = $queue[$i]
                    $active = 0
                    if ($hostActive.ContainsKey($candidate.Host)) {
                        $active = [int]$hostActive[$candidate.Host]
                    }
                    if ($candidate.ReadyAt -le $now -and $active -lt $MaxPerHost) {
                        $eligibleIndex = $i; break
                    }
                }
                if ($eligibleIndex -lt 0) { break }
                $job = $queue[$eligibleIndex]; $queue.RemoveAt($eligibleIndex)
                $ps = [powershell]::Create()
                $ps.RunspacePool = $pool
                [void]$ps.AddScript($script:WorkerCode)
                [void]$ps.AddArgument($job.SiteJson)
                [void]$ps.AddArgument($job.Username)
                [void]$ps.AddArgument($TimeoutSeconds)
                [void]$ps.AddArgument($UserAgent)
                [void]$ps.AddArgument($Proxy)
                [void]$ps.AddArgument([bool]$BrowserHeaders)
                [void]$ps.AddArgument('')
                [void]$ps.AddArgument([bool]$FollowRedirects)
                [void]$ps.AddArgument([int]$job.Attempt)
                $pending.Add([pscustomobject]@{
                    PS = $ps; Handle = $ps.BeginInvoke(); Job = $job })
                if (-not $hostActive.ContainsKey($job.Host)) { $hostActive[$job.Host] = 0 }
                $hostActive[$job.Host] = [int]$hostActive[$job.Host] + 1
                $nextStart = [DateTime]::UtcNow.AddMilliseconds($intervalMs)
                $startedAny = $true
            }
            Write-ProgressBar $progress
            if (-not $harvested -and -not $startedAny) {
                Start-Sleep -Milliseconds 25
            }
        }
    } finally {
        Clear-ProgressBar $progress
        foreach ($item in @($pending.ToArray())) {
            try { $item.PS.Stop() } catch {}
            try { $item.PS.Dispose() } catch {}
        }
        $pool.Close(); $pool.Dispose()
        if ($journal) { $journal.Dispose() }
    }
    return $results.ToArray()
}

<#
.SYNOPSIS
  ➜ Invoke-Checks — Username(s) × sites, reaproveitando o JSON de cada site.
#>
function Invoke-Checks {
    param(
        [string[]]$Usernames, $Sites, [int]$MaxConcurrency, [double]$MaxRate,
        [string]$JournalPath = '', $ExistingResults = @()
    )
    $jobs = @()
    foreach ($site in @($Sites)) {
        $siteJson = $site | ConvertTo-Json -Compress -Depth 8
        foreach ($username in $Usernames) {
            $jobs += New-CheckJob $username $site $siteJson
        }
    }
    $retryCount = if ($null -ne $Retries) { [int]$Retries } else { 1 }
    $perHost = if ($null -ne $MaxPerHost) { [int]$MaxPerHost } else { 2 }
    return Invoke-JobList $jobs $MaxConcurrency $MaxRate $JournalPath `
        $ExistingResults $retryCount $perHost ([bool]$FollowRedirects)
}

<#
.SYNOPSIS
  ⚗︎ Invoke-Calibration — Calibra por site, com cache e mesmo teto de taxa.
  Um username impossível e, quando a base conhece, um usuário público
  conhecido. Bloqueio na calibração rebaixa a certeza, nunca vira ausência.
#>
function Invoke-Calibration {
    param($Results, $SitesByName)
    $targets = @($Results | Where-Object { $_.status -in @('Found', 'Possible') })
    if ($targets.Count -eq 0) { return $Results }
    if (-not $script:CalibrationCache) { $script:CalibrationCache = @{} }
    $fakeUser = 'xr13' + ([Guid]::NewGuid().ToString('N').Substring(0, 14))
    $jobs = @(); $jobMeta = @{}
    foreach ($r in $targets) {
        $site = $SitesByName["$($r.site)|$($r.url)"]
        if (-not $site) { $site = $SitesByName[$r.site] }
        if (-not $site) { continue }
        $siteKey = Get-CanonicalSiteKey $site
        foreach ($kind in @('fake', 'known')) {
            $cacheKey = "$kind|$siteKey"
            if ($script:CalibrationCache.ContainsKey($cacheKey)) { continue }
            $username = if ($kind -eq 'fake') { $fakeUser } else {
                [string](Get-Prop $site 'knownClaimed' '') }
            if (-not $username -or $username -ieq $r.username) { continue }
            $job = New-CheckJob $username $site
            if (-not $jobMeta.ContainsKey($job.Key)) {
                $jobs += $job
                $jobMeta[$job.Key] = @{ CacheKey = $cacheKey; SiteKey = $siteKey; Kind = $kind }
            }
        }
    }
    if ($jobs.Count -gt 0) {
        Write-C "  Calibrando $($targets.Count) achado(s) em $(@($targets.site | Sort-Object -Unique).Count) site(s): conhecido + impossível..." 'Cyan'
        $retryCount = if ($null -ne $Retries) { [int]$Retries } else { 1 }
        $perHost = if ($null -ne $MaxPerHost) { [int]$MaxPerHost } else { 2 }
        $calibrationResults = @(Invoke-JobList $jobs $effConcurrency $effRate '' @() `
            $retryCount $perHost ([bool]$FollowRedirects))
        foreach ($cr in $calibrationResults) {
            $site = $SitesByName["$($cr.site)|$($cr.url)"]
            if (-not $site) { $site = $SitesByName[$cr.site] }
            if (-not $site) { continue }
            $siteKey = Get-CanonicalSiteKey $site
            $kind = if ($cr.username -eq $fakeUser) { 'fake' } else { 'known' }
            $script:CalibrationCache["$kind|$siteKey"] = $cr
        }
    }
    foreach ($r in $targets) {
        $site = $SitesByName["$($r.site)|$($r.url)"]
        if (-not $site) { $site = $SitesByName[$r.site] }
        if (-not $site) { continue }
        $siteKey = Get-CanonicalSiteKey $site
        $fake = $script:CalibrationCache["fake|$siteKey"]
        $known = $script:CalibrationCache["known|$siteKey"]
        $notes = @()
        if ($fake -and $fake.status -in @('Found', 'Possible')) {
            $r.status = 'Inconclusive'; $r.confidence = [Math]::Min([int]$r.confidence, 30)
            $notes += "calibração FALHOU: usuário impossível também retornou $($fake.status); regra do site não confiável"
            Write-C "  [?] $($r.site): calibração falhou, rebaixado para Inconclusive" 'Yellow'
        } elseif ($fake -and $fake.status -in @('Blocked', 'Error')) {
            $r.confidence = [Math]::Min([int]$r.confidence, 69)
            if ($r.status -eq 'Found') { $r.status = 'Possible' }
            $notes += "calibração inconclusiva: usuário impossível retornou $($fake.status)"
        }
        if ($known) {
            if ($known.status -in @('Found', 'Possible')) {
                if ($r.status -ne 'Inconclusive') {
                    $r.confidence = [Math]::Min(100, [int]$r.confidence + 5)
                }
                $notes += 'calibração OK: conhecido encontrado, impossível ausente'
            } elseif ($known.status -in @('NotFound', 'PossibleNotFound')) {
                $r.confidence = [Math]::Max(0, [int]$r.confidence - 20)
                $notes += "calibração parcial: usuário conhecido retornou $($known.status); regra pode estar desatualizada"
                if ($r.confidence -lt 40 -and $r.status -eq 'Found') { $r.status = 'Possible' }
                if ($r.confidence -lt 40 -and $r.status -eq 'Possible') { $r.status = 'Inconclusive' }
            } else {
                $r.confidence = [Math]::Min([int]$r.confidence, 69)
                if ($r.status -eq 'Found') { $r.status = 'Possible' }
                $notes += "calibração parcial: usuário conhecido retornou $($known.status)"
            }
        } elseif (-not (Get-Prop $site 'knownClaimed' '')) {
            $notes += 'calibração parcial: impossível ausente; sem usuário conhecido na base'
        }
        if ($notes.Count -gt 0) {
            $r.signals = @(@($r.signals) + $notes | Sort-Object -Unique)
            if ($r.evidence) {
                $r.evidence.caps = @(@($r.evidence.caps) + $notes | Sort-Object -Unique)
            }
        }
    }
    return $Results
}

<#
.SYNOPSIS
  ⌕ Get-Dorks — Links de busca de pivot, gerados sem raspar buscadores.
#>
function Get-Dorks {
    param([string]$Name)
    $queries = @(
        "`"$Name`"",
        "`"$Name`" profile OR perfil OR account OR conta",
        "inurl:$Name",
        "`"$Name`" site:github.com OR site:gitlab.com OR site:dev.to",
        "`"$Name`" site:instagram.com OR site:tiktok.com OR site:youtube.com OR site:x.com",
        "`"$Name`" site:reddit.com OR site:tabnews.com.br OR site:medium.com",
        "`"$Name`" site:linkedin.com/in OR site:behance.net OR site:dribbble.com",
        "intitle:`"$Name`""
    )
    $engines = [ordered]@{
        Google = 'https://www.google.com/search?q='
        Bing = 'https://www.bing.com/search?q='
        DuckDuckGo = 'https://duckduckgo.com/?q='
        Brave = 'https://search.brave.com/search?q='
        Yandex = 'https://yandex.com/search/?text='
    }
    $out = @()
    foreach ($query in $queries) {
        foreach ($engine in $engines.Keys) {
            $out += [pscustomobject]@{
                username = $Name; engine = $engine; query = $query
                url = $engines[$engine] + [Uri]::EscapeDataString($query)
            }
        }
    }
    return $out
}

<#
.SYNOPSIS
  ◎ Invoke-DomainCheck — Domínios derivados do username, via RDAP público.
#>
function Invoke-DomainCheck {
    param([string]$Name)
    $base = ($Name -replace '[_\.]', '-').ToLowerInvariant()
    if ($base -notmatch '^[a-z0-9][a-z0-9\-]{0,62}$') { return @() }
    $out = @()
    try { Add-Type -AssemblyName System.Net.Http -ErrorAction SilentlyContinue } catch {}
    $handler = New-Object System.Net.Http.HttpClientHandler
    $handler.AllowAutoRedirect = $true; $handler.UseCookies = $false
    if ($Proxy) {
        $handler.UseProxy = $true
        $handler.Proxy = New-Object System.Net.WebProxy($Proxy)
    }
    $client = New-Object System.Net.Http.HttpClient($handler)
    $client.Timeout = [TimeSpan]::FromSeconds([Math]::Max(2, $TimeoutSeconds))
    try {
        foreach ($tld in @('com', 'com.br', 'net', 'io', 'dev')) {
            $domain = "$base.$tld"
            $status = 'Inconclusive'; $detail = ''
            $request = New-Object System.Net.Http.HttpRequestMessage(
                [System.Net.Http.HttpMethod]::Get, "https://rdap.org/domain/$domain")
            [void]$request.Headers.TryAddWithoutValidation('User-Agent', $UserAgent)
            [void]$request.Headers.TryAddWithoutValidation('Accept', 'application/rdap+json, application/json')
            $response = $null
            try {
                $response = $client.SendAsync($request).GetAwaiter().GetResult()
                $code = [int]$response.StatusCode
                if ($code -eq 200) {
                    $status = 'Registered'; $detail = 'RDAP HTTP 200'
                } elseif ($code -eq 404) {
                    $status = 'PossiblyAvailable'
                    $detail = 'RDAP 404; confirmar no registrador'
                } elseif ($code -eq 429) {
                    $status = 'RateLimited'; $detail = 'RDAP HTTP 429'
                } else {
                    $detail = "RDAP HTTP $code"
                }
            } catch {
                $detail = $_.Exception.Message
                if ($_.Exception.InnerException) { $detail = $_.Exception.InnerException.Message }
            } finally {
                if ($response) { $response.Dispose() }
                $request.Dispose()
            }
            $out += [pscustomobject]@{
                username = $Name; domain = $domain; status = $status; detail = $detail }
            Write-C "  [D] $domain  $status" $(if ($status -eq 'Registered') { 'Green' } else { 'DarkGray' })
            Start-Sleep -Milliseconds 250
        }
    } finally {
        $client.Dispose(); $handler.Dispose()
    }
    return $out
}
