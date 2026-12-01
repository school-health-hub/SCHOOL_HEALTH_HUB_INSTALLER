@echo off
setlocal
start "" powershell.exe -NoProfile -STA -WindowStyle Hidden -File "%~dp0Wizard.ps1"
