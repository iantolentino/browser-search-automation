# Bing Rewards Automation

A small Python desktop app that automates Bing searches using randomized queries. The app is controlled in its window; the terminal launchers below set up its Python packages temporarily, start it, and remove the temporary environment when it exits.

## Requirements

- Python 3.10 or later
- Tkinter included with Python
- Internet access on the first launch (to install the packages into a temporary folder)

On macOS, install a Python distribution that includes Tkinter, such as the official Python installer. macOS may also ask you to allow the terminal app to control your computer under **System Settings → Privacy & Security → Accessibility**.

## Run from a terminal

### Windows

Open PowerShell or Command Prompt in the project folder and run:

```powershell
.\run_windows.bat
```

The launcher uses the Python `py` launcher (`py -3`) when available, or falls back to `python`.

### macOS

In Terminal, go to the project folder and run:

```sh
sh ./run_mac.sh
```

The terminal stays open while the app is running. When you click the app window’s **X**, a “Cleaning temporary files…” dialog appears and closes after the temporary Python environment is removed. No packages or pip download cache are kept in your normal Python environment.

## Run directly with Python

You can also set up a virtual environment yourself and install the packages listed in `requirements.txt`, then run `python bing_rewards_automation.py`.

## Notes

- The app opens new browser tabs and types search queries. Keep the intended browser available and follow any browser or service rules that apply to automated activity.
- The default search count is 30 and can be changed in the app window.
- If the computer is powered off or the cleanup dialog is forcibly closed, the operating system may interrupt cleanup.

## License

MIT License.
