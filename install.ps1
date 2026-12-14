# resume-kit installer for Windows. One command, no admin rights:
#   irm https://raw.githubusercontent.com/JasonJosephIT/resume-kit/main/install.ps1 | iex
# Installs into C:\Users\<you>\resume-kit (outside OneDrive, so your me\ data
# never syncs to the cloud). Updates code only; your me\ folder is never touched.
# Then opens a NEW window (start.cmd) that runs setup and the question interview.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
$Kit = Join-Path $env:USERPROFILE 'resume-kit'
$Zip = Join-Path $env:TEMP 'resume-kit.zip'
$Tmp = Join-Path $env:TEMP 'resume-kit-extract'

Write-Host "Downloading resume-kit into $Kit ..."
Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/JasonJosephIT/resume-kit/archive/refs/heads/main.zip' -OutFile $Zip
if (Test-Path $Tmp) { Remove-Item $Tmp -Recurse -Force }
Expand-Archive -LiteralPath $Zip -DestinationPath $Tmp -Force
robocopy (Join-Path $Tmp 'resume-kit-main') $Kit /E /NFL /NDL /NJH /NJS /NC /NS /NP | Out-Null
if ($LASTEXITCODE -ge 8) { throw "Could not copy the kit into $Kit (robocopy exit $LASTEXITCODE)." }
Remove-Item $Zip -Force; Remove-Item $Tmp -Recurse -Force

Write-Host 'Opening the resume-kit window...'
Start-Process -FilePath (Join-Path $Kit 'start.cmd') -WorkingDirectory $Kit
Write-Host "Done. Continue in the new window titled 'resume-kit'. You can close this one."
