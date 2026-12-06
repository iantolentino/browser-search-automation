import os
import shutil
import sys
import tempfile
import time
import tkinter as tk
from tkinter import ttk


def process_is_running(pid):
    if sys.platform == "win32":
        import ctypes
        from ctypes import wintypes

        kernel32 = ctypes.WinDLL("kernel32", use_last_error=True)
        kernel32.OpenProcess.argtypes = (wintypes.DWORD, wintypes.BOOL, wintypes.DWORD)
        kernel32.OpenProcess.restype = wintypes.HANDLE
        kernel32.WaitForSingleObject.argtypes = (wintypes.HANDLE, wintypes.DWORD)
        kernel32.WaitForSingleObject.restype = wintypes.DWORD
        kernel32.CloseHandle.argtypes = (wintypes.HANDLE,)
        kernel32.CloseHandle.restype = wintypes.BOOL
        handle = kernel32.OpenProcess(0x00100000, False, pid)  # SYNCHRONIZE
        if not handle:
            return False
        try:
            return kernel32.WaitForSingleObject(handle, 0) == 0x00000102  # WAIT_TIMEOUT
        finally:
            kernel32.CloseHandle(handle)

    try:
        os.kill(pid, 0)
        return True
    except ProcessLookupError:
        return False
    except PermissionError:
        return True


def main():
    if len(sys.argv) != 4:
        return 2
    temp_dir = os.path.abspath(sys.argv[1])
    parent_pid = int(sys.argv[2])
    download_dir = os.path.abspath(sys.argv[3]) if sys.argv[3] else None
    temp_root = os.path.normcase(os.path.abspath(tempfile.gettempdir()))

    def is_managed_temp(path, prefix):
        return (
            os.path.normcase(os.path.dirname(path)) == temp_root
            and os.path.basename(path).startswith(prefix)
        )

    if not is_managed_temp(temp_dir, "bing-rewards"):
        return 2
    if download_dir and not is_managed_temp(download_dir, "bing-rewards-source-"):
        return 2

    window = tk.Tk()
    window.title("Cleaning files")
    window.resizable(False, False)
    window.attributes("-topmost", True)
    window.protocol("WM_DELETE_WINDOW", lambda: None)
    ttk.Label(window, text="Cleaning temporary files…", padding=(28, 22)).pack()
    window.update_idletasks()
    x = (window.winfo_screenwidth() - window.winfo_width()) // 2
    y = (window.winfo_screenheight() - window.winfo_height()) // 2
    window.geometry(f"+{x}+{y}")
    window.update()

    def check_and_clean():
        if process_is_running(parent_pid):
            window.after(100, check_and_clean)
            return
        for path in (temp_dir, download_dir):
            while path and os.path.exists(path):
                try:
                    shutil.rmtree(path)
                except OSError:
                    time.sleep(0.1)
        window.destroy()

    window.after(100, check_and_clean)
    window.mainloop()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
