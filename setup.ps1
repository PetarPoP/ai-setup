# Prepare a Windows computer, then run install.sh. Safe to run again.
#   powershell -ExecutionPolicy Bypass -File setup.ps1         web work
#   powershell -ExecutionPolicy Bypass -File setup.ps1 -Iot    also ESP32 tools
param([switch]$Iot)
$ErrorActionPreference = 'Stop'
$bin = Join-Path $env:USERPROFILE '.local\bin'

function Update-Path {
    $env:Path = $bin + ';' + [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
}
function Test-Tool($name) { [bool](Get-Command $name -ErrorAction SilentlyContinue) }
function Install-Tool($name, $id) {
    if (Test-Tool $name) { Write-Host "  OK   $name"; return }
    Write-Host "  +    $name ($id)"
    winget install --id $id -e --source winget --accept-source-agreements --accept-package-agreements
    Update-Path
    if (-not (Test-Tool $name)) { throw "$name did not install. Open a new PowerShell window and run setup.ps1 again." }
}

Write-Host 'Tools'
New-Item -ItemType Directory -Force $bin | Out-Null
$user = [Environment]::GetEnvironmentVariable('Path', 'User')
if (($user -split ';') -notcontains $bin) {
    # First in the list, so that the Microsoft Store "python3" stub does not win.
    [Environment]::SetEnvironmentVariable('Path', "$bin;$user", 'User')
    Write-Host '  +    .local\bin on PATH'
}
Update-Path
Install-Tool git Git.Git
Install-Tool jq jqlang.jq
Install-Tool gh GitHub.cli
Install-Tool node OpenJS.NodeJS.LTS
if ($Iot) { Install-Tool uv astral-sh.uv }

$gitRoot = Split-Path (Split-Path (Get-Command git).Source)
$bash = Join-Path $gitRoot 'bin\bash.exe'
if (-not (Test-Path $bash)) { $bash = Join-Path $env:ProgramFiles 'Git\bin\bash.exe' }
if (-not (Test-Path $bash)) { throw 'Git Bash not found. Install Git for Windows from git-scm.com.' }

# loadout calls "python3". Windows often has only "python", or a stub that opens the Store.
# The test text has no double quotes: Windows PowerShell 5 drops them on the way to bash.
& $bash -c 'python3 -c pass >/dev/null 2>&1'
if ($LASTEXITCODE -ne 0) {
    & $bash -c 'python -c pass >/dev/null 2>&1'
    if ($LASTEXITCODE -ne 0) {
        Write-Host '  +    python'
        winget install --id Python.Python.3.13 -e --source winget --accept-source-agreements --accept-package-agreements --override '/quiet InstallAllUsers=0 PrependPath=1'
        Update-Path
    }
    [IO.File]::WriteAllText((Join-Path $bin 'python3'), "#!/usr/bin/env bash`nexec python `"`$@`"`n")
    & $bash -c 'python3 -c pass'
    if ($LASTEXITCODE -ne 0) { throw 'python3 does not start. Open a new PowerShell window and run setup.ps1 again.' }
}
Write-Host '  OK   python3'
& $bash -c 'python3 -c ''import win32ctypes'' 2>/dev/null || python3 -m pip install --user --quiet pywin32-ctypes'
if ($LASTEXITCODE -ne 0) { throw 'pywin32-ctypes did not install.' }
Write-Host '  OK   Credential Manager'

if (-not (Test-Tool claude)) {
    Write-Host '  +    Claude Code'
    Invoke-RestMethod https://claude.ai/install.ps1 | Invoke-Expression
    Update-Path
}
if (-not (Test-Tool claude)) { throw 'claude is not on PATH. Open a new PowerShell window and run setup.ps1 again.' }
Write-Host '  OK   claude'

if ($Iot -and -not (Test-Tool pio)) {
    Write-Host '  +    PlatformIO'
    uv tool install --python 3.12 platformio
    Update-Path
    if (-not (Test-Tool pio)) { throw 'PlatformIO did not install.' }
}

$install = (Join-Path $PSScriptRoot 'install.sh') -replace '\\', '/'
& $bash $install
exit $LASTEXITCODE
