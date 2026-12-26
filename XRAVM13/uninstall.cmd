@echo off
chcp 65001 >nul
title ⌕ XRAVM13
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\uninstall.ps1" -RemoveAll %*
pause
