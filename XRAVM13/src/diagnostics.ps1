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
        @{ Name = '403 captcha = Blocked (sem bypass)'; Check = 'status_code'
           Mock = @{ status = 403; body = 'Please verify you are human - captcha' }; Expect = 'Blocked' },
        @{ Name = 'redirect para login = Blocked'; Check = 'response_url'
           Mock = @{ status = 302; body = ''; finalUrl = 'https://example.com/login' }; Expect = 'Blocked' },
        @{ Name = 'WMN código+texto = Found'; Check = 'wmn'
           Presence = @('profile of'); Absence = @('no such user')
           Mock = @{ status = 200; body = 'profile of ravenastar' }; Expect = 'Found' },
        @{ Name = 'WMN ausência = NotFound'; Check = 'wmn'
           Presence = @('profile of'); Absence = @('no such user')
           Mock = @{ status = 404; body = 'no such user' }; Expect = 'NotFound' },
        @{ Name = '200 genérico sem sinais = Possible/Inconclusive'; Check = 'status_code'
           Mock = @{ status = 200; body = '<title>Home</title>' }; Expect = 'Possible' }
    )
    $passed = 0
    foreach ($case in $cases) {
        $site = New-SiteRecord -Name 'SelfTestSite' -Category 'test' `
            -Url 'https://example.com/{username}' -Check $case.Check `
            -Presence @($case.Presence) -Absence @($case.Absence)
        $mockJson = $case.Mock | ConvertTo-Json -Compress
        $r = & $script:Worker ($site | ConvertTo-Json -Compress -Depth 6) 'ravenastar' 5 'selftest' '' $false $mockJson
        $ok = ($r.status -eq $case.Expect)
        if ($ok) { $passed++ }
        $mark = if ($ok) { '✓ ' } else { '[FALHA]' }
        Write-C "  $mark $($case.Name) -> $($r.status) $($r.confidence)%" $(if ($ok) { 'Green' } else { 'Red' })
    }
    Write-Host ''
    Write-C "  Resultado: $passed/$($cases.Count) testes aprovados." $(if ($passed -eq $cases.Count) { 'Green' } else { 'Red' })
    if ($passed -ne $cases.Count) { exit 1 }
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
    } else {
        & $addCheck 'Base' $false "xravm13.json não encontrada em $dbPath"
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
