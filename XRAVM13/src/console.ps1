<#
.SYNOPSIS
  ✎ console.ps1 — Console: banner, cores e ajuda.
#>

<#
.SYNOPSIS
  ✎ Write-C — Texto colorido no console, respeitando -Quiet e -NoColor.
#>
function Write-C {
    param([string]$Text, [string]$Color = 'Gray', [switch]$NoNewline)
    if ($Quiet -and $Color -ne 'Red') { return }
    if ($script:UseColor -and -not [Console]::IsOutputRedirected) {
        $codes = @{
            Black = 30; DarkRed = 31; DarkGreen = 32; DarkYellow = 33; DarkBlue = 34
            DarkMagenta = 35; DarkCyan = 36; Gray = 37; DarkGray = 90; Red = 91
            Green = 92; Yellow = 93; Blue = 94; Magenta = 95; Cyan = 96; White = 97
        }
        $code = $codes[$Color]; if (-not $code) { $code = 37 }
        $line = "$script:Esc[24;${code}m$Text$script:Esc[24m$script:Esc[0m"
        if ($NoNewline) { Write-Host $line -NoNewline } else { Write-Host $line }
    } else {
        if ($NoNewline) { Write-Host $Text -NoNewline } else { Write-Host $Text }
    }
}

<#
.SYNOPSIS
  ☰ Write-Rgb — Linha em cor RGB verdadeira, usada no gradiente do banner.
#>
function Write-Rgb {
    param([string]$Text, [int]$R, [int]$G, [int]$B)
    if ($Quiet) { return }
    if ($script:UseColor -and -not [Console]::IsOutputRedirected) {
        Write-Host "$script:Esc[24;38;2;${R};${G};${B}m$Text$script:Esc[24m$script:Esc[0m"
    } else { Write-Host $Text }
}

<#
.SYNOPSIS
  ♥ Show-Banner — Banner em blocos lido de assets/banner.txt.
#>
function Show-Banner {
    if ($Quiet) { return }
    $art = @()
    $bannerPath = Join-Path $script:AssetsDir 'banner.txt'
    if (Test-Path -LiteralPath $bannerPath) {
        $art = @(Get-Content -LiteralPath $bannerPath -Encoding UTF8)
    }
    $shades = @(@(0, 255, 140), @(0, 240, 130), @(0, 220, 115), @(0, 200, 100), @(0, 175, 85), @(0, 150, 70))
    Write-Host ''
    for ($i = 0; $i -lt $art.Count; $i++) {
        $s = $shades[[Math]::Min($i, $shades.Count - 1)]
        Write-Rgb "  $($art[$i])" $s[0] $s[1] $s[2]
    }
    Write-C "  $($script:Config.banner.subtitle)" 'DarkGreen'
    $via = switch ($env:XRAVM13_VIA) {
        'script'  { 'via run.cmd · modo local, sem instalar' }
        'comando' { 'via comando global · xravm13' }
        default   { 'via PowerShell direto' }
    }
    Write-C "  ⌕ $via" 'DarkGray'
    Write-Host ''
}

<#
.SYNOPSIS
  ☰ Show-Help — Ajuda completa da linha de comando.
#>
function Show-Help {
    Show-Banner
    $manifest = Get-DatabaseManifest
    $fastCount = '113'; $huntCount = '1.098'; $m13Count = '29.597'
    if ($manifest -and $manifest.counts) {
        $fastCount = '{0:N0}' -f [int]$manifest.counts.fast.nonNsfw
        $huntCount = '{0:N0}' -f [int]$manifest.counts.cacada.nonNsfw
        $m13Count = '{0:N0}' -f [int]$manifest.counts.m13.nonNsfw
        $fastCount = $fastCount.Replace(',', '.')
        $huntCount = $huntCount.Replace(',', '.')
        $m13Count = $m13Count.Replace(',', '.')
    }
    Write-C 'USO' 'Green'
    Write-C '  xravm13 <username>[,<username>...] [opções]   (após install.cmd)'
    Write-C '  .\XRAVM13.ps1 <username>[,<username>...] [opções]'
    Write-C '  .\XRAVM13.ps1 -InputFile .\usernames.txt -ScopeFile .\scope.json'
    Write-Host ''
    Write-C 'MODOS SEM REDE' 'Green'
    Write-C '  -DryRun <user>          plano de verificação, zero requisições'
    Write-C '  -SelfTest               testes offline do classificador'
    Write-C '  -ListSites              lista a base sem username (respeita filtros/-Top)'
    Write-C '  -ListCategories         lista categorias e contagens sem username'
    Write-C '  -InitScope              cria scope.json para preencher'
    Write-C '  -Web [-Port 17888]     interface web local (somente 127.0.0.1)'
    Write-C '  -Doctor                 diagnóstico completo do ambiente (bootstrap)'
    Write-C '  -NoBootstrap            pula a autoverificação inicial'
    Write-Host ''
    Write-C 'BUSCA' 'Green'
    Write-C '  -Scan Rapido|Medio|Completo   nível de cobertura (padrão: Medio)'
    Write-C "       Fast: $fastCount sites | Caçada: $huntCount sites | M13: $m13Count sites (sem NSFW)"
    Write-C '  -Base Curada|Tudo  (seleção principal ou base completa, opcional)'
    Write-C '  -ScopeFile <arq>        escopo escrito formal (opcional; sem ele, registro automático)'
    Write-C '  -StrictScope            exige -ScopeFile (modo formal M-13)'
    Write-C '  -Purpose "..."          finalidade registrada no relatório (sem perguntas)'
    Write-C '  -Category dev,social    filtra categorias  |  -ExcludeCategory dating'
    Write-C '  -Site GitHub,Reddit     filtra sites       |  -Top 80  (maior rank)'
    Write-C '  -Variants               testa variantes _ - . do username'
    Write-C '  -IncludeNsfw            inclui NSFW (exige permissão no escopo)'
    Write-C '  -Calibrate              revalida os achados com usuário conhecido + impossível'
    Write-C '  -NoDorks                não gera queries de pivot (padrão: gerar)'
    Write-C '  -DomainCheck            RDAP para <user>.com/.com.br/.net/.io/.dev'
    Write-C '  -Recursive 1            pivots de Found, com -MaxPivots 5 e escopo *'
    Write-C '  -Concurrency 8          paralelismo (1-32) | -RatePerSecond 6 (teto global)'
    Write-C '  -MaxPerHost 2           teto por host | -Retries 1 (falha transitória/403 leve)'
    Write-C '  -NoFollowRedirects      não segue redirects (padrão: até 3 no mesmo host, nunca login)'
    Write-C '  -MaxRequests 5000       orçamento máximo de verificações iniciais'
    Write-C '  -TimeoutSeconds 12      timeout por site   | -Proxy http://127.0.0.1:8080 (rede do operador, sem credencial)'
    Write-C '  -NoBrowserHeaders       desliga os cabeçalhos de navegador (padrão: ligados, sem cookies)'
    Write-C '  -UserAgent "..."        troca o User-Agent de navegador padrão'
    Write-C '  -Database <arq>         base alternativa (formato XRAVM13)'
    Write-Host ''
    Write-C 'BASES EXTERNAS (download explícito, com hash e atribuição)' 'Green'
    Write-C '  -ImportDatabase <arq>  (importa e funde base externa)'
    Write-C '  -ImportFormat Auto|FormatA|FormatB|FormatC|FormatD'
    Write-C '  -ValidateDatabase       audita a base offline (exit 2 se houver erro)'
    Write-C '  -RepairDatabase         normaliza/deduplica/regenera manifesto, com backup'
    Write-C '  -UpdateDatabase FormatC -DatabaseUrl https://...  atualização explícita'
    Write-Host ''
    Write-C 'SAÍDA' 'Green'
    Write-C '  -OutputDir <pasta>      padrão: reports\<user>_<data-hora>'
    Write-C '  -Format All|Html|Json|Csv|Txt|Markdown|Ndjson|Graph'
    Write-C '  -Resume -OutputDir <pasta>  retoma pelo results.ndjson, sem repetir concluídos'
    Write-C '  -CompareTo <pasta|report.json>  gera diff.json/diff.md'
    Write-C '  -PrintAll  -NoColor  -Quiet  -OpenReport  -Version'
    Write-Host ''
    Write-C 'EXEMPLOS' 'Green'
    Write-C '  .\XRAVM13.ps1 -DryRun ravenastar'
    Write-C '  xravm13 ravenastar                          (consulta direta, sem perguntas)'
    Write-C '  xravm13 home                                (abre a pasta da ferramenta)'
    Write-C '  xravm13 del                                 (remove tudo, com confirmação)'
    Write-C "  xm13 ravenastar -Scan Fast                  ($fastCount sites, segundos)"
    Write-C "  xm13 ravenastar -Scan M13                   ($m13Count sites, cobertura total)"
    Write-C '  xravm13 ravenastar -Calibrate -DomainCheck'
    Write-C '  xravm13 ravenastar -Category dev,brasil -Top 60'
    Write-Host ''
}

<#
.SYNOPSIS
  ⧉ Write-Link — texto clicável no terminal (OSC 8), com queda para texto puro.
#>
function Write-Link {
    param([string]$Text, [string]$Uri, [string]$Color = 'Cyan')
    $enabled = $script:UseColor -and $script:Config.terminal.clickableLinks -and
        ($env:WT_SESSION -or $script:IsWsl -or $env:TERM_PROGRAM -in @('vscode', 'iTerm.app', 'WezTerm') -or $env:XRAVM13_LINKS -eq '1')
    if ($env:XRAVM13_LINKS -eq '0') { $enabled = $false }
    if (-not $enabled -or $Quiet) { Write-C $Text $Color; return }
    $esc = $script:Esc
    $codes = @{ Black = 30; DarkRed = 31; DarkGreen = 32; DarkYellow = 33; DarkBlue = 34; DarkMagenta = 35; DarkCyan = 36; Gray = 37; DarkGray = 90; Red = 91; Green = 92; Yellow = 93; Blue = 94; Magenta = 95; Cyan = 96; White = 97 }
    $code = $codes[$Color]; if (-not $code) { $code = 37 }
    Write-Host "$esc]8;;$Uri$esc\$esc[24;${code}m$Text$esc[24m$esc[0m$esc]8;;$esc\"
}

<#
.SYNOPSIS
  ◷ Format-Duration — Segundos em 45s, 2m05s ou 1h03m.
#>
function Format-Duration {
    param([double]$Seconds)
    $sec = [int]$Seconds
    if ($sec -lt 60) { return "${sec}s" }
    $m = [int][Math]::Floor($sec / 60); $rest = $sec % 60
    if ($m -lt 60) { return ('{0}m{1:00}s' -f $m, $rest) }
    $h = [int][Math]::Floor($m / 60)
    return ('{0}h{1:00}m' -f $h, ($m % 60))
}

<#
.SYNOPSIS
  ▦ New-ProgressState — Estado da barra de status em andamento.
#>

function Test-IsAndroidTermux {
    if ($null -ne $script:IsAndroidTermux) { return $script:IsAndroidTermux }
    $kernel = ''
    foreach ($procFile in @('/proc/sys/kernel/osrelease', '/proc/version')) {
        try { $kernel += (Get-Content -LiteralPath $procFile -Raw -ErrorAction Stop) } catch {}
    }
    $cols = 0
    try { $cols = [Console]::WindowWidth } catch {}
    $script:IsAndroidTermux = [bool](
        $env:TERMUX_VERSION -or ($env:PREFIX -like '*com.termux*') -or
        $env:ANDROID_ROOT -or $env:ANDROID_DATA -or
        (Test-Path -LiteralPath '/system/build.prop') -or
        (Test-Path -LiteralPath '/data/data/com.termux') -or
        ($kernel -match '(?i)android') -or
        ([Environment]::OSVersion.VersionString -match 'android') -or
        ($env:OS -ne 'Windows_NT' -and $cols -gt 0 -and $cols -lt 90))
    return $script:IsAndroidTermux
}

function New-ProgressState {
    param([int]$Total)
    $active = (-not $Quiet) -and $script:Config.terminal.progressBar -and
        (-not [Console]::IsOutputRedirected)
    if ($env:XRAVM13_PROGRESS -eq '1') { $active = -not $Quiet }
    if ($env:XRAVM13_PROGRESS -eq '0') { $active = $false }
    return [pscustomobject]@{
        Total = $Total; Done = 0; Found = 0; Frame = 0; LastWrite = $null
        Start = Get-Date; Active = [bool]$active; OnScreen = $false
    }
}

<#
.SYNOPSIS
  ▦ Write-ProgressBar — Barra [████░░░░] com %, achados, taxa e ETA.
#>
function Write-ProgressBar {
    param($State)
    if (-not $State.Active) { return }
    $elapsed = [Math]::Max(((Get-Date) - $State.Start).TotalSeconds, 0.000001)
    $rate = $State.Done / $elapsed
    $remaining = $State.Total - $State.Done
    $eta = if ($rate -gt 0 -and $remaining -gt 0) { Format-Duration ($remaining / $rate) } else { '—' }
    $pct = if ($State.Total) { 100.0 * $State.Done / $State.Total } else { 0.0 }
    $width = [int]$script:Config.terminal.progressBarWidth
    $filled = if ($State.Total) { [int][Math]::Floor($width * $State.Done / $State.Total) } else { 0 }
    $bar = (Get-Symbol 'ui' 'barFilled') * $filled + (Get-Symbol 'ui' 'barEmpty') * ($width - $filled)
    $frames = Get-Symbol 'actions' 'spinner'
    $spin = $frames[$State.Frame % $frames.Length]
    $State.Frame++
    $esc = $script:Esc
    if (Test-IsAndroidTermux) {
        # Termux/Android: linha curta que cabe na largura, sem flood por quebra.
        $now = Get-Date
        if ($State.LastWrite -and ($now - $State.LastWrite).TotalMilliseconds -lt 250 -and
            $State.Done -lt $State.Total) { return }
        $State.LastWrite = $now
        $cols = 40
        try { $cols = [Math]::Max(30, [Console]::WindowWidth - 1) } catch {}
        $compact = "  $spin $('{0:0}%' -f $pct) $($State.Done)/$($State.Total) $(Get-Symbol 'status' 'found')$($State.Found) ETA $eta"
        if ($compact.Length -gt $cols) { $compact = $compact.Substring(0, $cols) }
        [Console]::Write("`r$esc[K$esc[36m$compact$esc[0m")
        $State.OnScreen = $true
        return
    }
    $line = "`r$esc[K  $esc[36m$spin [$bar]$esc[0m " +
        "$esc[1m$('{0,5:0.0}' -f $pct)%$esc[0m  " +
        "$('{0,5}' -f $State.Done)/$($State.Total)  " +
        "$esc[32m$(Get-Symbol 'status' 'found') $($State.Found)$esc[0m  " +
        "$esc[90m$(Format-Duration $elapsed) · $('{0,5:0.0}' -f $rate)/s · ETA $eta$esc[0m"
    [Console]::Write($line)
    $State.OnScreen = $true
}

<#
.SYNOPSIS
  ▦ Clear-ProgressBar — Apaga a barra da tela antes de imprimir uma linha.
#>
function Clear-ProgressBar {
    param($State)
    if ($State.Active -and $State.OnScreen) {
        [Console]::Write("`r$script:Esc[K")
        $State.OnScreen = $false
    }
}

<#
.SYNOPSIS
  ▦ Start-LoadingSpinner — Spinner com tempo decorrido enquanto algo carrega.
#>
function Start-LoadingSpinner {
    param([string]$Label)
    if ($Quiet -or [Console]::IsOutputRedirected) { return $null }
    $state = [hashtable]::Synchronized(@{ Stop = $false })
    $rs = [runspacefactory]::CreateRunspace(); $rs.Open()
    $rs.SessionStateProxy.SetVariable('state', $state)
    $rs.SessionStateProxy.SetVariable('label', $Label)
    $rs.SessionStateProxy.SetVariable('termux', (Test-IsAndroidTermux))
    $ps = [powershell]::Create(); $ps.Runspace = $rs
    [void]$ps.AddScript({
        $frames = @('⠋','⠙','⠹','⠸','⠼','⠴','⠦','⠧','⠇','⠏')
        $start = Get-Date; $i = 0
        while (-not $state.Stop) {
            $s = ((Get-Date) - $start).TotalSeconds
            $text = "  $($frames[$i % 10]) $label · $('{0:0.0}' -f $s)s   "
            if ($termux) {
                $cols = 40
                try { $cols = [Math]::Max(30, [Console]::WindowWidth - 1) } catch {}
                if ($text.Length -gt $cols) { $text = $text.Substring(0, $cols) }
                [Console]::Write("`r`e[K$text")
            } else {
                [Console]::Write("`r$text")
            }
            $i++; Start-Sleep -Milliseconds $(if ($termux) { 300 } else { 120 })
        }
    })
    return @{ State = $state; PS = $ps; Runspace = $rs; Handle = $ps.BeginInvoke(); Label = $Label; Start = Get-Date }
}

<#
.SYNOPSIS
  ▦ Stop-LoadingSpinner — Para o spinner e confirma o tempo gasto.
#>
function Stop-LoadingSpinner {
    param($Spinner, [string]$Done)
    if (-not $Spinner) { return }
    $Spinner.State.Stop = $true
    try { $Spinner.PS.EndInvoke($Spinner.Handle) } catch {}
    $Spinner.PS.Dispose()
    if ($Spinner.Runspace) {
        try { $Spinner.Runspace.Close() } catch {}
        try { $Spinner.Runspace.Dispose() } catch {}
    }
    $s = ((Get-Date) - $Spinner.Start).TotalSeconds
    [Console]::Write("`r$(' ' * 60)`r")
    Write-C "  ✓ $Done · $('{0:0.0}' -f $s)s" 'DarkGreen'
}
