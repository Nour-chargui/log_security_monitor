# Linux Log Security Monitor

A lightweight SOC tool built in Bash to monitor and analyze Linux authentication logs (`/var/log/auth.log`).

## Features
- **Failed Login Detection**: Identifies failed SSH login attempts.
- **Top Offender Tracking**: Lists IPs with the highest number of failed attempts.
- **Brute Force Detection**: Flags IPs that make multiple attempts within the same minute.
- **Successful Login Summary**: Displays recent successful logins.
- **Automated Reporting**: Generates a timestamped text report.
- **Color-coded CLI**: High-visibility alerts in the terminal.

## Requirements
- Linux environment (tested on Ubuntu/Debian).
- Root privileges (to read `/var/log/auth.log`).
- Standard Linux utilities: `grep`, `awk`, `sort`, `uniq`.

## Setup & Usage

1. **Clone/Download** the script.
2. **Make it executable**:
   ```bash
   chmod +x monitor.sh
   ```
3. **Run the monitor**:
   ```bash
   # Analyze the default system log (requires root)
   sudo ./monitor.sh

   # Analyze a specific log file
   ./monitor.sh test_auth.log
   ```

## Design Decisions
- **Modularity**: Functions are used for each analysis type (failed, successful, brute force).
- **Flexibility**: The script accepts an optional argument to analyze any log file, making it useful for forensics on exported logs.
- **SOC Pattern**: Follows a standard "Detect -> Analyze -> Report" workflow.
- **Thresholding**: Uses a configurable `THRESHOLD` variable to differentiate between occasional failures and potential threats.

## Output
- **Terminal**: Real-time summary with color-coded alerts.
- **File**: Detailed report saved as `security_report_YYYYMMDD_HHMMSS.txt`.
