# Configuration
SCAN_DIR="/c/Users/cammi/Desktop/testdir"  # Change to real folder
PLACEHOLDER_FILE="$HOME/benign.txt"
LOG_FILE="$HOME/login_checker.log"
AUTH_LOG="$HOME/fake_auth.log"  # Create file with sample "Failed password" entries
MALICIOUS_EXTENSIONS=("sh" "exe" "js")
MAX_FAILED_ATTEMPTS=5
ALERT_RECIPIENT="admin@example.com"  # Placeholder only
#

# Create placeholder file
echo "[BENIGN FILE] This file replaced a suspicious file." > "$PLACEHOLDER_FILE"

# Create log file if not exists
touch "$LOG_FILE"

log() {
    echo "[$(date)] $1" | tee -a "$LOG_FILE"
}

check_failed_logins() {
    log "Checking for failed login attempts..."
    if [ -f "$AUTH_LOG" ]; then
        FAIL_COUNT=$(grep "Failed password" "$AUTH_LOG" | wc -l)
    else
        FAIL_COUNT=0
        log "Warning: Auth log file not found. Skipping failed login check."
    fi
    log "Total failed logins: $FAIL_COUNT"

    if [ "$FAIL_COUNT" -gt "$MAX_FAILED_ATTEMPTS" ]; then
        log "ALERT: Failed login attempts exceed threshold!"
        # Optional: send alert here
    fi
}

scan_and_replace_malicious_files() {
    log "Scanning $SCAN_DIR for suspicious files..."
    for ext in "${MALICIOUS_EXTENSIONS[@]}"; do
        while IFS= read -r -d '' file; do
            log "Suspicious file found: $file"
            cp "$PLACEHOLDER_FILE" "$file"
            log "Replaced $file with benign placeholder."
        done < <(find "$SCAN_DIR" -type f -name "*.$ext" -print0)
    done
}

generate_summary() {
    log "Summary completed. Log saved to $LOG_FILE"
}

# Main
log "Login Security Checker Started..."
check_failed_logins
scan_and_replace_malicious_files
generate_summary
log "Checker Finished..."

