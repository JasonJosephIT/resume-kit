# One-time setup for resume-kit on Windows 10/11. No admin rights needed
# (except the Microsoft VC++ runtime, only if tectonic needs it).
# Installs: Python 3.12 (per-user, winget) if missing; pyyaml, python-docx, pypdf, openpyxl;
# tectonic 0.17.0 (LaTeX engine, ~22 MB, SHA-256 checked) into .\bin.
# Writes bin\python.cmd pointing at the exact Python, so later steps work even
# before Windows refreshes PATH.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
# Python and PowerShell must agree on UTF-8, or a non-ASCII user name breaks the Python path.
$env:PYTHONUTF8 = '1'
try { [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch {}
$Kit = Split-Path -Parent $MyInvocation.MyCommand.Path
$Bin = Join-Path $Kit 'bin'
New-Item -ItemType Directory -Force $Bin | Out-Null
Set-Location $Kit

function Step($msg) { Write-Host "`n== $msg" -ForegroundColor Cyan }

# ---- 1. Python ----
Step 'Python'
function Find-Python {
    # Native stderr must not abort setup under 'Stop' in Windows PowerShell 5.1.
    $ErrorActionPreference = 'Continue'
    $probe = 'import sys; assert sys.version_info >= (3, 8); print(sys.executable)'
    foreach ($c in @('py', 'python')) {
        $cmd = Get-Command $c -ErrorAction SilentlyContinue
        if ($cmd -and $cmd.Source -notlike '*WindowsApps*') {
            $pyArgs = if ($c -eq 'py') { @('-3', '-c', $probe) } else { @('-c', $probe) }
            $out = & $c @pyArgs 2>$null
            if ($LASTEXITCODE -eq 0 -and $out) { return ($out | Select-Object -Last 1).ToString().Trim() }
        }
    }
    # Fresh winget install: not on this window's PATH yet. Pick the newest 3.x.
    $guess = Get-ChildItem "$env:LOCALAPPDATA\Programs\Python\Python3*\python.exe" -ErrorAction SilentlyContinue |
        Sort-Object { if ($_.Directory.Name -match 'Python3(\d+)') { [int]$Matches[1] } else { 0 } } -Descending |
        Select-Object -First 1
    if ($guess) { return $guess.FullName }
    return $null
}
$py = Find-Python
if (-not $py) {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        throw 'Python is missing and winget is not available. Install Python 3.12 from https://www.python.org/downloads/windows/ (tick "Add to PATH"), then run start.cmd again.'
    }
    Write-Host 'Installing Python 3.12 for this user (winget)...'
    winget install --id Python.Python.3.12 --source winget --scope user --silent --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) { throw "winget could not install Python (exit $LASTEXITCODE)." }
    $py = Find-Python
    if (-not $py) { throw 'Python installed, but it cannot be found yet. Close this window and double-click start.cmd again.' }
}
Write-Host "Using $py"

# ---- 2. Python packages ----
Step 'Python packages'
$inVenv = (& $py -c 'import sys;print(int(sys.prefix != sys.base_prefix))').Trim()
$pipArgs = @('-m', 'pip', 'install', '--quiet', '--disable-pip-version-check')
if ($inVenv -ne '1') { $pipArgs += '--user' }
$pipArgs += @('pyyaml', 'python-docx', 'pypdf', 'openpyxl')
& $py @pipArgs
if ($LASTEXITCODE) { throw 'pip install failed (check the internet connection).' }

# ---- 3. tectonic (LaTeX engine) ----
Step 'tectonic (LaTeX engine)'
$Ver = '0.17.0'
$File = "tectonic-$Ver-x86_64-pc-windows-msvc.zip"
$Sha = 'f61ce51f0b0ade1015b7de7ef368541c5424e9756ecbd0d7af97d6d48030845f'   # official release asset
$Url = "https://github.com/tectonic-typesetting/tectonic/releases/download/tectonic%40$Ver/$File"
$Exe = Join-Path $Bin 'tectonic.exe'
if ($env:PROCESSOR_ARCHITECTURE -ne 'AMD64') {
    Write-Warning "This PC is $env:PROCESSOR_ARCHITECTURE. tectonic is x64-only; it runs under emulation on Windows 11 ARM, not on Windows 10 ARM."
}
if (Test-Path $Exe) {
    Write-Host "Already installed: $Exe"
} else {
    $zip = Join-Path $env:TEMP $File
    Write-Host "Downloading $File (~22 MB) from the official tectonic GitHub release..."
    Invoke-WebRequest -Uri $Url -OutFile $zip -UseBasicParsing
    $got = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
    if ($got -ne $Sha) { Remove-Item $zip -Force; throw "Checksum mismatch for $File (got $got). Not installing." }
    Expand-Archive -LiteralPath $zip -DestinationPath $Bin -Force
    Remove-Item $zip -Force
}
& $Exe --version
if ($LASTEXITCODE) {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        throw 'tectonic needs the Microsoft Visual C++ runtime: install https://aka.ms/vs/17/release/vc_redist.x64.exe, then run start.cmd again.'
    }
    Write-Host 'tectonic needs the Microsoft Visual C++ runtime (Windows may ask for permission)...'
    winget install --id Microsoft.VCRedist.2015+.x64 --source winget --architecture x64 --silent --accept-package-agreements --accept-source-agreements
    & $Exe --version
    if ($LASTEXITCODE) { throw 'tectonic still does not start. Tell the person helping you.' }
}

# ---- 4. Python shim (written last: start.cmd treats it as "setup done") ----
# UTF-8 without BOM so a non-ASCII user name survives; cmd switches to UTF-8 first.
[IO.File]::WriteAllText((Join-Path $Bin 'python.cmd'), "@echo off`r`nchcp 65001 >nul`r`nset PYTHONUTF8=1`r`n`"$py`" %*`r`n", (New-Object System.Text.UTF8Encoding($false)))

# ---- 5. First build, only if the facts file is already in place ----
Step 'First build'
if (Test-Path (Join-Path $Kit 'me\facts.yml')) {
    & $py (Join-Path $Kit 'make_resumes.py')
    if ($LASTEXITCODE) { throw 'The first build failed; see the messages above.' }
    Write-Host "`nSetup done. Your resumes are in: $(Join-Path $Kit 'me\resumes')" -ForegroundColor Green
} else {
    Write-Host 'Setup done. No me\facts.yml yet, so no resumes were built.' -ForegroundColor Green
}
