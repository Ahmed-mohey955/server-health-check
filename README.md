# 🖥️ Server Health Check Script

## 📌 Description
This is a Bash script that connects to multiple remote servers via SSH and collects basic health information such as:

- System uptime
- Disk usage
- Memory usage
- Failed SSH login attempts

All results are saved in a temporary log file for review.

---

## ⚙️ Features

- Checks multiple servers from a file
- Uses SSH for remote execution
- Logs all output in a structured file
- Skips empty lines and comments in server list
- Handles errors safely using strict mode

---

## 🚀 Usage

```bash
./server_health_check.sh -f servers.txt -u root