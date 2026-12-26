@echo off
chcp 65001 >nul
title ⌕ XRAVM13
set "XRAVM13_HOME=%~dp0"
set "XRAVM13_UTF8=1"
set "XRAVM13_VIA=comando"
where pwsh >nul 2>nul
if %ERRORLEVEL%==0 goto pwsh
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0XRAVM13.ps1" %*
exit /b %ERRORLEVEL%
:pwsh
pwsh -NoProfile -ExecutionPolicy Bypass -File "%~dp0XRAVM13.ps1" %*
exit /b %ERRORLEVEL%
