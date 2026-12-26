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
    if (($full -split '\\').Count -lt 3) {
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

$InstallDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
if (-not $env:LOCALAPPDATA) { $env:LOCALAPPDATA = Join-Path $HOME 'AppData\Local' }
if (-not $env:APPDATA) { $env:APPDATA = Join-Path $HOME 'AppData\Roaming' }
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

Write-Host ''
Write-Host '  ⌕ xravm13 · removendo' -ForegroundColor Green
Write-Host ('  ' + ('─' * 44)) -ForegroundColor DarkGray

if ($RemoveAll -and -not $Force) {
    Write-Host ''
    Write-Host '  ⚠ Isto apaga comandos, atalho e a pasta da ferramenta, inclusive relatórios:' -ForegroundColor Yellow
    Write-Host "    $InstallDir" -ForegroundColor Gray
    if ($hasLocalCopy) { Write-Host "    $localCopy" -ForegroundColor Gray }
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

if (-not $RemoveAll) {
    $delShims = ($shims | ForEach-Object { "del /q `"$_`"" }) -join ' & '
    Start-Process 'cmd.exe' -ArgumentList "/c ping 127.0.0.1 -n 3 >nul & $delShims" -WindowStyle Hidden
    Write-Step 'Comandos' 'xravm13 e xm13 removidos em instantes'
    Write-Host ''
    Write-Host '  ✓ XRAVM13 desinstalada. As pastas e relatórios continuam onde estavam.' -ForegroundColor Green
    Write-Host '    Para apagar tudo, inclusive relatórios: xravm13 del' -ForegroundColor DarkGray
    exit 0
}

$InstallDir = Assert-SafeToolDir $InstallDir
$safeLocalCopy = ''
if ($hasLocalCopy) { $safeLocalCopy = Assert-SafeToolDir $localCopy }
$parentDir = Split-Path -Parent $InstallDir
$parentLeaf = Split-Path -Leaf $parentDir
$knownRootEntries = @('README.md', 'LICENSE', 'LEGAL.md', '.gitignore', '.gitattributes',
    (Split-Path -Leaf $InstallDir))
$parentEntries = @(Get-ChildItem -LiteralPath $parentDir -Force | ForEach-Object { $_.Name })
$onlyKnownRoot = @($parentEntries | Where-Object { $knownRootEntries -notcontains $_ }).Count -eq 0
$readmePath = Join-Path $parentDir 'README.md'
$isRepoRoot = ($parentLeaf -match '^XRAVM13(-main)?$') -and $onlyKnownRoot -and
    (Test-Path -LiteralPath $readmePath) -and
    ([IO.File]::ReadAllText($readmePath, [Text.Encoding]::UTF8) -match 'xravm13') -and
    (Test-Path -LiteralPath (Join-Path $parentDir 'LICENSE')) -and
    (Test-Path -LiteralPath (Join-Path $parentDir 'LEGAL.md'))
$rootDocs = @()
if ($isRepoRoot) {
    $rootDocs = @('README.md', 'LICENSE', 'LEGAL.md', '.gitignore', '.gitattributes') |
        ForEach-Object { Join-Path $parentDir $_ } |
        Where-Object { Test-Path -LiteralPath $_ -PathType Leaf }
}
Set-Location $env:TEMP
$delShims = ($shims | ForEach-Object { "del /q `"$_`"" }) -join ' & '
$delDocs = ($rootDocs | ForEach-Object { "del /q `"$_`"" }) -join ' & '
if ($delDocs) { $delDocs = " & $delDocs" }
$delParent = if ($rootDocs) { " & rmdir `"$parentDir`"" } else { '' }
$delLocal = if ($safeLocalCopy) { " & rmdir /s /q `"$safeLocalCopy`"" } else { '' }
$cleanup = "ping 127.0.0.1 -n 3 >nul & $delShims$delDocs & rmdir /s /q `"$InstallDir`"$delLocal$delParent"
Start-Process 'cmd.exe' -ArgumentList "/c $cleanup" -WindowStyle Hidden
Write-Step 'Comandos' 'xravm13 e xm13 removidos em instantes'
Write-Step 'Pasta' 'removida em instantes'
if ($safeLocalCopy) { Write-Step 'Cópia local' '%LOCALAPPDATA%\XRAVM13 removida' }
if ($rootDocs) { Write-Step 'Raiz' 'README, LICENSE, LEGAL e arquivos Git removidos' }
Write-Host ''
Write-Host '  ✓ XRAVM13 removida por completo.' -ForegroundColor Green
exit 0
