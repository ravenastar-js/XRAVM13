<#
.SYNOPSIS
  ➜ checks.ps1 — Consulta: execução paralela, calibração, dorks e domínios.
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
        Write-Link ("  {0} {1,-22} {2,-16}{3}  {4}" -f $symbol, $R.site, $R.status, $conf, $R.url) $R.url $color
    }
}

<#
.SYNOPSIS
  ➜ Invoke-Checks — Verificações em paralelo, com teto de taxa e progresso.
#>
function Invoke-Checks {
    param([string[]]$Usernames, $Sites, [int]$MaxConcurrency, [double]$MaxRate)
    $jobs = @()
    foreach ($u in $Usernames) {
        foreach ($s in $Sites) { $jobs += [pscustomobject]@{ Username = $u; Site = $s } }
    }
    $total = $jobs.Count
    $results = New-Object System.Collections.Generic.List[object]
    if ($total -eq 0) { return @() }

    $delayMs = 0
    if ($MaxRate -gt 0) { $delayMs = [int][Math]::Ceiling(1000.0 * $MaxConcurrency / $MaxRate) }
    $pool = [runspacefactory]::CreateRunspacePool(1, $MaxConcurrency)
    $pool.Open()
    $pending = New-Object System.Collections.Generic.List[object]
    $done = 0
    $progress = New-ProgressState $total
    Write-ProgressBar $progress
    try {
        foreach ($job in $jobs) {
            $ps = [powershell]::Create()
            $ps.RunspacePool = $pool
            [void]$ps.AddScript($script:WorkerCode)
            [void]$ps.AddArgument(($job.Site | ConvertTo-Json -Compress -Depth 6))
            [void]$ps.AddArgument($job.Username)
            [void]$ps.AddArgument($TimeoutSeconds)
            [void]$ps.AddArgument($UserAgent)
            [void]$ps.AddArgument($Proxy)
            [void]$ps.AddArgument([bool]$BrowserHeaders)
            [void]$ps.AddArgument('')
            $pending.Add([pscustomobject]@{
                PS = $ps; Handle = $ps.BeginInvoke(); Job = $job })
            for ($i = $pending.Count - 1; $i -ge 0; $i--) {
                if ($pending[$i].Handle.IsCompleted) {
                    $item = $pending[$i]; $pending.RemoveAt($i)
                    try {
                        foreach ($r in $item.PS.EndInvoke($item.Handle)) {
                            $results.Add($r); $done++
                            $progress.Done = $done
                            if ($r.status -in @('Found', 'Possible')) { $progress.Found++ }
                            Clear-ProgressBar $progress
                            Write-ResultLine $r
                            Write-ProgressBar $progress
                        }
                    } catch {
                        $results.Add([pscustomobject]@{
                            username = $item.Job.Username; site = $item.Job.Site.name
                            category = $item.Job.Site.category; url = ''; status = 'Error'
                            confidence = 0; httpStatus = 0; error = $_.Exception.Message
                            signals = @(); linkedHandles = @(); title = ''; description = ''
                            image = ''; canonical = ''; finalUrl = ''; probeUrl = ''
                            elapsedMs = 0; bodySha256 = ''; checkedAt = (Get-Date).ToString('o')
                            source = $item.Job.Site.source })
                        $done++
                    } finally { $item.PS.Dispose() }
                }
            }
            Write-ProgressBar $progress
            if ($delayMs -gt 0 -and $MaxConcurrency -gt 1) {
                Start-Sleep -Milliseconds ([int]($delayMs / $MaxConcurrency))
            }
        }
        while ($pending.Count -gt 0) {
            $progressed = $false
            for ($i = $pending.Count - 1; $i -ge 0; $i--) {
                if ($pending[$i].Handle.IsCompleted) {
                    $item = $pending[$i]; $pending.RemoveAt($i); $progressed = $true
                    try {
                        foreach ($r in $item.PS.EndInvoke($item.Handle)) {
                            $results.Add($r); $done++
                            $progress.Done = $done
                            if ($r.status -in @('Found', 'Possible')) { $progress.Found++ }
                            Clear-ProgressBar $progress
                            Write-ResultLine $r
                            Write-ProgressBar $progress
                        }
                    } catch {
                        $results.Add([pscustomobject]@{
                            username = $item.Job.Username; site = $item.Job.Site.name
                            category = $item.Job.Site.category; url = ''; status = 'Error'
                            confidence = 0; httpStatus = 0; error = $_.Exception.Message
                            signals = @(); linkedHandles = @(); title = ''; description = ''
                            image = ''; canonical = ''; finalUrl = ''; probeUrl = ''
                            elapsedMs = 0; bodySha256 = ''; checkedAt = (Get-Date).ToString('o')
                            source = $item.Job.Site.source })
                        $done++
                    } finally { $item.PS.Dispose() }
                    Write-ProgressBar $progress
                }
            }
            if (-not $progressed) { Write-ProgressBar $progress; Start-Sleep -Milliseconds 80 }
        }
    } finally {
        Clear-ProgressBar $progress
        $pool.Close(); $pool.Dispose()
    }
    return $results.ToArray()
}

<#
.SYNOPSIS
  ⚗︎ Invoke-Calibration — Revalida achados com usuário conhecido e impossível.
#>
function Invoke-Calibration {
    param($Results, $SitesByName)
    $targets = @($Results | Where-Object { $_.status -in @('Found', 'Possible') })
    if ($targets.Count -eq 0) { return $Results }
    Write-C "  Calibrando $($targets.Count) achado(s): usuário conhecido + usuário impossível..." 'Cyan'
    $random = 'xr13' + ([Guid]::NewGuid().ToString('N').Substring(0, 14))
    foreach ($r in $targets) {
        $site = $SitesByName[$r.site]
        if (-not $site) { continue }
        $siteJson = $site | ConvertTo-Json -Compress -Depth 6
        $fake = & $script:Worker $siteJson $random $TimeoutSeconds $UserAgent $Proxy ([bool]$BrowserHeaders) ''
        if ($fake.status -in @('Found', 'Possible')) {
            $r.status = 'Inconclusive'; $r.confidence = [Math]::Min($r.confidence, 30)
            $r.signals = @($r.signals) + @("calibração FALHOU: usuário impossível também retornou $($fake.status) (regra do site não confiável)")
            Write-C "  [?] $($r.site): calibração falhou, rebaixado para Inconclusive" 'Yellow'
            continue
        }
        $known = [string](Get-Prop $site 'knownClaimed' '')
        if ($known) {
            $knownResult = & $script:Worker $siteJson $known $TimeoutSeconds $UserAgent $Proxy ([bool]$BrowserHeaders) ''
            if ($knownResult.status -in @('Found', 'Possible')) {
                $r.confidence = [Math]::Min(100, $r.confidence + 5)
                $r.signals = @($r.signals) + @('calibração OK: conhecido encontrado, impossível ausente')
            } else {
                $r.confidence = [Math]::Max(0, $r.confidence - 20)
                $r.signals = @($r.signals) + @("calibração parcial: usuário conhecido retornou $($knownResult.status) (regra pode estar desatualizada)")
                if ($r.confidence -lt 40 -and $r.status -eq 'Found') { $r.status = 'Possible' }
            }
        } else {
            $r.signals = @($r.signals) + @('calibração parcial: impossível ausente; sem usuário conhecido na base')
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
    $q = [Uri]::EscapeDataString("`"$Name`"")
    $queries = @(
        "`"$Name`"",
        "`"$Name`" profile OR perfil OR account OR conta",
        "inurl:$Name",
        "`"$Name`" site:github.com OR site:gitlab.com OR site:dev.to",
        "`"$Name`" site:instagram.com OR site:tiktok.com OR site:youtube.com OR site:x.com",
        "`"$Name`" site:reddit.com OR site:tabnews.com.br OR site:medium.com",
        "`"$Name`" (gmail.com OR outlook.com OR hotmail.com OR yahoo.com)",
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
  ◎ Invoke-DomainCheck — Domínios com o username, via RDAP.
#>
function Invoke-DomainCheck {
    param([string]$Name)
    $base = ($Name -replace '[_\.]', '-').ToLowerInvariant()
    $out = @()
    foreach ($tld in @('com', 'com.br', 'net', 'io', 'dev')) {
        $domain = "$base.$tld"
        $status = 'Inconclusive'; $detail = ''
        try {
            $resp = Invoke-WebRequest -Uri "https://rdap.org/domain/$domain" `
                -TimeoutSec $TimeoutSeconds -UseBasicParsing -ErrorAction Stop
            $status = 'Registered'; $detail = "RDAP HTTP $($resp.StatusCode)"
        } catch {
            $code = 0
            if ($_.Exception.Response) { $code = [int]$_.Exception.Response.StatusCode }
            if ($code -eq 404) { $status = 'PossiblyAvailable'; $detail = 'RDAP 404 (confirmar no registrador)' }
            else { $detail = $_.Exception.Message }
        }
        $out += [pscustomobject]@{ username = $Name; domain = $domain; status = $status; detail = $detail }
        Write-C "  [D] $domain  $status" $(if ($status -eq 'Registered') { 'Green' } else { 'DarkGray' })
        Start-Sleep -Milliseconds 250
    }
    return $out
}
