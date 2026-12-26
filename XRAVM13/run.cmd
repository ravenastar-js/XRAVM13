@echo off
setlocal EnableExtensions
rem ============================================================
rem  XRAVM13 - inicializador rápido
rem  Dois cliques: abre o PowerShell do Windows já em UTF-8,
rem  na pasta da ferramenta e com a XRAVM13 em execução.
rem  A janela continua aberta ao terminar, para você rodar
rem  novos comandos (ex.: xravm13 -Help) sem reabrir nada.
rem
rem  Uso com argumentos (opcional):
rem    run.cmd -DryRun ravenastar
rem    run.cmd ravenastar -ScopeFile .\scope.json -Calibrate
rem ============================================================

rem Console em UTF-8 (acentos e símbolos corretos).
chcp 65001 >nul
title ⌕ XRAVM13
echo   ⌕ xravm13 · abrindo...

rem Trabalha sempre na pasta onde este arquivo está.
cd /d "%~dp0"

rem Avisa os scripts para usarem UTF-8 de ponta a ponta.
set "XRAVM13_UTF8=1"
set "XRAVM13_VIA=script"

rem Prefere o PowerShell do Windows (powershell.exe), que já vem
rem instalado; se ele não existir, usa o PowerShell 7 (pwsh.exe).
where powershell.exe >nul 2>nul
if not errorlevel 1 goto :powershell_do_windows

where pwsh.exe >nul 2>nul
if not errorlevel 1 goto :powershell_7

echo.
echo [ERRO] Nenhum PowerShell foi encontrado neste Windows.
echo Instale o PowerShell pela Microsoft Store ou rode install.cmd
echo com a opção -InstallPowerShell7 em uma máquina com winget.
echo.
pause
exit /b 1

:powershell_do_windows
powershell.exe -NoLogo -NoProfile -NoExit -ExecutionPolicy Bypass -File "%~dp0XRAVM13.ps1" %*
exit /b %ERRORLEVEL%

:powershell_7
pwsh.exe -NoLogo -NoProfile -NoExit -ExecutionPolicy Bypass -File "%~dp0XRAVM13.ps1" %*
exit /b %ERRORLEVEL%
