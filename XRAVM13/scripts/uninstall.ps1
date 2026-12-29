<#
.SYNOPSIS
  ✕ uninstall.ps1 — remove a XRAVM13 por completo: comandos globais, atalho,
  PATH, variável XRAVM13_HOME, cópia em %LOCALAPPDATA% e a pasta da ferramenta.
#>
[CmdletBinding()]
param([switch]$RemoveAll, [switch]$Force)


<#
.SYNOPSIS
  ⊘ Assert-SafeToolDir — Só apaga pasta que provar ser a XRAVM13.
  Recusa raiz de disco, pastas do Windows e qualquer caminho sem a
  assinatura da ferramenta (XRAVM13.ps1 + assets/config.json válido).
#>
function Assert-SafeToolDir {
    param([string]$Dir)
    if (-not $Dir -or -not (Test-Path -LiteralPath $Dir -PathType Container)) {
        throw "Pasta não encontrada: $Dir"
    }
    $full = [IO.Path]::GetFullPath($Dir).TrimEnd('\')
    $root = [IO.Path]::GetPathRoot($full).TrimEnd('\')
    if ($full -eq $root) { throw "Recusado: raiz de disco nunca é apagada ($full)." }
    if (($full -split '[\\/]').Count -lt 3) {
        throw "Recusado: caminho raso demais para apagar ($full)."
    }
    $protected = @($env:SystemRoot, $env:ProgramFiles, ${env:ProgramFiles(x86)},
        $env:USERPROFILE, $env:LOCALAPPDATA, $env:APPDATA, $env:PUBLIC) |
        Where-Object { $_ } | ForEach-Object { [IO.Path]::GetFullPath($_).TrimEnd('\') }
    foreach ($item in $protected) {
        if ($full -eq $item -or $full.StartsWith("$item\Windows", 'OrdinalIgnoreCase')) {
            throw "Recusado: pasta protegida do Windows ($full)."
        }
    }
    $main = Join-Path $full 'XRAVM13.ps1'
    $configPath = Join-Path $full 'assets\config.json'
    if (-not (Test-Path -LiteralPath $main) -or -not (Test-Path -LiteralPath $configPath)) {
        throw "Recusado: $full não tem a assinatura da XRAVM13 (XRAVM13.ps1 + assets\config.json)."
    }
    try {
        $config = [IO.File]::ReadAllText($configPath, [Text.Encoding]::UTF8) | ConvertFrom-Json
    } catch { throw "Recusado: assets\config.json inválido em $full." }
    if ($config.name -ne 'XRAVM13') {
        throw "Recusado: config.json não declara name=XRAVM13 em $full."
    }
    return $full
}


<#
.SYNOPSIS
  ✎ Write-Step — Linha de status alinhada, no padrão do bootstrap.
#>
function Write-Step {
    param([string]$Label, [string]$Value, [string]$Color = 'Green')
    $dots = '.' * [Math]::Max(3, 22 - $Label.Length)
    Write-Host "  ✓ $Label $dots " -NoNewline -ForegroundColor $Color
    Write-Host $Value -ForegroundColor Gray
}

<#
.SYNOPSIS
  ⊘ Get-RepoRoot — Raiz do repositório/ZIP acima da pasta da ferramenta,
  só quando ela contém apenas os arquivos conhecidos da raiz.
#>
function Get-RepoRoot {
    param([string]$ToolDir)
    $parentDir = Split-Path -Parent $ToolDir
    if (-not $parentDir) { return '' }
    $parentLeaf = Split-Path -Leaf $parentDir
    $known = @('README.md', 'LICENSE', 'LEGAL.md', '.gitignore', '.gitattributes',
        '.git', (Split-Path -Leaf $ToolDir))
    $entries = @(Get-ChildItem -LiteralPath $parentDir -Force -ErrorAction SilentlyContinue |
        ForEach-Object { $_.Name })
    $onlyKnown = @($entries | Where-Object { $known -notcontains $_ }).Count -eq 0
    $readmePath = Join-Path $parentDir 'README.md'
    if (($parentLeaf -match '^XRAVM13(-main)?$') -and $onlyKnown -and
        (Test-Path -LiteralPath $readmePath) -and
        ([IO.File]::ReadAllText($readmePath, [Text.Encoding]::UTF8) -match 'xravm13') -and
        (Test-Path -LiteralPath (Join-Path $parentDir 'LICENSE')) -and
        (Test-Path -LiteralPath (Join-Path $parentDir 'LEGAL.md'))) {
        return $parentDir
    }
    return ''
}

<#
.SYNOPSIS
  ✕ Remove-DirWithRetry — Apaga a pasta agora, com novas tentativas curtas.
  Retorna $true só se a pasta sumiu de verdade; pasta em uso por outro
  terminal/Explorer retorna $false e quem chama relata, sem fingir sucesso.
#>
function Remove-DirWithRetry {
    param([string]$Dir, [int]$Attempts = 5)
    for ($i = 0; $i -lt $Attempts; $i++) {
        if (-not (Test-Path -LiteralPath $Dir)) { return $true }
        try {
            Remove-Item -LiteralPath $Dir -Recurse -Force -ErrorAction Stop
        } catch {
            if ($i -lt ($Attempts - 1)) { Start-Sleep -Milliseconds 400 }
        }
    }
    return (-not (Test-Path -LiteralPath $Dir))
}

<#
.SYNOPSIS
  ✕ Start-DeferredCleanup — Limpeza final após este processo e o shim
  terminarem: restos travados e os comandos globais. O marcador com
  token protege uma reinstalação feita logo em seguida: se o install
  apagou o marcador, nada aqui é apagado.
#>
function Start-DeferredCleanup {
    param([string[]]$Dirs, [string[]]$Shims, [string]$Token, [string]$MainDir)
    if ($env:OS -ne 'Windows_NT') {
        foreach ($shim in $Shims) {
            if (Test-Path -LiteralPath $shim) {
                Remove-Item -LiteralPath $shim -Force -ErrorAction SilentlyContinue
            }
        }
        return
    }
    $parentPid = 0
    try {
        $parentPid = [int](Get-CimInstance Win32_Process -Filter "ProcessId=$PID").ParentProcessId
    } catch { $parentPid = 0 }
    $data = @{
        token = $Token; dirs = @($Dirs); shims = @($Shims)
        mainDir = $MainDir; waitPids = @($PID, $parentPid)
    } | ConvertTo-Json -Compress
    $cleanupPath = Join-Path $env:TEMP ("xravm13-cleanup-" + [Guid]::NewGuid().ToString('N') + '.ps1')
    $cleanup = @"
`$data = '$($data -replace "'", "''")' | ConvertFrom-Json
foreach (`$waitPid in @(`$data.waitPids)) {
    if (`$waitPid -gt 0) {
        `$deadline = (Get-Date).AddSeconds(120)
        while ((Get-Process -Id `$waitPid -ErrorAction SilentlyContinue) -and
               ((Get-Date) -lt `$deadline)) { Start-Sleep -Milliseconds 250 }
    }
}
`$markerMatched = `$false
foreach (`$dir in @(`$data.dirs)) {
    `$marker = Join-Path `$dir '.xravm13-uninstall-pending'
    if ((Test-Path -LiteralPath `$marker) -and
        (([IO.File]::ReadAllText(`$marker)).Trim() -eq `$data.token)) {
        `$markerMatched = `$true
        for (`$i = 0; `$i -lt 20 -and (Test-Path -LiteralPath `$dir); `$i++) {
            try { Remove-Item -LiteralPath `$dir -Recurse -Force -ErrorAction Stop }
            catch { Start-Sleep -Milliseconds 500 }
        }
    }
}
if (`$markerMatched -or -not (Test-Path -LiteralPath `$data.mainDir)) {
    foreach (`$shim in @(`$data.shims)) {
        if (Test-Path -LiteralPath `$shim) {
            Remove-Item -LiteralPath `$shim -Force -ErrorAction SilentlyContinue
        }
    }
}
Remove-Item -LiteralPath `$MyInvocation.MyCommand.Path -Force -ErrorAction SilentlyContinue
"@
    [IO.File]::WriteAllText($cleanupPath, $cleanup, [Text.Encoding]::UTF8)
    $shell = if (Get-Command pwsh -ErrorAction SilentlyContinue) { 'pwsh' } else { 'powershell' }
    Start-Process $shell -ArgumentList @(
        '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$cleanupPath`""
    ) -WindowStyle Hidden -WorkingDirectory $env:TEMP
}

$InstallDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
if (-not $env:LOCALAPPDATA) { $env:LOCALAPPDATA = Join-Path $HOME 'AppData\Local' }
if (-not $env:APPDATA) { $env:APPDATA = Join-Path $HOME 'AppData\Roaming' }
if (-not $env:TEMP) { $env:TEMP = [IO.Path]::GetTempPath() }
$shims = @(
    (Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\xravm13.cmd')
    (Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\xm13.cmd')
)
$targets = @(
    (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\XRAVM13.lnk')
)
$localCopy = Join-Path $env:LOCALAPPDATA 'XRAVM13'
$hasLocalCopy = (Test-Path -LiteralPath $localCopy) -and
    ([IO.Path]::GetFullPath($localCopy) -ine [IO.Path]::GetFullPath($InstallDir))

# Pasta de origem registrada na instalação (clone/ZIP de onde o install
# copiou): o del remove também ela, sem precisar de Remove-Item manual.
$sourceDir = ''
foreach ($recordDir in @($InstallDir, $localCopy)) {
    $recordPath = Join-Path $recordDir '.xravm13-install.json'
    if (Test-Path -LiteralPath $recordPath) {
        try {
            $record = [IO.File]::ReadAllText($recordPath, [Text.Encoding]::UTF8) | ConvertFrom-Json
            if ($record.sourceDir) { $sourceDir = [string]$record.sourceDir; break }
        } catch { }
    }
}

Write-Host ''
Write-Host '  ⌕ xravm13 · removendo' -ForegroundColor Green
Write-Host ('  ' + ('─' * 44)) -ForegroundColor DarkGray

if ($RemoveAll -and -not $Force) {
    Write-Host ''
    Write-Host '  ⚠ Isto apaga comandos, atalho e a pasta da ferramenta, inclusive relatórios:' -ForegroundColor Yellow
    Write-Host "    $InstallDir" -ForegroundColor Gray
    if ($hasLocalCopy) { Write-Host "    $localCopy" -ForegroundColor Gray }
    if ($sourceDir -and ([IO.Path]::GetFullPath($sourceDir) -ine [IO.Path]::GetFullPath($InstallDir))) {
        Write-Host "    $sourceDir (pasta de origem da instalação)" -ForegroundColor Gray
    }
    $answer = Read-Host 'Digite APAGAR para confirmar'
    if ($answer -cne 'APAGAR') {
        Write-Host '  ✖ Cancelado. Nada foi removido.' -ForegroundColor Red
        exit 2
    }
}

foreach ($path in $targets) {
    if (Test-Path -LiteralPath $path) {
        Remove-Item -LiteralPath $path -Force
        Write-Step 'Atalho' 'Menu Iniciar removido'
    }
}
# Limpeza de instalações antigas que alteravam PATH/XRAVM13_HOME.
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$entries = @($userPath -split ';' | Where-Object { $_ -and $_ -ne $InstallDir -and $_ -ne $localCopy })
[Environment]::SetEnvironmentVariable('Path', ($entries -join ';'), 'User')
[Environment]::SetEnvironmentVariable('XRAVM13_HOME', $null, 'User')
Write-Step 'PATH legado' 'entradas da XRAVM13 removidas, se existiam'
Write-Step 'XRAVM13_HOME' 'variável legada removida, se existia'

$token = [Guid]::NewGuid().ToString('N')

if (-not $RemoveAll) {
    [IO.File]::WriteAllText((Join-Path $InstallDir '.xravm13-uninstall-pending'), $token)
    Start-DeferredCleanup -Dirs @() -Shims $shims -Token $token -MainDir $InstallDir
    Write-Step 'Comandos' 'xravm13 e xm13 removidos ao fechar este terminal'
    Write-Host ''
    Write-Host '  ✓ XRAVM13 desinstalada. As pastas e relatórios continuam onde estavam.' -ForegroundColor Green
    Write-Host '    Para apagar tudo, inclusive relatórios: xravm13 del' -ForegroundColor DarkGray
    exit 0
}

# Alvos validados pela assinatura antes de qualquer remoção.
$toolDirs = @()
foreach ($candidate in @($InstallDir, $(if ($hasLocalCopy) { $localCopy }), $sourceDir)) {
    if (-not $candidate -or -not (Test-Path -LiteralPath $candidate -PathType Container)) { continue }
    $safe = Assert-SafeToolDir $candidate
    if ($toolDirs -notcontains $safe) { $toolDirs += $safe }
}
$deleteDirs = @()
foreach ($toolDir in $toolDirs) {
    $repoRoot = Get-RepoRoot $toolDir
    $deleteDirs += $(if ($repoRoot) { $repoRoot } else { $toolDir })
}
$deleteDirs = @($deleteDirs | Select-Object -Unique |
    Where-Object { $parent = $_; -not @($deleteDirs | Where-Object {
        $_ -ne $parent -and $parent.StartsWith("$_\", 'OrdinalIgnoreCase') }).Count })

Set-Location $env:TEMP
foreach ($dir in $deleteDirs) {
    $markerDir = if (Test-Path -LiteralPath (Join-Path $dir 'XRAVM13.ps1')) { $dir }
        else { Join-Path $dir (Split-Path -Leaf $InstallDir) }
    foreach ($markerHome in @($dir, $markerDir) | Select-Object -Unique) {
        if (Test-Path -LiteralPath $markerHome -PathType Container) {
            [IO.File]::WriteAllText((Join-Path $markerHome '.xravm13-uninstall-pending'), $token)
        }
    }
}
$remaining = @()
foreach ($dir in $deleteDirs) {
    if (-not (Remove-DirWithRetry $dir)) { $remaining += $dir }
}
Start-DeferredCleanup -Dirs $remaining -Shims $shims -Token $token -MainDir $InstallDir
Write-Step 'Comandos' 'xravm13 e xm13 removidos ao fechar este terminal'
if ($remaining.Count -eq 0) {
    Write-Step 'Pastas' 'removidas'
    Write-Host ''
    Write-Host '  ✓ XRAVM13 removida por completo.' -ForegroundColor Green
    exit 0
}
Write-Step 'Pastas' 'parte ainda em uso por outro processo' 'Yellow'
Write-Host ''
Write-Host '  ⚠ Não consegui apagar agora (pasta aberta em outro terminal ou no Explorer):' -ForegroundColor Yellow
foreach ($dir in $remaining) { Write-Host "    $dir" -ForegroundColor Gray }
Write-Host '    A limpeza final tenta de novo ao fechar este terminal.' -ForegroundColor Gray
Write-Host '    Feche os terminais e o Explorer na pasta e reinstale na pasta padrão:' -ForegroundColor Gray
Write-Host '    cd $HOME; xravm13 del; if (Test-Path XRAVM13) { Remove-Item XRAVM13 -Recurse -Force -ErrorAction SilentlyContinue }; if (Test-Path XRAVM13) { Write-Warning 'Feche os terminais e o Explorer na pasta XRAVM13 e rode o comando de novo.' } else { git clone https://github.com/ravenastar-js/XRAVM13; cd XRAVM13\XRAVM13; .\install.cmd; xravm13 }' -ForegroundColor Gray
exit 3
