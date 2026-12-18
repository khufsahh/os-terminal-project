# Interactive System Management Menu
**Team Members:**
- Hufsah aftab khan(FA24-BCS-038)
- khadeeja ali (FA24-BCS-042)

A text-based system management menu written in **Bash**. The script shows a numbered menu, the user types a number and presses Enter, and the script does that job. It can show live system information, list and search processes, kill a process safely, and view or search log files. After every action it returns to the menu and only stops when the user chooses Exit. No graphical interface is used. Everything runs inside the terminal.

## Features

- Interactive menu built with `read` and a `case` statement inside a `while` loop
- Live system info: hostname, user, date and time, uptime, kernel version, logged-in users
- CPU cores, load average, memory usage and top 5 processes by CPU
- Disk usage of file systems
- List the top 15 processes by memory
- Search running processes by name
- Kill a process by PID with validation and y/n confirmation
- View the last N lines of a chosen log file
- Search a keyword in a chosen log file
- Activity log that records every action with date and time

## Menu Options

| Option | What it does | Main commands used |
|--------|--------------|--------------------|
| 1 | Shows hostname, user, date and time, uptime, kernel version and logged-in users | `hostname`, `whoami`, `date`, `uptime -p`, `uname -r`, `who` |
| 2 | Shows CPU cores, load average, memory and top 5 processes by CPU | `nproc`, `/proc/loadavg`, `cut`, `free -h`, `ps` |
| 3 | Shows disk usage of the file systems | `df -h` |
| 4 | Lists the top 15 processes by memory | `ps`, `head` |
| 5 | Searches running processes by name | `ps aux`, `grep` |
| 6 | Kills a process by PID after checks and confirmation | `ps -p`, `kill`, `kill -9` |
| 7 | Shows the last N lines of a chosen log file | `tail` |
| 8 | Searches a keyword in a chosen log file | `grep -i`, `grep -c`, `tail` |
| 9 | Shows the script's own activity log | `tail` |
| 0 | Exits the program | `exit` |

## Environment

| Item | Detail |
|------|--------|
| Operating system | Ubuntu (VirtualBox virtual machine) |
| Shell | Bash |
| Editor | nano |
| Script file | `sysmenu.sh` |
| Activity log | `sysmenu_activity.log` (created in the home folder) |

## How to Run

```bash
git clone https://github.com/YOUR-USERNAME/os-terminal-project.git
cd os-terminal-project
chmod +x sysmenu.sh
./sysmenu.sh
```

To read protected log files (options 7 and 8), run the script with sudo:

```bash
sudo ./sysmenu.sh
```

## Files in this Repository

| File | Description |
|------|-------------|
| `sysmenu.sh` | The main Bash script |
| `README.md` | This file |

## Functions in the Script

| Function | Purpose |
|----------|---------|
| `log_action` | Writes the action and the date and time into the activity log |
| `pause` | Waits for Enter so the user can read the output |
| `show_menu` | Clears the screen and prints the menu |
| `system_info` | Shows basic system information |
| `cpu_memory` | Shows CPU load, memory and the top 5 CPU processes |
| `disk_usage` | Shows disk usage |
| `list_processes` | Lists the top 15 processes by memory |
| `search_process` | Searches a process by name |
| `kill_process` | Kills a process safely after validation and confirmation |
| `choose_log` | Lets the user pick a log file and checks that it exists and is readable |
| `view_logs` | Shows the last N lines of the chosen log |
| `search_logs` | Searches a keyword in the chosen log |
| `view_activity_log` | Shows the last 20 entries of the activity log |

## Input Validation and Safety

- A menu choice outside 0 to 9 shows an error and the menu comes back.
- When killing a process, the PID must be digits only, the process must exist, and PID 1 or lower and the script's own PID are protected.
- Before killing, the script shows the process details and asks for y/n confirmation.
- It first sends a normal `kill`. If the process is still running after one second, it uses `kill -9`.
- If the user lacks permission, the script says so and suggests using `sudo`.
- For logs, the file number must be in range, the file must exist and be readable, the line count must be a number, and the keyword cannot be empty.
- If input ends (for example Ctrl+D), the script exits instead of looping forever.

## Shell Scripting Concepts Used

Variables and constants, `echo` and `read`, command substitution, `if/else` with test operators, `case` statements, `while` and `for` loops, functions and return values, arrays (`LOG_FILES`), process commands (`ps`, `kill`), and text processing (`grep`, `tail`, `head`, `cut`).

## Testing

All 13 test cases (menu display, invalid choice, each option 1 to 9, invalid PID, exit) passed. The full test table and screenshots are in the project report.
