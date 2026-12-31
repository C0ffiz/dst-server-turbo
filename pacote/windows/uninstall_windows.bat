@echo off
rem Removes the accelerated engine and puts back what was there before.
powershell -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0install.ps1" -Folder "%~1" -Uninstall
if errorlevel 2 pause
