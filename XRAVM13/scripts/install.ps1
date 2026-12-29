<#
.SYNOPSIS
  ▣ install.ps1 — instalador automático da XRAVM13, sem admin e sem interação.

.DESCRIPTION
  A XRAVM13 não tem dependências externas: roda no PowerShell 5.1 que já vem
  no Windows (7+ recomendado) usando apenas o .NET dele. Este instalador
  faz, sozinho, tudo o que normalmente trava o primeiro uso:

  1. Desbloqueia os arquivos do pacote (Mark of the Web do download/ZIP).
  2. Confere as pastas assets\databases\ e reports\.
  3. Detecta o melhor shell (pwsh 7 se houver, senão Windows PowerShell).
  4. Cria o comando global `xravm13` (shim em %LOCALAPPDATA%\Microsoft\
     WindowsApps, que já está no PATH do usuário - sem alterar registro).
  5. Cria atalho no Menu Iniciar (desative com -NoShortcut).
  6. Roda o bootstrap (-Doctor) e o SelfTest offline como prova.
  7. Registra .xravm13-install.json com versão, shell e hashes.

  Não pede administrador, não altera a política de execução permanente
  (o shim usa -ExecutionPolicy Bypass apenas no processo dele) e não
  baixa nada da internet, exceto se você pedir explicitamente
  -InstallPowerShell7 (winget, silencioso). As bases já vêm no pacote;
  -WithDatabases é aceito por compatibilidade e só valida a base incluída.

.EXAMPLE
  .\scripts\install.ps1
  Instalação padrão, zero perguntas.

.EXAMPLE
  .\scripts\install.ps1 -InstallPowerShell7
  Também instala o PowerShell 7 via winget.

.EXAMPLE
  .\scripts\install.ps1 -CopyToLocalAppData
  Copia a ferramenta para %LOCALAPPDATA%\XRAVM13 e instala de lá.
#>
[CmdletBinding()]
param(
    [switch]$InstallPowerShell7,
    [switch]$WithDatabases,
    [switch]$CopyToLocalAppData,
    [switch]$NoShortcut,
    [switch]$NoShim,
    [switch]$SkipSelfTest,
    [switch]$Quiet,
    [string]$RecordedSourceDir = ''
)

$ErrorActionPreference = 'Stop'
$ToolName = 'XRAVM13'
$SourceDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
if (-not $SourceDir) { $SourceDir = (Get-Location).Path }
$Esc = [char]27

function Write-Step {
    param([string]$Text, [string]$Color = 'Gray')
    if ($Quiet) { return }
    $codes = @{ Gray = 37; DarkGray = 90; Green = 92; Yellow = 93; Cyan = 96; Red = 91 }
    $code = $codes[$Color]; if (-not $code) { $code = 37 }
    Write-Host "$Esc[${code}m$Text$Esc[0m"
}

function Get-BestShell {
    $pwsh = Get-Command pwsh -ErrorAction SilentlyContinue
    if ($pwsh) { return [pscustomobject]@{ Exe = $pwsh.Source; Name = 'pwsh (PowerShell 7+)' } }
    $ps = Get-Command powershell -ErrorAction SilentlyContinue
    if ($ps) { return [pscustomobject]@{ Exe = $ps.Source; Name = 'powershell (Windows PowerShell 5.1)' } }
    return $null
}

try {
    Write-Step ''
    Write-Step "  $ToolName :: instalador automático (sem admin, sem perguntas)" 'Green'
    Write-Step '  XRAV + M13 — OSINT por username, PowerShell nativo' 'DarkGray'
    Write-Step ''

    $InstallDir = $SourceDir
    if ($CopyToLocalAppData) {
        if (-not $env:LOCALAPPDATA) { throw 'LOCALAPPDATA não definido; cópia local recusada.' }
        $InstallDir = Join-Path $env:LOCALAPPDATA 'XRAVM13'
        if ([IO.Path]::GetFullPath($InstallDir) -ine [IO.Path]::GetFullPath($SourceDir)) {
            if (-not (Test-Path -LiteralPath $InstallDir)) {
                New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
            }
            Get-ChildItem -LiteralPath $SourceDir -Force |
                Where-Object { $_.Name -notin @('reports', '.xravm13-state.json', '.xravm13-install.json') } |
                ForEach-Object {
                    if ($_.Name -eq 'assets') {
                        $assetsDest = Join-Path $InstallDir 'assets'
                        if (-not (Test-Path -LiteralPath $assetsDest)) {
                            New-Item -ItemType Directory -Path $assetsDest -Force | Out-Null
                        }
                        Get-ChildItem -LiteralPath $_.FullName -Force | ForEach-Object {
                            if ($_.Name -eq 'databases') {
                                $dbDest = Join-Path $assetsDest 'databases'
                                if (-not (Test-Path -LiteralPath $dbDest)) {
                                    New-Item -ItemType Directory -Path $dbDest -Force | Out-Null
                                }
                                Get-ChildItem -LiteralPath $_.FullName -Force |
                                    Where-Object { $_.Name -ne 'backups' } |
                                    ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $dbDest -Recurse -Force }
                            } else {
                                Copy-Item -LiteralPath $_.FullName -Destination $assetsDest -Recurse -Force
                            }
                        }
                    } else {
                        Copy-Item -LiteralPath $_.FullName -Destination $InstallDir -Recurse -Force
                    }
                }
            $reportsDir = Join-Path $InstallDir 'reports'
            if (-not (Test-Path -LiteralPath $reportsDir)) {
                New-Item -ItemType Directory -Path $reportsDir -Force | Out-Null
            }
        }
    }
    $pendingMarker = Join-Path $InstallDir '.xravm13-uninstall-pending'
    if (Test-Path -LiteralPath $pendingMarker) {
        Remove-Item -LiteralPath $pendingMarker -Force -ErrorAction SilentlyContinue
    }
    $MainScript = Join-Path $InstallDir 'XRAVM13.ps1'
    if (-not (Test-Path -LiteralPath $MainScript)) {
        throw "XRAVM13.ps1 não encontrado em $InstallDir. Extraia o pacote completo e rode o instalador de dentro da pasta."
    }
    if (-not (Test-Path -LiteralPath (Join-Path $InstallDir 'assets\databases\xravm13.json'))) {
        throw "assets\databases\xravm13.json não encontrado em $InstallDir. O pacote está incompleto; baixe/extraia de novo."
    }

    Get-ChildItem -LiteralPath $InstallDir -File -Recurse |
        ForEach-Object { try { Unblock-File -LiteralPath $_.FullName -ErrorAction SilentlyContinue } catch {} }
    Write-Step '  ✓ Arquivos desbloqueados (Mark of the Web removido)' 'DarkGray'
    foreach ($d in @('assets\databases', 'reports')) {
        $path = Join-Path $InstallDir $d
        if (-not (Test-Path -LiteralPath $path)) { New-Item -ItemType Directory -Path $path -Force | Out-Null }
    }
    Write-Step '  ✓ Pastas assets\databases\ e reports\ prontas' 'DarkGray'

    $shell = Get-BestShell
    if ($InstallPowerShell7 -and -not (Get-Command pwsh -ErrorAction SilentlyContinue)) {
        $winget = Get-Command winget -ErrorAction SilentlyContinue
        if (-not $winget) {
            Write-Step '  ⚠︎ winget não encontrado; seguindo com o Windows PowerShell 5.1 (suportado).' 'Yellow'
        } else {
            Write-Step '  Instalando PowerShell 7 via winget (silencioso)...' 'Cyan'
            & winget install --id Microsoft.PowerShell --exact --source winget --silent `
                --accept-package-agreements --accept-source-agreements --disable-interactivity
            if ($LASTEXITCODE -ne 0) {
                Write-Step "  ⚠︎ winget retornou $LASTEXITCODE; seguindo com o shell atual." 'Yellow'
            }
            $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
                        [Environment]::GetEnvironmentVariable('Path', 'User')
            $shell = Get-BestShell
        }
    }
    if (-not $shell) {
        throw 'Nenhum PowerShell encontrado (nem pwsh, nem powershell). Instale o PowerShell 7 pela Microsoft Store ou rode com -InstallPowerShell7 em uma máquina com winget.'
    }
    Write-Step "  ✓ Shell: $($shell.Name)" 'DarkGray'

    $shimPath = ''
    if (-not $NoShim) {
        $windowsApps = Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps'
        try {
            if (-not (Test-Path -LiteralPath $windowsApps)) {
                New-Item -ItemType Directory -Path $windowsApps -Force | Out-Null
            }
            $shimPath = Join-Path $windowsApps 'xravm13.cmd'
            $shim = @(
                '@echo off'
                'setlocal'
                'where pwsh >nul 2>nul'
                'if %ERRORLEVEL%==0 ('
                "  pwsh -NoProfile -ExecutionPolicy Bypass -File `"$MainScript`" %*"
                ') else ('
                "  powershell -NoProfile -ExecutionPolicy Bypass -File `"$MainScript`" %*"
                ')'
                'exit /b %ERRORLEVEL%'
            )
            $shim | Set-Content -LiteralPath $shimPath -Encoding ASCII
            $aliasPath = Join-Path $windowsApps 'xm13.cmd'
            $shim | Set-Content -LiteralPath $aliasPath -Encoding ASCII
            Write-Step "  ✓ Comando global criado: xravm13 (apelido curto: xm13)" 'DarkGray'
        } catch {
            Write-Step "  ⚠︎ Não consegui criar o shim global ($($_.Exception.Message)). Use .\XRAVM13.ps1 na pasta." 'Yellow'
            $shimPath = ''
        }
    }

    $shortcutPath = ''
    if (-not $NoShortcut) {
        try {
            $programs = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'
            $shortcutPath = Join-Path $programs 'XRAVM13.lnk'
            $ws = New-Object -ComObject WScript.Shell
            $lnk = $ws.CreateShortcut($shortcutPath)
            $lnk.TargetPath = $env:ComSpec
            $lnk.Arguments = "/k `"$($shell.Exe)`" -NoProfile -ExecutionPolicy Bypass -File `"$MainScript`""
            $lnk.WorkingDirectory = $InstallDir
            $lnk.Description = 'XRAVM13 - OSINT por username (PowerShell)'
            $lnk.IconLocation = "$env:SystemRoot\System32\shell32.dll,13"
            $lnk.Save()
            Write-Step '  ✓ Atalho no Menu Iniciar: XRAVM13' 'DarkGray'
        } catch {
            Write-Step "  ⚠︎ Atalho não criado ($($_.Exception.Message))." 'Yellow'
            $shortcutPath = ''
        }
    }

    if ($WithDatabases) {
        Write-Step '  Bases já incluídas no pacote; validando sem download...' 'Cyan'
        & $shell.Exe -NoProfile -ExecutionPolicy Bypass -File $MainScript -ValidateDatabase -NoBootstrap -Quiet
        if ($LASTEXITCODE -ne 0) { throw 'Validação da base incluída falhou.' }
        Write-Step '  ✓ Base incluída validada' 'DarkGray'
    }

    Write-Step '  Verificando a instalação...' 'Cyan'
    & $shell.Exe -NoProfile -ExecutionPolicy Bypass -File $MainScript -Doctor
    if ($LASTEXITCODE -ne 0) { throw 'Bootstrap (-Doctor) reportou problema. Veja as linhas ⚠︎ acima.' }
    if (-not $SkipSelfTest) {
        & $shell.Exe -NoProfile -ExecutionPolicy Bypass -File $MainScript -SelfTest -Quiet
        if ($LASTEXITCODE -ne 0) { throw 'SelfTest falhou. Não use a ferramenta até investigar.' }
        Write-Step '  ✓ SelfTest offline aprovado' 'DarkGray'
    }

    $record = [ordered]@{
        tool = $ToolName; installedAt = (Get-Date).ToString('o')
        installDir = $InstallDir; shell = $shell.Exe; shim = $shimPath
        sourceDir = $(if ($RecordedSourceDir) {
            [IO.Path]::GetFullPath($RecordedSourceDir).TrimEnd('\')
        } else { $SourceDir })
        shortcut = $shortcutPath
        scriptSha256 = (Get-FileHash -LiteralPath $MainScript -Algorithm SHA256).Hash.ToLowerInvariant()
        sitesSha256 = (Get-FileHash -LiteralPath (Join-Path $InstallDir 'assets\databases\xravm13.json') -Algorithm SHA256).Hash.ToLowerInvariant()
        note = 'Desinstalar: xravm13 del (pede APAGAR e remove comandos, atalho e pasta).'
    }
    $record | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $InstallDir '.xravm13-install.json') -Encoding UTF8

    Write-Step ''
    Write-Step '  Instalação concluída. Zero dependências instaladas no sistema.' 'Green'
    Write-Step '  Jeito mais fácil de abrir: dois cliques em run.cmd, na pasta da ferramenta.' 'Cyan'
    Write-Step '  Ou comece assim, de qualquer pasta:' 'Cyan'
    if ($shimPath) {
        Write-Step '    xravm13 -DryRun ravenastar   (ou o apelido curto: xm13 -DryRun ravenastar)'
        Write-Step '    xravm13 ravenastar'
        Write-Step '    xravm13 ravenastar -Base Tudo -Top 500 -Calibrate'
    } else {
        Write-Step "    cd `"$InstallDir`""
        Write-Step '    .\XRAVM13.ps1 -DryRun ravenastar'
    }
    Write-Step ''
} catch {
    Write-Step ''
    Write-Step "  ERRO NA INSTALAÇÃO: $($_.Exception.Message)" 'Red'
    Write-Step '  Nada foi alterado além do relatado acima.' 'DarkGray'
    exit 1
}
