# One-time setup for the resume kit on Windows 10/11. No admin rights needed.
# Installs: Python 3.12 (per-user, via winget) if missing, Python packages
# (pyyaml, python-docx, pypdf), and tectonic 0.17.0 (LaTeX engine, ~22 MB)
# into .\bin, checked against its published SHA-256.
# Run: double-click setup.cmd   (or: powershell -ExecutionPolicy Bypass -File setup-windows.ps1)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$Kit = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Kit

function Step($msg) { Write-Host "`n== $msg" -ForegroundColor Cyan }

# ---- 1. Python ----
Step 'Python'
function Find-Python {
    foreach ($c in @('py', 'python')) {
        $cmd = Get-Command $c -ErrorAction SilentlyContinue
        if ($cmd -and $cmd.Source -notlike '*WindowsApps*') {
            $pyArgs = if ($c -eq 'py') { @('-3', '-c', 'import sys;print(sys.executable)') } else { @('-c', 'import sys;print(sys.executable)') }
            $exe = & $c @pyArgs 2>$null
            if ($LASTEXITCODE -eq 0 -and $exe) { return $exe.Trim() }
        }
    }
    $guess = Get-ChildItem "$env:LOCALAPPDATA\Programs\Python\Python3*\python.exe" -ErrorAction SilentlyContinue |
        Sort-Object FullName -Descending | Select-Object -First 1
    if ($guess) { return $guess.FullName }
    return $null
}
$py = Find-Python
if (-not $py) {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        throw 'Python is missing and winget is not available. Install Python 3.12 from https://www.python.org/downloads/windows/ (tick "Add to PATH"), then run setup again.'
    }
    Write-Host 'Installing Python 3.12 for this user (winget)...'
    winget install --id Python.Python.3.12 --scope user --silent --accept-package-agreements --accept-source-agreements
    $py = Find-Python
    if (-not $py) { throw 'Python installed, but this window cannot see it yet. Close this window and run setup.cmd again.' }
}
Write-Host "Using $py"

# ---- 2. Python packages ----
Step 'Python packages'
& $py -m pip install --user --quiet --disable-pip-version-check pyyaml python-docx pypdf
if ($LASTEXITCODE) { throw 'pip install failed (check the internet connection).' }

# ---- 3. tectonic (LaTeX engine) ----
Step 'tectonic (LaTeX engine)'
$Ver = '0.17.0'
$File = "tectonic-$Ver-x86_64-pc-windows-msvc.zip"
$Sha = 'f61ce51f0b0ade1015b7de7ef368541c5424e9756ecbd0d7af97d6d48030845f'   # same pin career-ops uses
$Url = "https://github.com/tectonic-typesetting/tectonic/releases/download/tectonic%40$Ver/$File"
$Bin = Join-Path $Kit 'bin'
$Exe = Join-Path $Bin 'tectonic.exe'
if (Test-Path $Exe) {
    Write-Host "Already installed: $Exe"
} else {
    if ($env:PROCESSOR_ARCHITECTURE -ne 'AMD64') { Write-Warning "This PC is $env:PROCESSOR_ARCHITECTURE; the x64 build runs under emulation on Windows on ARM." }
    New-Item -ItemType Directory -Force $Bin | Out-Null
    $zip = Join-Path $env:TEMP $File
    Write-Host "Downloading $File (~22 MB) from the official tectonic GitHub release..."
    Invoke-WebRequest -Uri $Url -OutFile $zip -UseBasicParsing
    $got = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
    if ($got -ne $Sha) { Remove-Item $zip -Force; throw "Checksum mismatch for $File (got $got). Not installing." }
    Expand-Archive -Path $zip -DestinationPath $Bin -Force
    Remove-Item $zip -Force
}
& $Exe --version
if ($LASTEXITCODE) {
    Write-Host 'tectonic did not start; installing the Microsoft Visual C++ runtime it needs...'
    winget install --id Microsoft.VCRedist.2015+.x64 --silent --accept-package-agreements --accept-source-agreements
    & $Exe --version
    if ($LASTEXITCODE) { throw 'tectonic still does not start. Tell the person helping you.' }
}

# ---- 4. First build (downloads LaTeX packages once, then works offline) ----
Step 'First build'
& $py (Join-Path $Kit 'make_resumes.py')
if ($LASTEXITCODE) { throw 'The first build failed; see the messages above.' }
Write-Host "`nSetup done. Your resumes are in: $(Join-Path $Kit 'me\resumes')" -ForegroundColor Green
Write-Host 'Next time, double-click build.cmd to rebuild them.'
