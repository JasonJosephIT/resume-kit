@echo off
title resume-kit
rem Opens agy in this folder with permission prompts off and starts the kjk-resume skill.
rem RESUME_KIT_BYPASS tells the agent it is the bypass session (see AGENTS.md).
cd /d "%~dp0"
where agy >nul 2>nul
if errorlevel 1 (
  echo Installing Antigravity CLI from antigravity.google ...
  powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://antigravity.google/cli/install.ps1 | iex"
  where agy >nul 2>nul
  if errorlevel 1 (
    echo Antigravity is installed. Close this window and double-click start.cmd again.
    pause
    exit /b 0
  )
)
set RESUME_KIT_BYPASS=1
agy --dangerously-skip-permissions -i "Use the kjk-resume skill. Set up my resume kit if it is not set up yet, then ask me the open questions."
