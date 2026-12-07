# Browser Search Automation

A small Python desktop app that automates browser searches using randomized queries. The terminal launchers fetch the current source, set up the required Python packages temporarily, start the app, and remove the downloaded files and temporary environment when it exits.

## Requirements

- Python 3.10 or later
- Tkinter included with Python
- Internet access

On macOS, install a Python distribution that includes Tkinter, such as the official Python installer. macOS may also ask you to allow Terminal to control your computer under **System Settings → Privacy & Security → Accessibility**.

## Run from a terminal without cloning the repo

### Windows

Open PowerShell and paste this command. It downloads the current `main` branch to a temporary folder, then runs the downloaded PowerShell launcher:

```powershell
$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; $d=Join-Path $env:TEMP ('bing-rewards-source-'+[guid]::NewGuid().ToString('N')); New-Item -ItemType Directory -Path $d | Out-Null; try { Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/iantolentino/browser-search-automatio/archive/refs/heads/main.zip' -OutFile (Join-Path $d 'repo.zip'); Expand-Archive -LiteralPath (Join-Path $d 'repo.zip') -DestinationPath $d; & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $d 'Bingauto-main\run_windows.ps1') -DownloadRoot $d; if ($LASTEXITCODE -ne 0) { throw 'Bing Rewards launcher failed.' } } finally { if ((Test-Path -LiteralPath $d) -and -not (Test-Path -LiteralPath (Join-Path $d 'cleanup_delegated'))) { Remove-Item -LiteralPath $d -Recurse -Force -ErrorAction SilentlyContinue } }
```

The downloaded launcher uses Python's `py` launcher (`py -3`) when available, or falls back to `python`.

### macOS

Open Terminal and paste this command. It downloads the current `main` branch and runs the downloaded launcher:

```sh
(
  set -eu
  d=$(mktemp -d "${TMPDIR:-/tmp}/bing-rewards-source-XXXXXX")
  trap '[ -e "$d/cleanup_delegated" ] || rm -rf "$d"' EXIT
  curl -fsSL 'https://github.com/iantolentino/browser-search-automatio/archive/refs/heads/main.zip' -o "$d/repo.zip"
  unzip -q "$d/repo.zip" -d "$d"
  BING_REWARDS_DOWNLOAD_DIR="$d" sh "$d/Bingauto-main/run_mac.sh"
)
```

The terminal stays open while the app is running. When you click the app window's **X**, a “Cleaning temporary files…” dialog stays open while the temporary Python environment and downloaded source archive are removed. No packages or pip download cache are kept in your normal Python environment.

## Run from a cloned repo

From the project folder, run `.\run_windows.bat` in PowerShell or `sh ./run_mac.sh` in Terminal.

## Notes

- The app opens new browser tabs and types search queries. Keep the intended browser available and follow any browser or service rules that apply.
- The default search count is 30 and can be changed in the app window.
- If the computer is powered off or the cleanup dialog is forcibly closed, the operating system may interrupt cleanup.

## License

MIT License.
