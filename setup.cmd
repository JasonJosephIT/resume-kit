@echo off
rem One-time setup: installs Python, tectonic and packages, then builds the resumes.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup-windows.ps1"
pause
