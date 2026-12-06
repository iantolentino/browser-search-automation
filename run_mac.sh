#!/bin/sh
set -eu

PROJECT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
TEMP_ENV=$(mktemp -d "${TMPDIR:-/tmp}/bing-rewards-XXXXXX")

cleanup() {
    if [ ! -e "$TEMP_ENV/cleanup_delegated" ]; then
        rm -rf -- "$TEMP_ENV"
    fi
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

if ! command -v python3 >/dev/null 2>&1; then
    echo "Python 3 is required. Install Python 3 with Tkinter support, then try again." >&2
    exit 1
fi

if ! python3 -c 'import tkinter' >/dev/null 2>&1; then
    echo "Python 3 with Tkinter is required. Install a Python 3 distribution that includes Tkinter, then try again." >&2
    exit 1
fi

python3 -m venv "$TEMP_ENV/venv"
"$TEMP_ENV/venv/bin/python" -m pip install --disable-pip-version-check --no-cache-dir -r "$PROJECT_DIR/requirements.txt"
export PYTHONDONTWRITEBYTECODE=1
BING_REWARDS_TEMP_DIR="$TEMP_ENV"
export BING_REWARDS_TEMP_DIR
BING_REWARDS_DOWNLOAD_DIR=${BING_REWARDS_DOWNLOAD_DIR:-}
export BING_REWARDS_DOWNLOAD_DIR
"$TEMP_ENV/venv/bin/python" "$PROJECT_DIR/bing_rewards_automation.py"
