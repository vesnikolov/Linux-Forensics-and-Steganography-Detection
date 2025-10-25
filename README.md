# 🕵️‍♂️ Linux System Forensics and Steganography Detection Script

This Bash script automates the forensic analysis of system metadata and scans PNG/BMP images for steganographic content using `zsteg`. It is designed for use in digital investigations, academic research, and incident response workflows.

## 📌 Features

- Collects system-level forensic data:
  - Hostname, kernel info, IP addresses, routing table
  - Active network connections and running processes
  - Last 100 Bash commands from history
- Scans all `.png` and `.bmp` images in a specified folder
- Uses `zsteg` to detect hidden text or steganographic payloads
- Extracts metadata using `exiftool` (if available)
- Archives suspicious images into a timestamped ZIP file
- Generates a timestamped forensic report

## 🛠️ Requirements

- Debian Linux (tested on version 13.1)
- Bash shell with standard utilities (`file`, `ps`, `ss`, `ip`, `zip`)
- Ruby environment for `zsteg`

## 🚀 Usage

chmod +x stegx_detect.sh
./stegx_detect.sh /path/to/image/folder

## 📂 Output

analysis_<timestamp>.txt: Full system and image analysis report
suspicious_images_<timestamp>.zip: Archive of flagged images (if any)

## 🧠 Optimization Credits

This script was optimized and documented with the assistance of:
Microsoft Copilot – for modular scripting, forensic logic, and academic structuring.
ChatGPT – for documentation refinement, command validation, and enhancement suggestions.

📈 Ideas for Future Improvement
Auto-upload of reports via SSH/FTP
Trace removal from Bash history
Detection of other steganography tools.

📜 License
MIT License – feel free to use, modify, and contribute.
