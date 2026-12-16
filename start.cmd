@echo off
chcp 65001 >nul
title resume-kit
cd /d "%~dp0"
rem 1) One-time setup (Python, packages, tectonic). Reruns if anything is missing.
set NEED_SETUP=
if not exist "%~dp0bin\python.cmd" set NEED_SETUP=1
if not exist "%~dp0bin\tectonic.exe" set NEED_SETUP=1
if not defined NEED_SETUP call "%~dp0bin\python.cmd" -c "import openpyxl" >nul 2>&1 || set NEED_SETUP=1
if defined NEED_SETUP (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup-windows.ps1"
  if errorlevel 1 (
    echo.
    echo Setup failed. Send a photo of the messages above to the person helping you.
    pause
    exit /b 1
  )
)
rem 2) agy, installed if missing.
where agy >nul 2>nul
if errorlevel 1 (
  echo Installing Antigravity CLI from antigravity.google ...
  powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12; irm https://antigravity.google/cli/install.ps1 | iex"
  if errorlevel 1 (
    echo.
    echo Could not install Antigravity. Send a photo of the messages above to the person helping you.
    pause
    exit /b 1
  )
  where agy >nul 2>nul
  if errorlevel 1 (
    echo Antigravity is installed. Close this window and double-click start.cmd again.
    pause
    exit /b 0
  )
)
rem 3) The resume session. Permission prompts are off ONLY here, for setup and
rem    questions. AGENTS.md forbids browsing, form filling and network commands
rem    in this session. Job applications happen in a normal agy session.
set RESUME_KIT_BYPASS=1
call agy --dangerously-skip-permissions -i "Use the kjk-resume skill. Set up my resume kit if it is not set up yet, then ask me the open questions."
if errorlevel 1 pause
