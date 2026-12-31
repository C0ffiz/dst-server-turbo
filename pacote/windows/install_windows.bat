@echo off
rem Installs the accelerated engine for Don't Starve Together. Double-click it, or drag the server's folder onto it.
powershell -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0install.ps1" -Folder "%~1"
if errorlevel 2 pause
