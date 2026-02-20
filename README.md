# AutoActiveWindows

A simple script that keeps Windows active to prevent the display from turning off or the system from entering Sleep mode. It uses the Windows API (`SetThreadExecutionState`) directly.

## Use Cases
- Long-running tasks (system updates, tests, simulations)
- Remote/VM sessions where you do not want the system to sleep
- A lightweight solution with no additional software installation

## File Structure
- `AutoActiveWindows.bat`: Launcher for regular users (double-click to run)
- `AutoActiveWindows.ps1`: Core keep-awake logic

## How It Works
1. Run `AutoActiveWindows.bat`.
2. The BAT file launches `AutoActiveWindows.ps1` with a pulse interval parameter.
3. PowerShell calls `SetThreadExecutionState` to notify Windows that the system is in use.
4. You can control the behavior from the keyboard while it is running.
5. On stop/exit, the script restores the default power behavior.

## Usage
### Quick Start (Recommended)
- Double-click `AutoActiveWindows.bat`.

### Custom Interval
- Open `AutoActiveWindows.bat`.
- Edit this line:
  - `set "SLEEP_INTERVAL=30"`
- Value is in seconds (for example: 10, 30, 60).

## Runtime Controls
In the PowerShell window, use these keys:
- `P` = Pause
- `C` = Continue
- `S` = Stop keep-awake temporarily
- `R` = Restart elapsed timer
- `Q` = Quit

## VMware / Virtual Machine
- If run in the Guest OS: prevents sleep/display-off inside the VM only.
- If you also need the Host machine to stay awake: run it on the Host separately.
- If you need both sides to stay awake: run it on both Host and Guest.

## Security and Antivirus Notes
- This script is not malware, but some AV/EDR tools may flag PowerShell/API behavior.
- It is not possible to guarantee zero detections on every machine.
- Test on target environments before broad deployment.

## Limitations
- Organization-enforced power policies (GPO/MDM) may override this behavior.
- The script window must remain open (unless you configure Startup/Scheduled Task).

## Prepare for GitHub
Suggested repository name:
- `auto-active-windows`

Example commands:
```bash
git init
git add .
git commit -m "Initial commit: keep Windows awake script"
git branch -M main
git remote add origin <YOUR_GITHUB_REPO_URL>
git push -u origin main
```

## License
This project is licensed under the MIT License. See the `LICENSE` file for details.
