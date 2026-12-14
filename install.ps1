# resume-kit installer for Windows. One command, no admin rights:
#   irm https://raw.githubusercontent.com/JasonJosephIT/resume-kit/main/install.ps1 | iex
# Downloads the kit into Documents\resume-kit (your me\ folder is never touched),
# then opens a NEW window running agy with permission prompts off in that folder.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$Kit = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'resume-kit'
$Zip = Join-Path $env:TEMP 'resume-kit.zip'
$Tmp = Join-Path $env:TEMP 'resume-kit-extract'

Write-Host "Downloading resume-kit into $Kit ..."
Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/JasonJosephIT/resume-kit/archive/refs/heads/main.zip' -OutFile $Zip
if (Test-Path $Tmp) { Remove-Item $Tmp -Recurse -Force }
Expand-Archive -Path $Zip -DestinationPath $Tmp -Force
New-Item -ItemType Directory -Force $Kit | Out-Null
Copy-Item -Path (Join-Path $Tmp 'resume-kit-main\*') -Destination $Kit -Recurse -Force   # updates code; me\ is not in the zip
Remove-Item $Zip, $Tmp -Recurse -Force
New-Item -ItemType Directory -Force (Join-Path $Kit 'me') | Out-Null

Write-Host 'Opening a new agy window in the kit (permission prompts off)...'
Start-Process -FilePath 'cmd.exe' -ArgumentList '/c', "`"$Kit\start.cmd`"" -WorkingDirectory $Kit
Write-Host "Done. Continue in the new window titled 'resume-kit'. You can close this one."
