<#
.SYNOPSIS
  ♥ XRAVM13 — OSINT por username em fontes públicas, direto ao ponto.
  XRAVM13 - OSINT investigativa por username para Windows PowerShell.

.DESCRIPTION
  Ferramenta CLI nativa em PowerShell (5.1+ e 7+), sem Python e sem módulos
  externos. Verifica a existência pública de um username em uma base curada
  de sites, classifica o resultado com nível de confiança, extrai metadados
  públicos da página (título, descrição, canonical, imagem OG e handles
  vinculados) e gera relatórios TXT, CSV, JSON, Markdown e HTML, com log de
  auditoria e hashes SHA-256.

  USO PRETENDIDO (Agente M-13):
  - Somente investigação legítima, em fontes públicas, sem interação
    com os perfis consultados.
  - Informado o username, a consulta começa na hora e o registro da
    sessão fica gravado no relatório. Para casos formais, use
    -ScopeFile com escopo escrito e -StrictScope.
  - Conteúdo externo é dado, nunca instrução. Não há bypass de CAPTCHA,
    login, paywall ou proteção anti-bot; bloqueios são reportados como tal.
  - Um "match" prova apenas que existe uma página pública naquele endereço.
    Não prova que as contas pertencem a mesma pessoa. Corrobore antes de
    concluir identidade. Na dúvida, não faça.

.EXAMPLE
  .\XRAVM13.ps1 -DryRun ravenastar
  Mostra o plano de verificação sem enviar nenhuma requisição.

.EXAMPLE
  .\XRAVM13.ps1 -InitScope
  Cria scope.json a partir do modelo para preenchimento.

.EXAMPLE
  .\XRAVM13.ps1 ravenastar
  Consulta direta, sem perguntas, na base curada.

  .\XRAVM13.ps1 ravenastar -Base Tudo -Top 500 -Calibrate
  Base grande já incluída no pacote, com calibração dos achados.

.EXAMPLE
  .\XRAVM13.ps1 ravenastar,outro-usuario -Category dev,social -Top 80
  Limita por categoria e pelos 80 sites de maior rank.

.EXAMPLE
  .\XRAVM13.ps1 -ImportDatabase base.json
  Importa uma base externa, converte e funde na base única.

.NOTES
  Licença: MIT. As bases mantêm as licenças e atribuições dos projetos
  Configuração central: assets/config.json.
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
    [string[]]$Username,

    [string]$InputFile,
    [string]$ScopeFile,
    [ValidateSet('Curada', 'Tudo')]
    [string]$Base = 'Curada',
    [ValidateSet('', 'Rapido', 'Medio', 'Completo', 'Rápido', 'Médio', 'Fast', 'Medium', 'Full', 'Caçada', 'Cacada', 'M13', 'Basico', 'Básico')]
    [string]$Scan = '',
    [string]$Database,
    [string]$Purpose = 'Pesquisa OSINT em fontes públicas, solicitada pelo operador',
    [string]$AuthorizedBy,
    [switch]$StrictScope,
    [string[]]$Category,
    [string[]]$ExcludeCategory,
    [string[]]$Site,
    [string[]]$ExcludeSite,
    [int]$Top = 0,

    [switch]$Variants,
    [switch]$IncludeNsfw,
    [switch]$Calibrate,
    [switch]$Dorks,
    [switch]$NoDorks,
    [switch]$NoGui,
    [switch]$DomainCheck,
    [ValidateRange(0, 2)][int]$Recursive = 0,

    [ValidateRange(1, 32)][int]$Concurrency = 16,
    [ValidateRange(1, 30)][double]$RatePerSecond = 10,
    [ValidateRange(2, 60)][int]$TimeoutSeconds = 10,
    [string]$Proxy,
    [string]$UserAgent = 'XRAVM13/1.2 (OSINT; PowerShell)',
    [switch]$BrowserHeaders,

    [string]$OutputDir,
    [ValidateSet('All', 'Html', 'Json', 'Csv', 'Txt', 'Markdown')]
    [string[]]$Format = @('All'),
    [switch]$PrintAll,
    [switch]$NoColor,
    [switch]$Quiet,
    [switch]$NonInteractive,
    [switch]$OpenReport,

    [switch]$DryRun,
    [switch]$SelfTest,
    [switch]$ListSites,
    [switch]$ListCategories,
    [switch]$InitScope,
    [ValidateSet('', 'FormatA', 'FormatB', 'FormatC', 'FormatD')]
    [string]$UpdateDatabase = '',
    [string]$ImportDatabase,
    [ValidateSet('Auto', 'FormatA', 'FormatB', 'FormatC', 'FormatD', 'XRAVM13', 'XRastro')]
    [string]$ImportFormat = 'Auto',
    [switch]$NoBootstrap,
    [switch]$BootstrapOnly,
    [switch]$Doctor,
    [switch]$Help,
    [switch]$Version
)


$script:ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $script:ScriptDir) { $script:ScriptDir = (Get-Location).Path }
$script:AssetsDir = Join-Path $script:ScriptDir 'assets'
$script:DatabasesDir = Join-Path $script:AssetsDir 'databases'
$script:Config = Get-Content -LiteralPath (Join-Path $script:AssetsDir 'config.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$script:Symbols = Get-Content -LiteralPath (Join-Path $script:AssetsDir 'symbols.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$script:ToolName = $script:Config.name
$script:ToolVersion = $script:Config.version
$script:UseColor = (-not $NoColor) -and (-not $env:NO_COLOR)
$script:Esc = [char]27
if (-not $PSBoundParameters.ContainsKey('Concurrency')) { $Concurrency = [int]$script:Config.defaults.concurrency }
if (-not $PSBoundParameters.ContainsKey('RatePerSecond')) { $RatePerSecond = [double]$script:Config.defaults.ratePerSecond }
if (-not $PSBoundParameters.ContainsKey('TimeoutSeconds')) { $TimeoutSeconds = [int]$script:Config.defaults.timeoutSeconds }
if (-not $PSBoundParameters.ContainsKey('UserAgent')) { $UserAgent = $script:Config.defaults.userAgent }
try {
    $script:Utf8 = [Text.UTF8Encoding]::new($false)
    [Console]::OutputEncoding = $script:Utf8
    [Console]::InputEncoding = $script:Utf8
    $OutputEncoding = $script:Utf8
} catch {}
try {
    [Net.ServicePointManager]::SecurityProtocol = `
        [Net.SecurityProtocolType]::Tls12 -bor [Net.SecurityProtocolType]::Tls13
} catch {
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}
}
try { Add-Type -AssemblyName System.Net.Http -ErrorAction SilentlyContinue } catch {}
foreach ($module in @('console', 'core', 'database', 'worker', 'scope', 'checks', 'templates', 'reports', 'gui', 'diagnostics')) {
    . (Join-Path $script:ScriptDir "src\$module.ps1")
}

try {
    if ($Username -and $Username.Count -eq 1 -and $Username[0] -in @('home', 'pasta', 'open')) {
        $homeDir = $script:ScriptDir
        Write-C "  ⌂ $homeDir" 'Green'
        if ($env:OS -eq 'Windows_NT') { Start-Process 'explorer.exe' -ArgumentList "`"$homeDir`"" }
        elseif (Get-Command 'xdg-open' -ErrorAction SilentlyContinue) { Start-Process 'xdg-open' -ArgumentList "`"$homeDir`"" }
        return
    }
    if ($Username -and $Username.Count -ge 1 -and $Username[0] -eq 'install') {
        $target = if ($Username.Count -ge 2) { $Username[1].ToLowerInvariant() } else { '' }
        $onWindows = ($env:OS -eq 'Windows_NT')
        if (-not $target) { $target = if ($onWindows) { 'windows' } else { 'linux' } }
        if ($target -eq 'windows') {
            if (-not $onWindows) { Write-C '  ✖ install windows só roda no Windows. Neste sistema: xravm13 install linux' 'Red'; return }
            & (Join-Path $script:ScriptDir 'install.cmd')
        } elseif ($target -eq 'linux') {
            if ($onWindows) { Write-C '  ✖ install linux só roda no Linux. Neste sistema: xravm13 install windows' 'Red'; return }
            & bash (Join-Path $script:ScriptDir 'install.sh')
        } else {
            Write-C '  Uso: xravm13 install linux | xravm13 install windows' 'Yellow'
        }
        return
    }
    if ($Username -and $Username.Count -eq 1 -and $Username[0] -in @('del', 'uninstall', 'remove')) {
        if ($env:OS -eq 'Windows_NT') {
            & (Join-Path $script:ScriptDir 'scripts\uninstall.ps1') -RemoveAll
        } else {
            & bash (Join-Path $script:ScriptDir 'uninstall.sh')
        }
        return
    }
    if ($Version) { Write-Host "$script:ToolName $script:ToolVersion"; return }
    if ($Help) { Show-Help; return }
    if ($SelfTest) { Invoke-SelfTest; return }
    if ($Doctor -or $BootstrapOnly) {
        Show-Banner
        $ok = Invoke-Bootstrap -Detailed
        if (-not $ok) { exit 1 }
        return
    }
    try { $host.UI.RawUI.WindowTitle = '⌕ XRAVM13' } catch { }
    if (-not $NoBootstrap -and $env:XRAVM13_VIA -ne 'script') { [void](Invoke-Bootstrap) }

    if ($InitScope) {
        Show-Banner
        $target = if ($ScopeFile) { $ScopeFile } else { Join-Path (Get-Location).Path 'scope.json' }
        if (Test-Path -LiteralPath $target) {
            Write-C "  Já existe: $target (nada foi sobrescrito)" 'Yellow'; return
        }
        [void](New-ScopeTemplate $target)
        Write-C "  Modelo criado: $target" 'Green'
        Write-C '  Preencha finalidade, autorização, responsável, validade e usernames.' 'DarkGray'
        return
    }

    if ($UpdateDatabase) {
        Show-Banner
        $src = $script:Config.databaseSources.$UpdateDatabase
        $dataDir = $script:DatabasesDir
        if (-not (Test-Path -LiteralPath $dataDir)) { New-Item -ItemType Directory -Path $dataDir -Force | Out-Null }
        $rawPath = Join-Path ([IO.Path]::GetTempPath()) "xravm13-$($UpdateDatabase.ToLowerInvariant()).raw.json"
        Write-C "  Baixando base $($UpdateDatabase): $($src.url)" 'Cyan'
        Write-C "  $($src.note)" 'DarkGray'
        Invoke-WebRequest -Uri $src.url -OutFile $rawPath -UseBasicParsing -TimeoutSec 120
        $rawHash = (Get-FileHash -LiteralPath $rawPath -Algorithm SHA256).Hash.ToLowerInvariant()
        $db = Read-DatabaseFile $rawPath $UpdateDatabase
        $outPath = Merge-IntoUnifiedDatabase $db.Sites $UpdateDatabase.ToLowerInvariant() $src.url $rawHash
        Remove-Item -LiteralPath $rawPath -Force -ErrorAction SilentlyContinue
        Write-C "  $($db.Sites.Count) sites fundidos na base única -> $outPath" 'Green'
        Write-C "  SHA-256 do arquivo original: $rawHash" 'DarkGray'
        return
    }

    if ($ImportDatabase) {
        Show-Banner
        $db = Read-DatabaseFile $ImportDatabase $ImportFormat
        $dataDir = $script:DatabasesDir
        $baseName = [IO.Path]::GetFileNameWithoutExtension($ImportDatabase).ToLowerInvariant()
        $outPath = Merge-IntoUnifiedDatabase $db.Sites $baseName $ImportDatabase $db.Sha256
        Write-C "  Formato detectado: $($db.Format) | $($db.Sites.Count) sites fundidos na base única -> $outPath" 'Green'
        return
    }

    $names = @()
    if ($Username) {
        $names += @($Username -join ',' -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    }
    if ($InputFile) {
        if (-not (Test-Path -LiteralPath $InputFile)) { throw "Arquivo de usernames não encontrado: $InputFile" }
        $names += @(Get-Content -LiteralPath $InputFile -Encoding UTF8 |
            ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith('#') })
    }
    $names = @($names | Sort-Object -Unique)

    if ($names.Count -eq 0) {
        if ($NonInteractive) { Show-Help; throw 'Nenhum username informado.' }
        Show-Banner
        Write-C '  Informe o username e a consulta começa na hora.' 'Green'
        Write-C '  Exemplos: ravenastar   |   ravenastar,outro-usuario' 'DarkGray'
        Write-C '  Sem rede: -DryRun <username> | -SelfTest | -ListSites | -Help' 'DarkGray'
        Write-Host ''
        $typed = Read-Host '  Username'
        if (-not $typed) { return }
        $names = @($typed -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    } else {
        Show-Banner
    }

    if (-not $Scan -and -not $PSBoundParameters.ContainsKey('Base') -and -not $Database -and -not $NonInteractive -and -not [Console]::IsInputRedirected) {
        Write-Host ''
        Write-C '  ⌕ Escolha o modo de busca' 'Green'
        Write-C '  ────────────────────────────────────────────' 'DarkGreen'
        Write-C '    ↯ 1 · Fast    ' 'Yellow' -NoNewline; Write-C '· 113 sites · segundos' 'DarkGray'
        Write-C '    ◉ 2 · Caçada  ' 'Green' -NoNewline; Write-C '· 1.406 sites · poucos minutos ' 'DarkGray' -NoNewline; Write-C '★ padrão' 'Yellow'
        Write-C '    ▦ 3 · M13     ' 'Cyan' -NoNewline; Write-C '· 29.996 sites · cobertura total' 'DarkGray'
        Write-C '  ────────────────────────────────────────────' 'DarkGreen'
        Write-C '  ▸ Modo [2]: ' 'Green' -NoNewline
        $mode = Read-Host
        $Scan = switch -Regex ("$mode".Trim()) {
            '^(1|fast|rapido|rápido|basico|básico)$' { 'Rapido' }
            '^(3|m13|completo)$' { 'Completo' }
            default { 'Medio' }
        }
        if (-not $IncludeNsfw) {
            Write-C '  ⚠ Incluir sites NSFW (adultos)? ' 'Yellow' -NoNewline
            Write-C '[s/N]: ' 'DarkGray' -NoNewline
            $nsfw = Read-Host
            if ("$nsfw".Trim() -match '^(s|sim|y|yes)$') { $IncludeNsfw = $true }
        }
    }
    $scanLevel = switch -Regex ($Scan) {
        '^(Rapido|Rápido|Fast|Basico|Básico)$' { 'Rapido' }
        '^(Completo|Full|M13)$' { 'Completo' }
        default { 'Medio' }
    }
    if (-not $Scan -and -not $PSBoundParameters.ContainsKey('Base') -and -not $Database) {
        $scanLevel = $script:Config.scan.default
    }
    $script:ScanLabel = $script:Config.scan.levels.$scanLevel.label
    $loading = Start-LoadingSpinner 'carregando a base de sites'
    if ($Database) {
        $db = Read-DatabaseFile $Database 'Auto'
        $script:ScanLabel = 'Personalizado'
    } elseif ($PSBoundParameters.ContainsKey('Base')) {
        if ($Base -eq 'Tudo') {
            $db = Read-UnifiedDatabase @() 'Tudo (base única xravm13.json)'
        } else {
            $db = Read-UnifiedDatabase @('xravm13') "Base $Base (xravm13.json)"
        }
        $script:ScanLabel = "Base $Base"
    } else {
        $level = $script:Config.scan.levels.$scanLevel
        $db = Read-UnifiedDatabase @($level.sources) "Scan $($level.label): $($level.description)"
    }

    $realCount = if ($IncludeNsfw) { $db.Sites.Count } else { @($db.Sites | Where-Object { -not $_.nsfw }).Count }
    Stop-LoadingSpinner $loading "base pronta · $realCount sites"
    if ($ListCategories) {
        Show-Banner
        $db.Sites | Group-Object category | Sort-Object Count -Descending | ForEach-Object {
            Write-C ("  {0,-18} {1,5} sites" -f $_.Name, $_.Count) 'Cyan'
        }
        Write-C "  Total: $($db.Sites.Count) sites ($($db.Format), $($db.Path))" 'DarkGray'
        return
    }

    $scope = $null
    if ($ScopeFile) {
        try { $scope = Read-Scope $ScopeFile }
        catch {
            if ($DryRun -or $ListSites) {
                Write-C "  Aviso: escopo ignorado neste modo sem rede ($($_.Exception.Message))" 'Yellow'
            } else { throw }
        }
    }

    if ($ListSites) {
        Show-Banner
        $listed = Select-Sites $db.Sites $scope
        foreach ($s in $listed) {
            $flag = if ($s.nsfw) { ' [NSFW]' } else { '' }
            Write-C ("  {0,5}  {1,-24} {2,-14} {3}{4}" -f $s.rank, $s.name, $s.category, $s.check, $flag) 'Gray'
        }
        Write-C "  $($listed.Count) de $($db.Sites.Count) sites após filtros." 'DarkGray'
        return
    }

    foreach ($n in $names) {
        if ($n -notmatch '^[A-Za-z0-9][A-Za-z0-9\._\-]{0,63}$') {
            throw "Username inválido ou não suportado: '$n' (use letras, números, ponto, hífen e underscore)"
        }
    }

    $searchNames = @($names)
    if ($Variants) {
        foreach ($n in $names) { $searchNames += Get-UsernameVariants $n }
        $searchNames = @($searchNames | Sort-Object -Unique)
    }

    $sites = Select-Sites $db.Sites $scope
    if ($sites.Count -eq 0) { throw 'Nenhum site após os filtros/escopo. Ajuste -Category/-Site ou o escopo.' }

    if ($DryRun) {
        Write-C '  DRY-RUN: nenhuma requisição será enviada.' 'Yellow'
        Write-C "  Usernames: $($searchNames -join ', ')"
        Write-C "  Base: $($db.Format) com $($db.Sites.Count) sites; selecionados: $($sites.Count)"
        Write-C "  Requisições planejadas: $($searchNames.Count * $sites.Count) (teto $($RatePerSecond)/s, concorrência $Concurrency)"
        Write-Host ''
        foreach ($n in $searchNames) {
            Write-C "  == $n ==" 'Green'
            foreach ($s in $sites) {
                $url = $s.url.Replace('{username}', [Uri]::EscapeDataString($n))
                Write-C ("    {0,-24} {1,-14} {2}" -f $s.name, $s.category, $url) 'DarkGray'
            }
        }
        if ($Dorks) {
            Write-Host ''; Write-C '  Dorks:' 'Green'
            foreach ($n in $names) {
                foreach ($d in (Get-Dorks $n)) { Write-C "    [$($d.engine)] $($d.url)" 'DarkGray' }
            }
        }
        return
    }

    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $outDir = if ($OutputDir) { $OutputDir } else {
        Join-Path (Join-Path $script:ScriptDir 'reports') `
            "$(ConvertTo-SafeName $names[0])_$stamp"
    }
    if (-not $scope) {
        if ($StrictScope) {
            throw 'Modo estrito (-StrictScope) exige -ScopeFile com escopo escrito. Crie o modelo com -InitScope.'
        }
        $scope = New-AutoScope $searchNames $outDir
        $sites = Select-Sites $db.Sites $scope
    }
    foreach ($n in $searchNames) {
        if (-not (Test-ScopeAllowsUsername $scope $n)) {
            throw "Username '$n' fora do escopo autorizado ($($scope._path)). Nada foi executado."
        }
    }
    if ($IncludeNsfw -and $ScopeFile -and -not [bool](Get-Prop $scope 'includeNsfw' $false)) {
        Write-C '  Aviso: -IncludeNsfw ignorado; o arquivo de escopo não autoriza NSFW.' 'Yellow'
    }
    $effConcurrency = [Math]::Min($Concurrency, [int](Get-Prop $scope 'maxConcurrency' $Concurrency))
    $effRate = [Math]::Min($RatePerSecond, [double](Get-Prop $scope 'maxRatePerSecond' $RatePerSecond))
    if ($effConcurrency -lt 1) { $effConcurrency = 1 }
    if ($effRate -lt 1) { $effRate = 1 }

    Write-C "  Caso: $(Get-Prop $scope 'caseId' 'sem-id') | Finalidade: $($scope.purpose)" 'Cyan'
    Write-C "  Scan: $script:ScanLabel | Usernames: $($searchNames -join ', ') | Sites: $($sites.Count) | Requisições: $($searchNames.Count * $sites.Count)" 'Cyan'
    Write-C "  Teto: $effRate req/s | Concorrência: $effConcurrency | Timeout: ${TimeoutSeconds}s" 'DarkGray'
    Write-Host ''

    $allResults = @(Invoke-Checks $searchNames $sites $effConcurrency $effRate)

    $sitesByName = @{}
    foreach ($s in $sites) { $sitesByName[$s.name] = $s }
    if ($Calibrate) { $allResults = @(Invoke-Calibration $allResults $sitesByName) }

    if ($Recursive -gt 0) {
        if (-not (Test-ScopeAllowsUsername $scope '*')) {
            Write-C '  Recursao ignorada: o escopo não autoriza usernames derivados (allowedUsernames sem "*").' 'Yellow'
        } else {
            $seen = @($searchNames)
            for ($depth = 1; $depth -le $Recursive; $depth++) {
                $pivots = @($allResults | Where-Object { $_.status -in @('Found', 'Possible') } |
                    ForEach-Object { @($_.linkedHandles) } |
                    Where-Object { $seen -notcontains $_ -and $_ -match '^[A-Za-z0-9][A-Za-z0-9\._\-]{0,63}$' } |
                    Sort-Object -Unique | Select-Object -First 5)
                if ($pivots.Count -eq 0) { break }
                Write-C "  Recursao nível $depth`: $($pivots -join ', ')" 'Cyan'
                $seen += $pivots
                $extra = @(Invoke-Checks $pivots $sites $effConcurrency $effRate)
                if ($Calibrate) { $extra = @(Invoke-Calibration $extra $sitesByName) }
                $allResults += $extra
            }
        }
    }

    $dorkList = @()
    if (-not $NoDorks) { foreach ($n in $names) { $dorkList += Get-Dorks $n } }
    $domainList = @()
    if ($DomainCheck) {
        Write-Host ''; Write-C '  Domínios (RDAP):' 'Cyan'
        foreach ($n in $names) { $domainList += Invoke-DomainCheck $n }
    }

    $groups = $allResults | Group-Object status
    $countOf = { param($n) $g = $groups | Where-Object { $_.Name -eq $n }; if ($g) { $g.Count } else { 0 } }
    $meta = [ordered]@{
        tool = "$script:ToolName $script:ToolVersion"
        generatedAt = (Get-Date).ToString('o')
        timezone = [TimeZoneInfo]::Local.Id
        caseId = [string](Get-Prop $scope 'caseId' '')
        purpose = [string]$scope.purpose
        authorizedBy = [string]$scope.authorizedBy
        usernames = $searchNames
        sitesChecked = $sites.Count
        database = $db.Path; databaseFormat = $db.Format; databaseSha256 = $db.Sha256
        scopeSha256 = $scope._sha256
        parameters = [ordered]@{
            scan = $script:ScanLabel; concurrency = $effConcurrency; ratePerSecond = $effRate
            timeoutSeconds = $TimeoutSeconds; calibrate = [bool]$Calibrate
            variants = [bool]$Variants; includeNsfw = [bool]$IncludeNsfw
            recursive = $Recursive; proxyUsed = [bool]$Proxy
        }
        counts = [ordered]@{
            Found = (& $countOf 'Found'); Possible = (& $countOf 'Possible')
            Blocked = (& $countOf 'Blocked'); Inconclusive = (& $countOf 'Inconclusive')
            NotFound = (& $countOf 'NotFound') + (& $countOf 'PossibleNotFound')
            Error = (& $countOf 'Error'); Invalid = (& $countOf 'Invalid')
            Total = $allResults.Count
        }
        disclaimer = 'Match não prova identidade. Resultado público, sujeito a falso positivo/negativo e a mudanças nos sites.'
    }
    $written = Write-Reports $allResults $meta $outDir $dorkList $domainList
    $guiPath = New-ReportGui $allResults $meta $outDir $written
    if ($guiPath) { $written = @($written) + @($guiPath) }
    Show-Summary $allResults $outDir
    if (-not $NoGui) { Open-ReportGui $guiPath }
    $ordered = @($written | Sort-Object { if ($_ -like '*report.html') { 0 } else { 1 } })
    foreach ($f in $ordered) {
        $uri = 'file:///' + ($f -replace '\\', '/')
        Write-Link "    $(Get-Symbol 'ui' 'report') $f" $uri 'DarkGray'
    }
    if ($OpenReport) {
        $htmlReport = Join-Path $outDir 'report.html'
        if (Test-Path -LiteralPath $htmlReport) { Start-Process $htmlReport }
    }
} catch {
    Write-Host ''
    Write-C "  $(Get-Symbol 'status' 'error') ERRO: $($_.Exception.Message)" 'Red'
    if ($env:XRAVM13_DEBUG) { Write-Host $_.ScriptStackTrace }
    exit 1
}
