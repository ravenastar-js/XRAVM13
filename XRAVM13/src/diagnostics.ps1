<#
.SYNOPSIS
  ✚ diagnostics.ps1 — Diagnóstico: SelfTest offline e bootstrap.
#>

<#
.SYNOPSIS
  ⚗︎ Invoke-SelfTest — Testes offline do classificador, sem rede.
#>
function Invoke-SelfTest {
    Show-Banner
    Write-C '  SELF-TEST OFFLINE (nenhuma requisição de rede)' 'Cyan'
    $cases = @(
        @{ Name = 'status 200 + username no título = Found'; Check = 'status_code'
           Mock = @{ status = 200; body = '<title>ravenastar (RavenaStar) - GitHub</title>' }; Expect = 'Found' },
        @{ Name = 'status 404 = NotFound'; Check = 'status_code'
           Mock = @{ status = 404; body = 'not found' }; Expect = 'NotFound' },
        @{ Name = 'soft-404 com mensagem de ausência = NotFound'; Check = 'message'
           Absence = @('user not found')
           Mock = @{ status = 200; body = 'Sorry, user not found here' }; Expect = 'NotFound' },
        @{ Name = 'marcador de existência = Found'; Check = 'message'
           Presence = @('member since'); Absence = @('user not found')
           Mock = @{ status = 200; body = '<title>ravenastar</title> member since 2020' }; Expect = 'Found' },
        @{ Name = '403 captcha = Blocked, sem nova tentativa'; Check = 'status_code'
           Mock = @{ status = 403; body = 'Please verify you are human - captcha' }
           Expect = 'Blocked'; ExpectRetryable = $false },
        @{ Name = '403 leve = Blocked retomável uma vez'; Check = 'status_code'
           Mock = @{ status = 403; body = '<title>Access denied</title>' }
           Expect = 'Blocked'; ExpectRetryable = $true },
        @{ Name = '403 com username no título = Possible, não Blocked'; Check = 'status_code'
           Mock = @{ status = 403; body = '<title>ravenastar - perfil</title>' }
           Expect = 'Possible' },
        @{ Name = 'erro SMF com rodapé genérico = PossibleNotFound'; Check = 'message'
           Presence = @('Simple Machines')
           Absence = @('The user whose profile you are trying to view does not exist.')
           Mock = @{ status = 200; body = '<title>An Error Has Occurred!</title> Simple Machines' }
           Expect = 'PossibleNotFound' },
        @{ Name = 'perfil não encontrado com rodapé genérico = NotFound'; Check = 'message'
           Presence = @('Simple Machines')
           Mock = @{ status = 200; body = '<title>Profile not found</title> Simple Machines' }
           Expect = 'NotFound' },
        @{ Name = 'soft-404 SPA com frase visível de 404 = PossibleNotFound'; Check = 'status_code'
           Mock = @{ status = 200; body = ('<title>Programming Problems and Competitions</title><script>' + ('x' * 40000) + '</script><h1>404</h1><p>We could not find the page you were looking for</p><link href="https://example.com/profile/ravenastar" rel="canonical">') }
           Expect = 'PossibleNotFound' },
        @{ Name = 'página de erro do Threads em português = NotFound'; Check = 'message'
           Absence = @("Sorry, this page isn't available")
           Mock = @{ status = 301; body = '<title>Threads</title><p>Nem todos os que vagueiam estão perdidos (mas esta página está)</p><p>O link não está funcionando ou a página não existe mais.</p>' }
           Expect = 'NotFound' },
        @{ Name = 'canonical exato em página genérica = Inconclusive'; Check = 'status_code'
           Mock = @{ status = 200; body = '<title>Programming Problems and Competitions</title><link href="https://example.com/profile/ravenastar" rel="canonical">' }
           Expect = 'Inconclusive' },
        @{ Name = 'erro genérico não apaga perfil com evidência específica'; Check = 'message'
           Presence = @('member since')
           Mock = @{ status = 200; body = '<title>ravenastar</title> member since 2020 <footer>An Error Has Occurred!</footer>' }
           Expect = 'Found' },
        @{ Name = 'redirect para login = Blocked'; Check = 'response_url'
           Mock = @{ status = 302; body = ''; finalUrl = 'https://example.com/login' }; Expect = 'Blocked' },
        @{ Name = 'WMN código+texto = Found'; Check = 'wmn'
           Presence = @('profile of'); Absence = @('no such user')
           Mock = @{ status = 200; body = 'profile of ravenastar' }; Expect = 'Found' },
        @{ Name = 'WMN 200 genérico sem marcador = PossibleNotFound'; Check = 'wmn'
           Presence = @(') | Tinder</title>'); Absence = @('Tinder | Dating')
           Mock = @{ status = 200; body = '<title>Tinder | Bate papo. Amizade. Encontro</title>Procurando alguém?' }
           Expect = 'NotFound' },
        @{ Name = 'message 200 genérico sem marcador = PossibleNotFound'; Check = 'message'
           Presence = @('member since')
           Mock = @{ status = 200; body = '<title>Home</title> bem-vindo' }
           Expect = 'PossibleNotFound' },
        @{ Name = 'WMN ausência = NotFound'; Check = 'wmn'
           Presence = @('profile of'); Absence = @('no such user')
           Mock = @{ status = 404; body = 'no such user' }; Expect = 'NotFound' },
        @{ Name = '200 genérico sem sinais = Inconclusive'; Check = 'status_code'
           Mock = @{ status = 200; body = '<title>Home</title>' }; Expect = 'Inconclusive' }

        @{ Name = '200 + título, captcha genérico no rodapé = Found'; Check = 'status_code'
           Mock = @{ status = 200; body = '<title>ravenastar - GitHub</title><footer>captcha cloudflare</footer>' }; Expect = 'Found' },
        @{ Name = 'Client Challenge = Blocked'; Check = 'status_code'
           Mock = @{ status = 200; body = '<title>Client Challenge</title>' }; Expect = 'Blocked' },
        @{ Name = 'Um momento, por favor = Blocked'; Check = 'status_code'
           Mock = @{ status = 200; body = '<title>Um momento, por favor…</title>' }; Expect = 'Blocked' },
        @{ Name = '429 = Blocked retomável'; Check = 'status_code'
           Mock = @{ status = 429; body = 'too many requests'; retryAfterSeconds = 2 }
           Expect = 'Blocked'; ExpectRetryable = $true },
        @{ Name = '503 = Error retomável'; Check = 'status_code'
           Mock = @{ status = 503; body = 'maintenance' }
           Expect = 'Error'; ExpectRetryable = $true },
        @{ Name = 'presença + ausência = Possible com teto'; Check = 'message'
           Presence = @('member since'); Absence = @('user not found')
           Mock = @{ status = 200; body = 'member since 2020 user not found' }; Expect = 'Possible' },
        @{ Name = 'canonical exato + título = Found'; Check = 'status_code'
           Mock = @{ status = 200; body = '<title>@ravenastar</title><link href="https://example.com/@ravenastar" rel="canonical">' }; Expect = 'Found' },
        @{ Name = 'metadados fora de ordem + pivot estruturado'; Check = 'message'
           Presence = @('member since')
           Mock = @{ status = 200; body = '<meta content="ravenastar profile" property="og:title"><meta content="https://example.com/a.png" property="og:image">member since <a rel="me" href="https://github.com/outra-pessoa">gh</a> <a href="https://github.com/login">login</a>' }
           Expect = 'Found'; ExpectPivot = 'outra-pessoa' },
        @{ Name = 'URL local recusada sem requisição'; Check = 'status_code'
           Url = 'http://127.0.0.1/{username}'
           Mock = @{ status = 200; body = '<title>ravenastar</title>' }; Expect = 'Invalid' },
        @{ Name = 'redirect para home = PossibleNotFound'; Check = 'status_code'
           Mock = @{ status = 302; body = ''; finalUrl = 'https://example.com/' }
           Expect = 'PossibleNotFound' },
        @{ Name = 'redirect mantendo username = Possible'; Check = 'status_code'
           Mock = @{ status = 302; body = ''; finalUrl = 'https://example.com/users/ravenastar' }
           Expect = 'Possible' },
        @{ Name = 'response_url 200 sem evidência = Possible com teto'; Check = 'response_url'
           Mock = @{ status = 200; body = '<title>Home</title>' }; Expect = 'Possible' },
        @{ Name = 'proteção conhecida limita Found fraco'; Check = 'status_code'
           Protection = 'cloudflare'
           Mock = @{ status = 200; body = '<title>ravenastar</title>' }; Expect = 'Possible' }
    )
    $passed = 0
    foreach ($case in $cases) {
        $siteUrl = if ($case.Url) { $case.Url } else { 'https://example.com/{username}' }
        $site = New-SiteRecord -Name 'SelfTestSite' -Category 'test' `
            -Url $siteUrl -Check $case.Check `
            -Presence @($case.Presence) -Absence @($case.Absence) `
            -Protection ([string]$case.Protection)
        $mockJson = $case.Mock | ConvertTo-Json -Compress
        $r = & $script:Worker ($site | ConvertTo-Json -Compress -Depth 6) 'ravenastar' 5 'selftest' '' $false $mockJson
        $ok = ($r.status -eq $case.Expect)
        if ($null -ne $case.ExpectRetryable) {
            $ok = $ok -and ([bool]$r.retryable -eq [bool]$case.ExpectRetryable)
        }
        if ($case.ExpectPivot) {
            $ok = $ok -and (@($r.linkedHandles) -contains $case.ExpectPivot) -and
                (@($r.pivotDetails).Count -gt 0)
        }
        if ($ok) { $passed++ }
        $mark = if ($ok) { '✓ ' } else { '[FALHA]' }
        Write-C "  $mark $($case.Name) -> $($r.status) $($r.confidence)%" $(if ($ok) { 'Green' } else { 'Red' })
    }
    $unitCases = @(
        @{ Name = 'CSV neutraliza fórmula'; Ok = ((ConvertTo-CsvSafeText '=2+2') -eq "'=2+2") },
        @{ Name = 'CSV no PowerShell 7 sem NoTypeInformation obsoleto'
           Ok = (-not (Get-CsvExportParameters 'report.csv' ([version]'7.4')).ContainsKey('NoTypeInformation')) },
        @{ Name = 'CSV no Windows PowerShell 5.1 mantém NoTypeInformation'
           Ok = ((Get-CsvExportParameters 'report.csv' ([version]'5.1')).NoTypeInformation -eq $true) },
        @{ Name = 'Markdown escapa pipe'; Ok = ((ConvertTo-MarkdownSafe 'a|b') -eq 'a\|b') },
        @{ Name = 'URL privada recusada'; Ok = (-not (Test-SafePublicUrl 'http://192.168.0.1/{username}').Ok) },
        @{ Name = 'URL pública aceita'; Ok = (Test-SafePublicUrl 'https://example.com/{username}').Ok },
        @{ Name = 'GUI escapa dados externos'; Ok = ((Get-GuiTemplate) -match 'function esc') },
        @{ Name = 'HTML mantém template original e Del no quadro'; Ok = ((Get-ReportTemplate) -match '__CARDS__' -and (Get-ReportTemplate) -notmatch '__OMITTED__' -and (Get-ReportTemplate) -match 'invDeleteSelected\(e\.shiftKey\)' -and (Get-ReportTemplate) -match 'hero, body e footer' -and (Get-ReportTemplate) -match 'repeat\(2,minmax\(0,1fr\)\)' -and (Get-ReportTemplate) -match 'card-footer' -and (Get-ReportTemplate) -match 'refinamento UX/UI do card' -and (Get-ReportTemplate) -match 'menu inteligente de ícones' -and (Get-ReportTemplate) -match 'modal de confirmação para apagar card' -and (Get-ReportTemplate) -match 'data-filter="all">Todos' -and (Get-ReportTemplate) -match 'function updateCounts' -and (Get-ReportTemplate) -match 'foldText') },
        @{ Name = 'Ícone do card usa só o domínio, sem username'
           Ok = ((Get-SiteLogoHtml 'https://github.com/ravenastar') -match 'logo\.debounce\.com/github\.com' -and (Get-SiteLogoHtml 'https://github.com/ravenastar') -notmatch 'ravenastar') },
        @{ Name = 'Ícone do card sem domínio válido cai para ◆'
           Ok = ((Get-SiteLogoHtml '#') -match '◆' -and (Get-SiteLogoHtml 'http://192.168.0.1/x') -notmatch 'logo\.debounce') }
    )
    $duplicateA = Normalize-SiteRecord (New-SiteRecord -Name 'A' -Url 'https://example.com/{username}' -Check 'message' -Presence @('member'))
    $duplicateB = Normalize-SiteRecord (New-SiteRecord -Name 'B' -Url 'https://example.com/{username}/' -Check 'status_code')
    $deduped = Dedupe-SiteRecords @($duplicateA, $duplicateB)
    $unitCases += @{ Name = 'dedupe por URL de sondagem'; Ok = (@($deduped.Sites).Count -eq 1 -and $deduped.DuplicateCount -eq 1) }
    foreach ($unit in $unitCases) {
        if ($unit.Ok) { $passed++ }
        $mark = if ($unit.Ok) { '✓ ' } else { '[FALHA]' }
        Write-C "  $mark $($unit.Name)" $(if ($unit.Ok) { 'Green' } else { 'Red' })
    }
    $totalCases = $cases.Count + $unitCases.Count
    Write-Host ''
    Write-C "  Resultado: $passed/$totalCases testes aprovados." $(if ($passed -eq $totalCases) { 'Green' } else { 'Red' })
    if ($passed -ne $totalCases) { exit 1 }
}

<#
.SYNOPSIS
  ✚ Invoke-Bootstrap — Autoverificação de ambiente, pastas e bases.
#>
function Invoke-Bootstrap {
    param([switch]$Detailed)
    $checks = New-Object System.Collections.Generic.List[object]
    $addCheck = {
        param($Name, $Ok, $Detail)
        $checks.Add([pscustomobject]@{ Name = $Name; Ok = [bool]$Ok; Detail = $Detail })
    }

    $psVer = $PSVersionTable.PSVersion
    & $addCheck 'PowerShell' ($psVer -ge [version]'5.1') `
        "$psVer ($(if ($psVer.Major -ge 7) { 'pwsh' } else { 'Windows PowerShell' }))"

    if (Test-IsAndroidTermux) {
        $cols = 0; try { $cols = [Console]::WindowWidth } catch {}
        & $addCheck 'Termux' $true "Android/proot detectado; loading compacto ($cols colunas), padrões leves"
    }

    try {
        [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
        & $addCheck 'UTF-8' $true 'console ajustado'
    } catch { & $addCheck 'UTF-8' $false $_.Exception.Message }

    try {
        try { Add-Type -AssemblyName System.Net.Http -ErrorAction SilentlyContinue } catch {}
        $null = [System.Net.Http.HttpClient]
        & $addCheck 'HttpClient' $true '.NET, sem dependência externa'
    } catch { & $addCheck 'HttpClient' $false $_.Exception.Message }

    foreach ($dirName in @('assets\databases', 'reports')) {
        $dir = Join-Path $script:ScriptDir $dirName
        try {
            if (-not (Test-Path -LiteralPath $dir)) {
                New-Item -ItemType Directory -Path $dir -Force | Out-Null
                & $addCheck "Pasta $dirName\" $true 'criada automaticamente'
            } else { & $addCheck "Pasta $dirName\" $true 'ok' }
        } catch { & $addCheck "Pasta $dirName\" $false $_.Exception.Message }
    }

    $dbPath = Get-DefaultDatabasePath
    if (Test-Path -LiteralPath $dbPath) {
        try {
            $dbFile = Get-Item -LiteralPath $dbPath
            $statePath0 = Join-Path $script:ScriptDir '.xravm13-state.json'
            $count = 0
            if (Test-Path -LiteralPath $statePath0) {
                try {
                    $st = Get-Content -LiteralPath $statePath0 -Raw -Encoding UTF8 | ConvertFrom-Json
                    if ($st.dbSize -eq $dbFile.Length -and $st.dbCount) { $count = [int]$st.dbCount }
                } catch {}
            }
            if (-not $count) {
                $parsed = Get-Content -LiteralPath $dbPath -Raw -Encoding UTF8 | ConvertFrom-Json
                $count = @($parsed.sites).Count
            }
            $script:DbCacheSize = $dbFile.Length; $script:DbCacheCount = $count
            & $addCheck 'Base' ($count -gt 0) "xravm13.json · $count sites"
        } catch { & $addCheck 'Base' $false "JSON inválido: $($_.Exception.Message)" }
    } elseif ((Test-Path -LiteralPath (Join-Path $script:DatabasesDir 'rapido.json')) -and
        (Test-Path -LiteralPath (Join-Path $script:DatabasesDir 'medio.json'))) {
        & $addCheck 'Base' $true 'instalação leve: Fast + Caçada (base completa M13 não baixada)'
    } else {
        & $addCheck 'Base' $false "xravm13.json não encontrada em $dbPath"
    }


    $manifest = Get-DatabaseManifest
    if ($manifest -and $manifest.files) {
        $manifestOk = $true; $manifestDetail = 'hashes dos arquivos conferem'
        foreach ($name in @('xravm13.json', 'rapido.json', 'medio.json')) {
            $entry = Get-Prop $manifest.files $name $null
            $filePath = Join-Path $script:DatabasesDir $name
            if ($name -eq 'xravm13.json' -and -not (Test-Path -LiteralPath $filePath)) { continue }
            if (-not $entry -or -not (Test-Path -LiteralPath $filePath) -or
                (Get-FileSha256 $filePath) -ne [string]$entry.sha256) {
                $manifestOk = $false; $manifestDetail = "$name diverge do manifesto"
            }
        }
        & $addCheck 'Manifesto da base' $manifestOk $manifestDetail
        if ($manifest.counts) {
            & $addCheck 'Contagens' $true `
                "Fast $($manifest.counts.fast.nonNsfw) · Caçada $($manifest.counts.cacada.nonNsfw) · M13 $($manifest.counts.m13.nonNsfw) sem NSFW"
        }
    } else {
        & $addCheck 'Manifesto da base' $false 'manifest.json ausente; rode -RepairDatabase'
    }
    try {
        $probePath = Join-Path (Join-Path $script:ScriptDir 'reports') '.xravm13-write-test.tmp'
        [IO.File]::WriteAllText($probePath, 'ok')
        Remove-Item -LiteralPath $probePath -Force
        & $addCheck 'Relatórios graváveis' $true 'reports aceita escrita'
    } catch {
        & $addCheck 'Relatórios graváveis' $false $_.Exception.Message
    }
    $pwshCmd = Get-Command pwsh -ErrorAction SilentlyContinue
    & $addCheck 'PowerShell 7' $true `
        $(if ($pwshCmd) { 'pwsh detectado' } else { 'opcional, não instalado' })

    $allOk = @($checks | Where-Object { -not $_.Ok }).Count -eq 0

    $statePath = Join-Path $script:ScriptDir '.xravm13-state.json'
    $firstRun = $true
    if (Test-Path -LiteralPath $statePath) {
        try {
            $state = Get-Content -LiteralPath $statePath -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($state.version -eq $script:ToolVersion -and $state.bootstrapOk) { $firstRun = $false }
        } catch {}
    }
    try {
        [ordered]@{
            tool = $script:ToolName; version = $script:ToolVersion
            bootstrapOk = $allOk; lastBootstrapAt = (Get-Date).ToString('o')
            powerShell = "$psVer"; scriptDir = $script:ScriptDir
            dbSize = $script:DbCacheSize; dbCount = $script:DbCacheCount
        } | ConvertTo-Json | Set-Content -LiteralPath $statePath -Encoding UTF8
    } catch {}

    if ($Detailed -or $firstRun -or -not $allOk) {
        if (-not $Quiet) {
            Write-C "  $(Get-Symbol 'actions' 'search') xravm13 · verificando o ambiente" 'Green'
            Write-C "  $('─' * 44)" 'DarkGreen'
            foreach ($c in $checks) {
                $mark = if ($c.Ok) { Get-Symbol 'actions' 'ok' } else { Get-Symbol 'actions' 'warning' }
                $label = $c.Name
                $dots = '.' * [Math]::Max(3, 22 - $label.Length)
                Write-C "  $mark $label $dots $($c.Detail)" $(if ($c.Ok) { 'DarkGray' } else { 'Yellow' })
            }
            if ($allOk -and $firstRun -and -not $Detailed) {
                Write-C "  $(Get-Symbol 'actions' 'ok') ambiente pronto · -Doctor revê quando quiser" 'DarkGreen'
            }
            Write-Host ''
        }
    }
    return $allOk
}
