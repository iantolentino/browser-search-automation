param([string]$DownloadRoot)

$ErrorActionPreference = 'Stop'

$projectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$tempEnv = Join-Path ([System.IO.Path]::GetTempPath()) ("bing-rewards-" + [guid]::NewGuid().ToString('N'))
$cleanupMarker = Join-Path $tempEnv 'cleanup_delegated'
$venvPython = Join-Path $tempEnv 'Scripts\python.exe'
$exitCode = 1

try {
    $launcher = Get-Command py -ErrorAction SilentlyContinue
    if ($launcher) {
        & $launcher.Source -3 -c "import tkinter" 2>$null
        if ($LASTEXITCODE -ne 0) {
            throw 'Python 3 with Tkinter is required. Install Python 3 with Tcl/Tk support, then try again.'
        }
        & $launcher.Source -3 -m venv $tempEnv
        if ($LASTEXITCODE -ne 0) { throw 'Could not create a temporary Python environment.' }
    } else {
        $launcher = Get-Command python -ErrorAction SilentlyContinue
        if (-not $launcher) { throw 'Python 3 is required. Install Python 3 and make it available in PATH.' }
        & $launcher.Source -c "import tkinter" 2>$null
        if ($LASTEXITCODE -ne 0) {
            throw 'Python 3 with Tkinter is required. Install Python 3 with Tcl/Tk support, then try again.'
        }
        & $launcher.Source -m venv $tempEnv
        if ($LASTEXITCODE -ne 0) { throw 'Could not create a temporary Python environment.' }
    }

    & $venvPython -m pip install --disable-pip-version-check --no-cache-dir -r (Join-Path $projectDir 'requirements.txt')
    if ($LASTEXITCODE -ne 0) { throw 'Package installation failed.' }

    $env:PYTHONDONTWRITEBYTECODE = '1'
    $env:BING_REWARDS_TEMP_DIR = $tempEnv
    if ($DownloadRoot) { $env:BING_REWARDS_DOWNLOAD_DIR = $DownloadRoot }
    & $venvPython (Join-Path $projectDir 'bing_rewards_automation.py')
    $exitCode = $LASTEXITCODE
} catch {
    Write-Error $_
    $exitCode = 1
} finally {
    if ((Test-Path -LiteralPath $tempEnv) -and -not (Test-Path -LiteralPath $cleanupMarker)) {
        Remove-Item -LiteralPath $tempEnv -Recurse -Force -ErrorAction SilentlyContinue
    }
    if ($DownloadRoot -and (Test-Path -LiteralPath $DownloadRoot) -and -not (Test-Path -LiteralPath (Join-Path $DownloadRoot 'cleanup_delegated'))) {
        Remove-Item -LiteralPath $DownloadRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}

exit $exitCode
