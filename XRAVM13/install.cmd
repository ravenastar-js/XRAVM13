@echo off
chcp 65001 >nul
set "XRAVM13_UTF8=1"
setlocal
title ⌕ XRAVM13
if not exist "%~dp0scripts\install.ps1" (
  echo.
  echo   ✖ Arquivos da ferramenta não encontrados ao lado do install.cmd.
  echo     Extraia o ZIP inteiro antes de instalar, sem rodar de dentro dele.
  echo.
  pause
  exit /b 1
)
set "DEST=%LOCALAPPDATA%\XRAVM13"
if exist "%DEST%\.xravm13-uninstall-pending" del /q "%DEST%\.xravm13-uninstall-pending" >nul 2>nul
if /i "%~dp0"=="%DEST%\" goto run
echo.
echo   ⌕ xravm13 · instalando em %DEST%
robocopy "%~dp0." "%DEST%" /E /NFL /NDL /NJH /NJS /NP /XD reports >nul
if %ERRORLEVEL% GEQ 8 (
  echo   ✖ Falha ao copiar para %DEST%.
  pause
  exit /b 1
)
if not exist "%DEST%\reports" mkdir "%DEST%\reports"
:run
where pwsh >nul 2>nul
if %ERRORLEVEL%==0 (
  pwsh -NoProfile -ExecutionPolicy Bypass -File "%DEST%\scripts\install.ps1" -RecordedSourceDir "%~dp0." %*
) else (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%DEST%\scripts\install.ps1" -RecordedSourceDir "%~dp0." %*
)
set CODE=%ERRORLEVEL%
echo.
if %CODE%==0 (
  echo   ✓ XRAVM13 instalada em %DEST%
  echo     Abra um novo terminal e rode: xravm13 ravenastar
) else (
  echo   ✖ A instalação terminou com erro %CODE%. Veja a mensagem acima.
)
pause
exit /b %CODE%
