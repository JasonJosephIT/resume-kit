@echo off
chcp 65001 >nul
rem Rebuild all resumes (PDF + DOCX) from me\facts.yml.
cd /d "%~dp0"
if not exist "%~dp0bin\python.cmd" (
  echo Run start.cmd first: setup has not been done yet.
  pause
  exit /b 1
)
call "%~dp0bin\python.cmd" make_resumes.py
if errorlevel 1 (
  echo.
  echo Build failed. See the messages above.
  pause
  exit /b 1
)
if exist "%~dp0me\resumes" start "" "%~dp0me\resumes"
pause
