#!/usr/bin/env bash
# Scan system info and PNG/BMP images for steganography using zsteg

# Check that exactly one argument (folder to scan) is provided
if [ $# -ne 1 ]; then
  echo "Usage: $0 <folder_to_scan>"
  exit 1
fi

FOLDER="$1"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
REPORT_FILE="analysis_${TIMESTAMP}.txt"
SUSPICIOUS_ZIP="suspicious_images_${TIMESTAMP}.zip"

# Create or clear the report file
> "$REPORT_FILE"

# Function to log output to the report file
log() {
  echo -e "$*" >> "$REPORT_FILE"
}

# ================================
# 1. SYSTEM INFORMATION
# Collects general system information:
# - Date/time, hostname, kernel info
# - IP addresses using ip command
# - Routing table
# - Active network connections via ss
# - Running processes (ps aux)
# - Last 100 bash commands from history
# All information is appended to the report file
# ================================
log "=== SYSTEM INFORMATION ==="
log "Date (UTC): $(date -u)"
log "Scanned Folder: $FOLDER"
log ""
log "Hostname: $(hostname -f)"
log "Kernel Info: $(uname -a)"
log ""

IP_OUTPUT=$(ip a | grep -w inet | grep -v 127)
log "IP Addresses:\n${IP_OUTPUT}"
log ""

ROUTES=$(ip r)
log "Routing Table:\n$ROUTES"
log ""

CONNECTIONS=$(ss -tunap)
log "Active Connections:\n$CONNECTIONS"
log ""

PROCESSES=$(ps aux)
log "Running Processes (ps aux):\n$PROCESSES"
log ""

HISTORY=$(tail -n 100 "$HOME/.bash_history" 2>/dev/null || history 2>/dev/null | tail -n 100 || echo "No history found")
log "Last 100 Bash Commands:\n$HISTORY"
log ""

# ================================
# 2. IMAGE ANALYSIS FUNCTION
# analyze_image:
# - Takes a single image file as argument
# - Logs basic file type info and metadata (if exiftool is available)
# - Runs zsteg to detect steganography in PNG/BMP images
# - If zsteg detects suspicious hidden text, logs a warning and adds the file to a zip archive
# ================================
analyze_image() {
  IMAGE="$1"
  log "\n--- Analyzing: $IMAGE ---"

  # Log basic file type information
  FILE_TYPE=$(file -b "$IMAGE")
  log "File Type: $FILE_TYPE"

  # Extract and log metadata with exiftool
  META=$(exiftool "$IMAGE" 2>/dev/null)
  log "\nMetadata:\n$META"

  # Run zsteg and log output
  ZSTEG_RESULT=$(zsteg "$IMAGE" 2>/dev/null)
  log "\nzsteg Output:\n$ZSTEG_RESULT"

  # Check for hidden text indications from zsteg output
  if echo "$ZSTEG_RESULT" | grep -iq "text"; then
    log "WARNING: Possible hidden text detected by zsteg!"
    zip -qj "$SUSPICIOUS_ZIP" "$IMAGE"
  else
    log "No hidden text found by zsteg."
  fi
}

# ================================
# 3. MAIN SCRIPT EXECUTION
# - Finds all PNG and BMP images in the specified folder
# - Exits early if no images found
# - Iterates over each image and runs analyze_image function
# - Prints summary messages about the analysis results and any suspicious files archived
# ================================
IMAGE_FILES=($(find "$FOLDER" -type f \( -iname "*.png" -o -iname "*.bmp" \)))
TOTAL_IMAGES=${#IMAGE_FILES[@]}

if [ "$TOTAL_IMAGES" -eq 0 ]; then
  echo "No PNG or BMP images found in $FOLDER"
  exit 0
fi

echo "Found $TOTAL_IMAGES images. Starting analysis..."

for IMAGE in "${IMAGE_FILES[@]}"; do
  analyze_image "$IMAGE"
done

echo "Analysis complete."

if [ -f "$SUSPICIOUS_ZIP" ]; then
  echo "Suspicious files saved to: $SUSPICIOUS_ZIP"
fi

echo "Full analysis saved to: $REPORT_FILE"