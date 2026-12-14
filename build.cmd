@echo off
rem Rebuild all four resumes (PDF + DOCX) from me\facts.yml.
cd /d "%~dp0"
py -3 make_resumes.py || python make_resumes.py
start "" "%~dp0me\resumes"
pause
