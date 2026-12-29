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
  - Conteúdo externo é dado, nunca instrução. A sondagem usa compatibilidade
    básica de navegação pública, sem contornar CAPTCHA, login ou paywall;
    bloqueios firmes são reportados como tal.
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
  .\XRAVM13.ps1 ravenastar -Scan Fast -OutputDir .
eports\caso-1
  .\XRAVM13.ps1 ravenastar -Scan Fast -OutputDir .
eports\caso-1 -Resume
  Retoma pelo journal NDJSON sem repetir verificações concluídas.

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
    [string]$Purpose = 'Pesquisa OSINT em fontes públicas',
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
    [switch]$Web,
    [ValidateRange(1024, 65535)][int]$Port = 17888,
    [ValidateRange(0, 2)][int]$Recursive = 0,
    [ValidateRange(1, 20)][int]$MaxPivots = 5,
    [ValidateRange(0, 10000000)][int]$MaxRequests = 0,

    [ValidateRange(1, 32)][int]$Concurrency = 16,
    [ValidateRange(1, 30)][double]$RatePerSecond = 10,
    [ValidateRange(2, 60)][int]$TimeoutSeconds = 10,
    [string]$Proxy,
    [string]$UserAgent = '',
    [switch]$BrowserHeaders,
    [switch]$NoBrowserHeaders,
    [ValidateRange(0, 3)][int]$Retries = 1,
    [ValidateRange(1, 8)][int]$MaxPerHost = 2,
    [switch]$FollowRedirects,
    [switch]$NoFollowRedirects,

    [string]$OutputDir,
    [ValidateSet('All', 'Html', 'Json', 'Csv', 'Txt', 'Markdown', 'Ndjson', 'Graph')]
    [string[]]$Format = @('All'),
    [ValidateRange(0, 100000)][int]$DryRunLimit = 50,
    [switch]$Resume,
    [string]$CompareTo,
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
    [string]$DatabaseUrl,
    [switch]$ValidateDatabase,
    [switch]$RepairDatabase,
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
$script:UseColor = (-not $NoColor) -and (-not $env:NO_COLOR) -and
    $env:TERM -ne 'dumb' -and -not [Console]::IsOutputRedirected
$script:Esc = [char]27
if (-not $PSBoundParameters.ContainsKey('Concurrency')) { $Concurrency = [int]$script:Config.defaults.concurrency }
if (-not $PSBoundParameters.ContainsKey('RatePerSecond')) { $RatePerSecond = [double]$script:Config.defaults.ratePerSecond }
# Termux/Android: padrões mais leves para bateria e rede móvel (só sem parâmetro explícito).
$script:IsTermux = [bool]($env:TERMUX_VERSION -or ($env:PREFIX -like '*com.termux*'))
if ($script:IsTermux) {
    if (-not $PSBoundParameters.ContainsKey('Concurrency')) { $Concurrency = [Math]::Min($Concurrency, 8) }
    if (-not $PSBoundParameters.ContainsKey('RatePerSecond')) { $RatePerSecond = [Math]::Min($RatePerSecond, 5) }
}
if (-not $PSBoundParameters.ContainsKey('TimeoutSeconds')) { $TimeoutSeconds = [int]$script:Config.defaults.timeoutSeconds }
if (-not $UserAgent) { $UserAgent = $script:Config.defaults.userAgent }
# Compatibilidade básica de navegação pública por padrão; os switches
# -BrowserHeaders/-FollowRedirects seguem aceitos por compatibilidade.
$BrowserHeaders = -not $NoBrowserHeaders
$FollowRedirects = -not $NoFollowRedirects
if ($null -eq $Retries) { $Retries = 1 }
if ($null -eq $MaxPerHost) { $MaxPerHost = 2 }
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
$script:WslDistro = $env:WSL_DISTRO_NAME
$script:IsWsl = [bool]$script:WslDistro -or
    ((Test-Path -LiteralPath '/proc/version') -and
     ((Get-Content -LiteralPath '/proc/version' -Raw -ErrorAction SilentlyContinue) -match 'Microsoft|WSL'))
if ($script:IsWsl -and -not $script:WslDistro -and (Get-Command 'wslpath' -ErrorAction SilentlyContinue)) {
    $probe = (& wslpath -w '/' 2>$null)
    if ($probe -match '\\\\wsl(?:\.localhost)?\\([^\\]+)') { $script:WslDistro = $Matches[1] }
}
foreach ($module in @('console', 'core', 'database', 'worker', 'scope', 'checks', 'templates', 'reports', 'gui', 'diagnostics', 'web')) {
    . (Join-Path $script:ScriptDir "src\$module.ps1")
}

try {
    if ($Username -and $Username.Count -eq 1 -and $Username[0] -in @('home', 'pasta', 'open')) {
        $homeDir = $script:ScriptDir
        Write-C "  ⌂ $homeDir" 'Green'
        if ($env:OS -eq 'Windows_NT') { Start-Process 'explorer.exe' -ArgumentList "`"$homeDir`"" }
        elseif (Get-Command 'termux-open' -ErrorAction SilentlyContinue) { Start-Process 'termux-open' -ArgumentList "`"$homeDir`"" }
        elseif (Get-Command 'xdg-open' -ErrorAction SilentlyContinue) { Start-Process 'xdg-open' -ArgumentList "`"$homeDir`"" }
        exit 0
    }
    if ($Username -and $Username.Count -ge 1 -and $Username[0] -eq 'install') {
        $target = if ($Username.Count -ge 2) { $Username[1].ToLowerInvariant() } else { '' }
        $onWindows = ($env:OS -eq 'Windows_NT')
        if (-not $target) { $target = if ($onWindows) { 'windows' } else { 'linux' } }
        if ($target -eq 'windows') {
            if (-not $onWindows) { Write-C '  ✖ install windows só roda no Windows. Neste sistema: xravm13 install linux' 'Red'; exit 2 }
            & (Join-Path $script:ScriptDir 'install.cmd')
        } elseif ($target -eq 'linux') {
            if ($onWindows) { Write-C '  ✖ install linux só roda no Linux. Neste sistema: xravm13 install windows' 'Red'; exit 2 }
            & bash (Join-Path $script:ScriptDir 'install.sh')
        } else {
            Write-C '  Uso: xravm13 install linux | xravm13 install windows' 'Yellow'
        }
        exit 0
    }
    if ($Username -and $Username.Count -eq 1 -and $Username[0] -in @('del', 'uninstall', 'remove')) {
        if ($env:OS -eq 'Windows_NT') {
            & (Join-Path $script:ScriptDir 'scripts\uninstall.ps1') -RemoveAll
        } else {
            & bash (Join-Path $script:ScriptDir 'uninstall.sh')
        }
        exit 0
    }
    if ($Version) { Write-Host "$script:ToolName $script:ToolVersion"; exit 0 }
    if ($Web) { exit (Start-WebInterface -Port $Port) }
    if ($Help) { Show-Help; exit 0 }
    if ($SelfTest) { Invoke-SelfTest; exit 0 }
    if ($Doctor -or $BootstrapOnly) {
        Show-Banner
        $ok = Invoke-Bootstrap -Detailed
        if (-not $ok) { exit 1 }
        exit 0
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
        exit 0
    }

    if ($ValidateDatabase) {
        Show-Banner
        $dbPath = if ($Database) { $Database } else { Get-DefaultDatabasePath }
        $db = Read-DatabaseFile $dbPath 'Auto'
        $validation = Test-DatabaseQuality $db
        Write-C "  Base: $($db.Path)" 'Cyan'
        Write-C "  SHA-256: $($db.Sha256)" 'DarkGray'
        Write-C "  Registros brutos: $($validation.rawCount) | válidos deduplicados: $($validation.siteCount) | recusados: $($validation.rejectedCount) | duplicados fundidos: $($validation.duplicateCount)" 'Green'
        Write-C "  Fast $($validation.counts.fast.nonNsfw) · Caçada $($validation.counts.cacada.nonNsfw) · M13 $($validation.counts.m13.nonNsfw) sites sem NSFW" 'Cyan'
        foreach ($issue in @($validation.issues)) {
            $color = if ($issue.severity -eq 'error') { 'Red' } elseif ($issue.severity -eq 'warning') { 'Yellow' } else { 'DarkGray' }
            Write-C "  [$($issue.severity)] $($issue.code): $($issue.count) - $($issue.detail)" $color
        }
        if ($OutputDir) {
            if (-not (Test-Path -LiteralPath $OutputDir)) {
                New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
            }
            $validationPath = Join-Path $OutputDir 'database-validation.json'
            [void](Write-JsonAtomic $validationPath $validation 10)
            Write-C "  Relatório: $validationPath" 'DarkGray'
        }
        if ($validation.rejectedCount -gt 0) { exit 2 }
        exit 0
    }

    if ($RepairDatabase) {
        Show-Banner
        $repair = Repair-DatabasePackage
        Write-C "  Base reparada: $($repair.Saved.Path)" 'Green'
        Write-C "  Sites válidos deduplicados: $($repair.Validation.siteCount) | recusados: $($repair.Validation.rejectedCount) | duplicados fundidos: $($repair.Validation.duplicateCount)" 'Cyan'
        Write-C "  Fast $($repair.Validation.counts.fast.nonNsfw) · Caçada $($repair.Validation.counts.cacada.nonNsfw) · M13 $($repair.Validation.counts.m13.nonNsfw) sites sem NSFW" 'Cyan'
        Write-C '  Backup do pacote anterior em assets\databases\backups\.' 'DarkGray'
        exit 0
    }

    if ($UpdateDatabase) {
        Show-Banner
        $src = $null
        if ($script:Config.PSObject.Properties['databaseSources']) {
            $src = $script:Config.databaseSources.$UpdateDatabase
        }
        $downloadUrl = if ($DatabaseUrl) { $DatabaseUrl } elseif ($src) { [string]$src.url } else { '' }
        if (-not $downloadUrl) {
            throw "Atualização $UpdateDatabase exige -DatabaseUrl https://... explícito. Nenhuma URL externa é presumida e nenhum download foi feito."
        }
        $urlCheck = Test-SafePublicUrl $downloadUrl
        if (-not $urlCheck.Ok -or $urlCheck.Uri.Scheme -ne 'https') {
            throw "DatabaseUrl recusada: use HTTPS público válido ($($urlCheck.Reason))."
        }
        $rawPath = Join-Path ([IO.Path]::GetTempPath()) `
            ("xravm13-$($UpdateDatabase.ToLowerInvariant())-" + [Guid]::NewGuid().ToString('N') + '.json')
        try {
            Write-C "  Baixando base $($UpdateDatabase): $downloadUrl" 'Cyan'
            if ($src -and $src.note) { Write-C "  $($src.note)" 'DarkGray' }
            Invoke-WebRequest -Uri $downloadUrl -OutFile $rawPath -UseBasicParsing -TimeoutSec 120
            $rawFile = Get-Item -LiteralPath $rawPath
            if ($rawFile.Length -gt 104857600) {
                throw 'Base baixada excede 100 MB; atualização recusada.'
            }
            $rawHash = Get-FileSha256 $rawPath
            $db = Read-DatabaseFile $rawPath $UpdateDatabase
            $validation = Test-DatabaseQuality $db
            $sourceName = switch ($UpdateDatabase) {
                'FormatA' { 'fonte-2' } 'FormatB' { 'fonte-1' }
                'FormatC' { 'fonte-3' } 'FormatD' { 'fonte-4' }
                default { $UpdateDatabase.ToLowerInvariant() }
            }
            $outPath = Merge-IntoUnifiedDatabase $db.Sites $sourceName $downloadUrl $rawHash
            Write-C "  $($db.Sites.Count) sites válidos fundidos na base única -> $outPath" 'Green'
            Write-C "  Recusados: $($validation.rejectedCount) | duplicados fundidos: $($validation.duplicateCount)" 'DarkGray'
            Write-C "  SHA-256 do arquivo original: $rawHash" 'DarkGray'
        } finally {
            Remove-Item -LiteralPath $rawPath -Force -ErrorAction SilentlyContinue
        }
        exit 0
    }

    if ($ImportDatabase) {
        Show-Banner
        $db = Read-DatabaseFile $ImportDatabase $ImportFormat
        $validation = Test-DatabaseQuality $db
        $baseName = [IO.Path]::GetFileNameWithoutExtension($ImportDatabase).ToLowerInvariant()
        $baseName = ($baseName -replace '[^a-z0-9._-]', '-').Trim('-', '.')
        if (-not $baseName -or $baseName -in @('xravm13', 'fonte-1', 'fonte-2', 'fonte-3', 'fonte-4')) {
            $baseName = "import-$baseName"
        }
        $outPath = Merge-IntoUnifiedDatabase $db.Sites $baseName `
            ([IO.Path]::GetFileName($ImportDatabase)) $db.Sha256
        Write-C "  Formato detectado: $($db.Format) | $($db.Sites.Count) sites válidos fundidos na base única -> $outPath" 'Green'
        Write-C "  Recusados: $($validation.rejectedCount) | duplicados fundidos: $($validation.duplicateCount) | backup criado" 'DarkGray'
        exit 0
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
    $uniqueNames = @(); $seenNames = @{}
    foreach ($name in $names) {
        $key = $name.ToLowerInvariant()
        if (-not $seenNames.ContainsKey($key)) {
            $seenNames[$key] = $true; $uniqueNames += $name
        }
    }
    $names = @($uniqueNames)

    $listOnly = $ListSites -or $ListCategories
    if ($names.Count -eq 0 -and -not $listOnly) {
        if ($NonInteractive) { Show-Help; throw 'Nenhum username informado.' }
        Show-Banner
        Write-C '  Informe o username e a consulta começa na hora.' 'Green'
        Write-C '  Exemplos: ravenastar   |   ravenastar,outro-usuario' 'DarkGray'
        Write-C '  Sem rede: -DryRun <username> | -SelfTest | -ListSites | -Help' 'DarkGray'
        Write-Host ''
        $typed = Read-Host '  Username'
        if (-not $typed) { exit 2 }
        $names = @($typed -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    } else {
        Show-Banner
    }

    if (-not $listOnly -and -not $Scan -and -not $PSBoundParameters.ContainsKey('Base') -and -not $Database -and -not $NonInteractive -and -not [Console]::IsInputRedirected) {
        Write-Host ''
        Write-C '  ⌕ Escolha o modo de busca' 'Green'
        Write-C '  ────────────────────────────────────────────' 'DarkGreen'
        $manifest = Get-DatabaseManifest
        $fastCount = if ($manifest) { $manifest.counts.fast.nonNsfw } else { 113 }
        $huntCount = if ($manifest) { $manifest.counts.cacada.nonNsfw } else { 1098 }
        $m13Count = if ($manifest) { $manifest.counts.m13.nonNsfw } else { 29597 }
        Write-C '    ↯ 1 · Fast    ' 'Yellow' -NoNewline; Write-C "· $fastCount sites · segundos" 'DarkGray'
        Write-C '    ◉ 2 · Caçada  ' 'Green' -NoNewline; Write-C "· $huntCount sites · poucos minutos " 'DarkGray' -NoNewline; Write-C '★ padrão' 'Yellow'
        Write-C '    ▦ 3 · M13     ' 'Cyan' -NoNewline; Write-C "· $m13Count sites · cobertura total" 'DarkGray'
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
            $nonNsfw = @($_.Group | Where-Object { -not $_.nsfw }).Count
            Write-C ("  {0,-18} {1,5} sites ({2} sem NSFW)" -f $_.Name, $_.Count, $nonNsfw) 'Cyan'
        }
        Write-C "  Total: $($db.Sites.Count) sites ($($db.Format), $($db.Path))" 'DarkGray'
        exit 0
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
        exit 0
    }

    foreach ($n in $names) {
        if ($n -notmatch '^[A-Za-z0-9][A-Za-z0-9\._\-]{0,63}$') {
            throw "Username inválido ou não suportado: '$n' (use letras, números, ponto, hífen e underscore)"
        }
    }

    $searchNames = @($names)
    if ($Variants) {
        foreach ($n in $names) { $searchNames += Get-UsernameVariants $n }
        $uniqueSearch = @(); $seenSearch = @{}
        foreach ($n in $searchNames) {
            $key = $n.ToLowerInvariant()
            if (-not $seenSearch.ContainsKey($key)) {
                $seenSearch[$key] = $true; $uniqueSearch += $n
            }
        }
        $searchNames = @($uniqueSearch)
    }

    $sites = Select-Sites $db.Sites $scope
    if ($sites.Count -eq 0) { throw 'Nenhum site após os filtros/escopo. Ajuste -Category/-Site ou o escopo.' }
    $plannedRequests = $searchNames.Count * $sites.Count
    if ($Proxy) {
        $proxyUri = $null
        if (-not [Uri]::TryCreate($Proxy, [UriKind]::Absolute, [ref]$proxyUri) -or
            $proxyUri.Scheme -notin @('http', 'https') -or $proxyUri.UserInfo) {
            throw 'Proxy inválido: use http://host:porta ou https://host:porta, sem credencial embutida.'
        }
    }

    if ($DryRun) {
        $minSeconds = [Math]::Ceiling($plannedRequests / [Math]::Max(0.1, $RatePerSecond))
        $worstSeconds = [Math]::Ceiling($plannedRequests / [Math]::Max(1, $Concurrency)) * $TimeoutSeconds
        Write-C '  DRY-RUN: nenhuma requisição será enviada.' 'Yellow'
        Write-C "  Usernames: $($searchNames -join ', ')"
        Write-C "  Base: $($db.Format) com $($db.Sites.Count) sites; selecionados: $($sites.Count)"
        Write-C "  Requisições planejadas: $plannedRequests (teto $($RatePerSecond)/s, concorrência $Concurrency, por host $MaxPerHost, retries $Retries)"
        Write-C "  Tempo mínimo pelo teto: $(Format-Duration $minSeconds) | pior caso por timeout: $(Format-Duration $worstSeconds)" 'DarkGray'
        if ($MaxRequests -gt 0 -and $plannedRequests -gt $MaxRequests) {
            Write-C "  AVISO: plano excede -MaxRequests $MaxRequests; a execução real será recusada." 'Yellow'
        }
        Write-Host ''
        $shown = 0
        $limit = if ($PrintAll) { [int]::MaxValue } else { $DryRunLimit }
        foreach ($n in $searchNames) {
            if ($shown -ge $limit) { break }
            Write-C "  == $n ==" 'Green'
            foreach ($s in $sites) {
                if ($shown -ge $limit) { break }
                $url = $s.url.Replace('{username}', [Uri]::EscapeDataString($n))
                Write-C ("    {0,-24} {1,-14} {2}" -f $s.name, $s.category, $url) 'DarkGray'
                $shown++
            }
        }
        if ($shown -lt $plannedRequests) {
            Write-C "  ... $($plannedRequests - $shown) URL(s) omitidas no DryRun. Use -DryRunLimit 0 para só o resumo ou -PrintAll para todas." 'DarkGray'
        }
        if ($Dorks) {
            Write-Host ''; Write-C '  Dorks:' 'Green'
            foreach ($n in $names) {
                foreach ($d in (Get-Dorks $n)) { Write-C "    [$($d.engine)] $($d.url)" 'DarkGray' }
            }
        }
        exit 0
    }
    if ($MaxRequests -gt 0 -and $plannedRequests -gt $MaxRequests) {
        throw "Plano com $plannedRequests verificações excede -MaxRequests $MaxRequests. Reduza usernames/sites ou aumente o orçamento explicitamente."
    }

    $scanStartedAt = Get-Date
    $stamp = $scanStartedAt.ToString('yyyyMMdd-HHmmss-fff')
    $outDir = if ($OutputDir) { $OutputDir } else {
        Join-Path (Join-Path $script:ScriptDir 'reports') `
            "$(ConvertTo-SafeName $names[0])_$stamp"
    }
    $outDir = [IO.Path]::GetFullPath($outDir)
    $journalPath = Join-Path $outDir 'results.ndjson'
    $statePath = Join-Path $outDir 'scan-state.json'
    $existingResults = @(); $scanId = [Guid]::NewGuid().ToString()
    $siteKeys = @($sites | ForEach-Object { Get-CanonicalSiteKey $_ } | Sort-Object)
    $fingerprintSource = (@($searchNames | ForEach-Object { $_.ToLowerInvariant() }) -join ',') +
        '|' + ($siteKeys -join ',') + '|' + $db.Sha256 + '|' + [bool]$IncludeNsfw
    $scanFingerprint = Get-Sha256Text $fingerprintSource
    if ($Resume) {
        if (-not $OutputDir) { throw '-Resume exige -OutputDir da execução anterior.' }
        if (-not (Test-Path -LiteralPath $statePath) -or
            -not (Test-Path -LiteralPath $journalPath)) {
            throw "Nada para retomar em $outDir (scan-state.json/results.ndjson ausentes)."
        }
        $previousState = [IO.File]::ReadAllText($statePath, [Text.Encoding]::UTF8) | ConvertFrom-Json
        if ([string]$previousState.fingerprint -ne $scanFingerprint) {
            throw 'Retomada recusada: usernames, sites selecionados, NSFW ou hash da base mudaram. Use uma pasta nova.'
        }
        $scanId = [string]$previousState.scanId
        $loaded = @{}
        $invalidJournalLines = 0
        foreach ($line in [IO.File]::ReadLines($journalPath)) {
            if (-not $line.Trim()) { continue }
            try {
                $item = $line | ConvertFrom-Json
                $loaded[(Get-ResultKey $item)] = $item
            } catch { $invalidJournalLines++ }
        }
        $existingResults = @($loaded.Values | ForEach-Object { $_ })
        if ($invalidJournalLines -gt 0) {
            Write-C "  Aviso: $invalidJournalLines linha(s) inválida(s) no journal foram ignoradas e serão refeitas." 'Yellow'
        }
        Write-C "  Retomando scan $scanId`: $($existingResults.Count) resultado(s) já concluído(s)." 'Cyan'
    } elseif (Test-Path -LiteralPath $outDir) {
        $conflicts = @('report.json', 'results.ndjson', 'scan-state.json', 'manifest.json') |
            Where-Object { Test-Path -LiteralPath (Join-Path $outDir $_) }
        if ($conflicts.Count -gt 0) {
            throw "Pasta de saída já contém um scan ($($conflicts -join ', ')): $outDir. Use -Resume ou outra -OutputDir; nada foi sobrescrito."
        }
    }
    if (-not (Test-Path -LiteralPath $outDir)) {
        New-Item -ItemType Directory -Path $outDir -Force | Out-Null
    }

    if (-not $scope) {
        if ($StrictScope) {
            throw 'Modo estrito (-StrictScope) exige -ScopeFile com escopo escrito. Crie o modelo com -InitScope.'
        }
        $sessionScopePath = Join-Path $outDir 'scope-session.json'
        if ($Resume -and (Test-Path -LiteralPath $sessionScopePath)) {
            $scope = Read-Scope $sessionScopePath
        } else {
            $scope = New-AutoScope $searchNames $outDir
        }
        $sites = Select-Sites $db.Sites $scope
        if ($sites.Count -eq 0) { throw 'Nenhum site após o escopo de sessão.' }
        $plannedRequests = $searchNames.Count * $sites.Count
    }
    foreach ($n in $searchNames) {
        if (-not (Test-ScopeAllowsUsername $scope $n)) {
            throw "Username '$n' fora do escopo autorizado ($($scope._path)). Nada foi executado."
        }
    }
    if ($IncludeNsfw -and $ScopeFile -and
        -not (ConvertTo-BoolStrict (Get-Prop $scope 'includeNsfw' $false) $false)) {
        Write-C '  Aviso: -IncludeNsfw ignorado; o arquivo de escopo não autoriza NSFW.' 'Yellow'
    }
    $effConcurrency = [Math]::Min($Concurrency,
        [int](ConvertTo-NumberOrDefault (Get-Prop $scope 'maxConcurrency' $Concurrency) $Concurrency))
    $effRate = [Math]::Min($RatePerSecond,
        [double](ConvertTo-NumberOrDefault (Get-Prop $scope 'maxRatePerSecond' $RatePerSecond) $RatePerSecond))
    if ($effConcurrency -lt 1) { $effConcurrency = 1 }
    if ($effRate -lt 0.1) { $effRate = 0.1 }

    $state = [ordered]@{
        schema = 'xravm13-scan-state/1'; scanId = $scanId
        fingerprint = $scanFingerprint; status = 'running'
        startedAt = $scanStartedAt.ToString('o'); updatedAt = (Get-Date).ToString('o')
        usernames = $searchNames; sitesPlanned = $sites.Count
        requestsPlanned = $plannedRequests; databaseSha256 = $db.Sha256
        scan = $script:ScanLabel; includeNsfw = [bool]$IncludeNsfw
    }
    [void](Write-JsonAtomic $statePath $state 6)

    Write-C "  Caso: $(Get-Prop $scope 'caseId' 'sem-id') | Finalidade: $($scope.purpose)" 'Cyan'
    Write-C "  Scan: $script:ScanLabel | Usernames: $($searchNames -join ', ') | Sites: $($sites.Count) | Requisições: $plannedRequests" 'Cyan'
    Write-C "  Teto: $effRate req/s | Concorrência: $effConcurrency | Por host: $MaxPerHost | Retries: $Retries | Timeout: ${TimeoutSeconds}s" 'DarkGray'
    Write-C "  Journal: $journalPath" 'DarkGray'
    Write-Host ''

    $allResults = @(Invoke-Checks $searchNames $sites $effConcurrency $effRate `
        $journalPath $existingResults)

    $sitesByName = @{}
    foreach ($s in $sites) {
        if (-not $sitesByName.ContainsKey($s.name)) { $sitesByName[$s.name] = $s }
        foreach ($n in $searchNames) {
            $profileUrl = $s.url.Replace('{username}', [Uri]::EscapeDataString($n))
            $sitesByName["$($s.name)|$profileUrl"] = $s
        }
    }
    if ($Calibrate) { $allResults = @(Invoke-Calibration $allResults $sitesByName) }

    if ($Recursive -gt 0) {
        if (-not (Test-ScopeAllowsUsername $scope '*')) {
            Write-C '  Recursão ignorada: o escopo não autoriza usernames derivados (allowedUsernames sem "*").' 'Yellow'
        } else {
            $seen = @($searchNames | ForEach-Object { $_.ToLowerInvariant() })
            for ($depth = 1; $depth -le $Recursive; $depth++) {
                $pivotCandidates = @($allResults |
                    Where-Object { $_.status -eq 'Found' -and [int]$_.confidence -ge 70 } |
                    ForEach-Object { @($_.pivotDetails) } | Where-Object { $_ } |
                    ForEach-Object { [string]$_.handle } |
                    Where-Object {
                        $seen -notcontains $_.ToLowerInvariant() -and
                        $_ -match '^[A-Za-z0-9][A-Za-z0-9\._\-]{0,63}$' } |
                    Sort-Object -Unique)
                $pivots = @($pivotCandidates | Select-Object -First $MaxPivots)
                if ($MaxRequests -gt 0) {
                    $remaining = $MaxRequests - $allResults.Count
                    $allowedPivots = [Math]::Floor($remaining / [Math]::Max(1, $sites.Count))
                    if ($allowedPivots -lt $pivots.Count) {
                        $pivots = @($pivots | Select-Object -First ([Math]::Max(0, $allowedPivots)))
                    }
                }
                if ($pivots.Count -eq 0) { break }
                Write-C "  Recursão nível $depth`: $($pivots -join ', ')" 'Cyan'
                $seen += @($pivots | ForEach-Object { $_.ToLowerInvariant() })
                $extra = @(Invoke-Checks $pivots $sites $effConcurrency $effRate $journalPath @())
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
    $blockReasons = [ordered]@{}
    foreach ($group in @($allResults | Where-Object { $_.blockReason } |
        Group-Object blockReason | Sort-Object Name)) {
        $blockReasons[$group.Name] = $group.Count
    }
    $errorKinds = [ordered]@{}
    foreach ($group in @($allResults | Where-Object { $_.errorKind } |
        Group-Object errorKind | Sort-Object Name)) {
        $errorKinds[$group.Name] = $group.Count
    }
    $manifestPath = Join-Path $script:DatabasesDir 'manifest.json'
    $meta = [ordered]@{
        tool = "$script:ToolName $script:ToolVersion"; toolVersion = $script:ToolVersion
        scanId = $scanId
        generatedAt = (Get-Date).ToString('o')
        startedAt = $scanStartedAt.ToString('o')
        durationSeconds = [Math]::Round(((Get-Date) - $scanStartedAt).TotalSeconds, 3)
        timezone = [TimeZoneInfo]::Local.Id
        caseId = [string](Get-Prop $scope 'caseId' '')
        purpose = [string]$scope.purpose
        authorizedBy = [string]$scope.authorizedBy
        usernames = $searchNames
        sitesChecked = $sites.Count
        requestsPlanned = $plannedRequests
        resultsCompleted = $allResults.Count
        resumedResults = $existingResults.Count
        database = $db.Path; databaseFormat = $db.Format; databaseSha256 = $db.Sha256
        databaseManifestSha256 = if (Test-Path -LiteralPath $manifestPath) {
            Get-FileSha256 $manifestPath } else { '' }
        databaseRejected = @($db.Rejected).Count
        databaseDuplicatesMerged = [int]$db.DuplicateCount
        scopeSha256 = $scope._sha256
        parameters = [ordered]@{
            scan = $script:ScanLabel; concurrency = $effConcurrency
            ratePerSecond = $effRate; maxPerHost = $MaxPerHost; retries = $Retries
            timeoutSeconds = $TimeoutSeconds; calibrate = [bool]$Calibrate
            variants = [bool]$Variants; includeNsfw = [bool]$IncludeNsfw
            recursive = $Recursive; maxPivots = $MaxPivots
            maxRequests = $MaxRequests; followRedirects = [bool]$FollowRedirects
            browserHeaders = [bool]$BrowserHeaders; proxyUsed = [bool]$Proxy
        }
        counts = [ordered]@{
            Found = (& $countOf 'Found'); Possible = (& $countOf 'Possible')
            Blocked = (& $countOf 'Blocked'); Inconclusive = (& $countOf 'Inconclusive')
            PossibleNotFound = (& $countOf 'PossibleNotFound')
            NotFound = (& $countOf 'NotFound')
            Error = (& $countOf 'Error'); Invalid = (& $countOf 'Invalid')
            Total = $allResults.Count
        }
        blockReasons = $blockReasons; errorKinds = $errorKinds
        disclaimer = 'Match não prova identidade. Resultado público, sujeito a falso positivo/negativo e a mudanças nos sites.'
    }
    $written = @(Write-Reports $allResults $meta $outDir $dorkList $domainList)
    if (Test-Path -LiteralPath $journalPath) { $written += $journalPath }
    if ($CompareTo) {
        $comparePath = $CompareTo
        if (Test-Path -LiteralPath $comparePath -PathType Container) {
            $comparePath = Join-Path $comparePath 'report.json'
        }
        if (-not (Test-Path -LiteralPath $comparePath -PathType Leaf)) {
            throw "Comparação não encontrada: $CompareTo"
        }
        $previous = [IO.File]::ReadAllText($comparePath, [Text.Encoding]::UTF8) | ConvertFrom-Json
        $previousResults = if ($previous.results) { @($previous.results) } else { @($previous) }
        $diff = Write-DiffReport $allResults $previousResults $outDir
        $written += @($diff.Paths)
        Write-C "  Diff: $($diff.Summary.new) novo(s), $($diff.Summary.removed) removido(s), $($diff.Summary.changed) alterado(s), $($diff.Summary.unchanged) inalterado(s)." 'Cyan'
    }
    $state.status = 'completed'; $state.updatedAt = (Get-Date).ToString('o')
    $state.resultsCompleted = $allResults.Count
    [void](Write-JsonAtomic $statePath $state 6)
    $written += $statePath
    $scopeSessionPath = Join-Path $outDir 'scope-session.json'
    if (Test-Path -LiteralPath $scopeSessionPath) { $written += $scopeSessionPath }
    $guiPath = New-ReportGui $allResults $meta $outDir $written
    if ($guiPath) { $written += $guiPath }
    $manifestWritten = Write-ReportManifest $meta $outDir
    $written += $manifestWritten
    $written = @($written | Sort-Object -Unique)
    Show-Summary $allResults $outDir
    if (-not $NoGui) { Open-ReportGui $guiPath }
    $ordered = @($written | Sort-Object { if ($_ -like '*report.html') { 0 } else { 1 } })
    foreach ($f in $ordered) {
        $uri = if ($script:IsWsl -and $script:WslDistro) {
            'file://wsl.localhost/' + $script:WslDistro + ($f -replace '\\', '/')
        } else { 'file:///' + ($f -replace '\\', '/') }
        Write-Link "    $(Get-Symbol 'ui' 'report') $f" $uri 'DarkGray'
    }
    # Android/Termux (proot): o navegador não enxerga o rootfs do Debian.
    # Copia o report.html para o armazenamento compartilhado, se acessível.
    $htmlForShare = Join-Path $outDir 'report.html'
    $sharedBase = if ($env:XRAVM13_SHARED_DIR) { $env:XRAVM13_SHARED_DIR }
                  elseif (Test-Path -LiteralPath '/sdcard/Download') { '/sdcard/Download' }
                  elseif (Test-Path -LiteralPath '/storage/emulated/0/Download') { '/storage/emulated/0/Download' }
                  else { $null }
    if ($sharedBase -and (Test-Path -LiteralPath $htmlForShare)) {
        try {
            $sharedDir = Join-Path $sharedBase 'XRAVM13'
            New-Item -ItemType Directory -Path $sharedDir -Force | Out-Null
            $sharedFile = Join-Path $sharedDir ("{0}-report.html" -f (Split-Path $outDir -Leaf))
            Copy-Item -LiteralPath $htmlForShare -Destination $sharedFile -Force
            Write-C "  ▤ report.html copiado para o armazenamento do celular:" 'Green'
            Write-C "    $sharedFile" 'DarkGray'
            Write-C "    Abra pela pasta Download/XRAVM13 no navegador ou gerenciador de arquivos." 'DarkGray'
        } catch {
            Write-C "  ⚠ Não consegui copiar o report.html para $sharedBase : $($_.Exception.Message)" 'Yellow'
            Write-C "    No Termux, rode uma vez: termux-setup-storage" 'Yellow'
        }
    }
    $htmlReport = Join-Path $outDir 'report.html'
    if (($OpenReport -or ($script:IsWsl -and -not $NonInteractive)) -and
        (Test-Path -LiteralPath $htmlReport)) {
        # /root não é acessível pelo Windows; copia para pasta pública do Windows.
        if ($script:IsWsl -and (Test-Path -LiteralPath '/mnt/c/Users/Public')) {
            try {
                $publicDir = Join-Path '/mnt/c/Users/Public/XRAVM13' (Split-Path $outDir -Leaf)
                New-Item -ItemType Directory -Path $publicDir -Force | Out-Null
                Copy-Item -Path (Join-Path $outDir '*') -Destination $publicDir -Recurse -Force
                $htmlReport = Join-Path $publicDir 'report.html'
                Write-C "  ▤ Relatório completo copiado para C:\Users\Public\XRAVM13\$(Split-Path $outDir -Leaf)" 'Green'
                Remove-Item -LiteralPath $outDir -Recurse -Force -ErrorAction SilentlyContinue
                Write-C "  ✓ Cópia local do WSL removida." 'DarkGray'
            } catch {}
        }
        $explorer = (Get-Command 'explorer.exe' -ErrorAction SilentlyContinue).Source
        if (-not $explorer -and (Test-Path -LiteralPath '/mnt/c/Windows/explorer.exe')) {
            $explorer = '/mnt/c/Windows/explorer.exe'
        }
        if ($script:IsWsl -and $explorer -and (Get-Command 'wslpath' -ErrorAction SilentlyContinue)) {
            $winPath = (& wslpath -w $htmlReport 2>$null)
            if ($winPath) { Start-Process $explorer -ArgumentList "`"$winPath`"" }
        }
        elseif (Get-Command 'termux-open' -ErrorAction SilentlyContinue) { Start-Process 'termux-open' -ArgumentList "`"$htmlReport`"" }
        elseif (Get-Command 'xdg-open' -ErrorAction SilentlyContinue) { Start-Process 'xdg-open' -ArgumentList "`"$htmlReport`"" }
        else { Start-Process $htmlReport }
    }
    exit 0
} catch {
    Write-Host ''
    Write-C "  $(Get-Symbol 'status' 'error') ERRO: $($_.Exception.Message)" 'Red'
    if ($env:XRAVM13_DEBUG) { Write-Host $_.ScriptStackTrace }
    exit 1
}
