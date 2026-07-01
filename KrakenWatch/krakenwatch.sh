#!/bin/bash

# ============================================================
# KrakenWatch — Detect Backup Failures Before Disaster Strikes
# Main entry point. Reads config, runs checks, sends report.
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/config/krakenwatch.conf"
REPORT_DIR="$SCRIPT_DIR/reports"
TEMP_DIR="$SCRIPT_DIR/temp"
REPORT_FILE="$REPORT_DIR/report_$(date +%Y%m%d_%H%M%S).txt"

PASSED=0
FAILED=0
WARNINGS=0

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Create directories if they don't exist
mkdir -p "$REPORT_DIR" "$TEMP_DIR"

# Load config
if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
else
    echo "❌ Config file not found: $CONFIG_FILE"
    exit 1
fi

# ============================================================
# REPORT HEADER
# ============================================================
echo "" | tee "$REPORT_FILE"
echo "🔍 KrakenWatch — Scanning the depths for hidden failures..." | tee -a "$REPORT_FILE"
echo "   $(date)" | tee -a "$REPORT_FILE"
echo "============================================================" | tee -a "$REPORT_FILE"
echo "" | tee -a "$REPORT_FILE"

# ============================================================
# CHECK POSTGRESQL BACKUPS
# ============================================================
if [ -n "$POSTGRES_BACKUPS" ] && [ -d "$POSTGRES_BACKUPS" ]; then
    echo "${CYAN}Checking PostgreSQL backups...${NC}" | tee -a "$REPORT_FILE"
    
    for file in "$POSTGRES_BACKUPS"*.sql; do
        if [ -f "$file" ]; then
            result=$("$SCRIPT_DIR/checks/postgres_check.sh" "$file" "$TEMP_DIR")
            echo "$result" | tee -a "$REPORT_FILE"
            
            if echo "$result" | grep -q "✅"; then
                ((PASSED++))
            elif echo "$result" | grep -q "⚠️"; then
                ((WARNINGS++))
            else
                ((FAILED++))
            fi
        fi
    done
    echo "" | tee -a "$REPORT_FILE"
fi

# ============================================================
# CHECK SQLITE BACKUPS
# ============================================================
if [ -n "$SQLITE_BACKUPS" ] && [ -d "$SQLITE_BACKUPS" ]; then
    echo "${CYAN}Checking SQLite backups...${NC}" | tee -a "$REPORT_FILE"
    
    for file in "$SQLITE_BACKUPS"*.db "$SQLITE_BACKUPS"*.sqlite; do
        if [ -f "$file" ]; then
            result=$("$SCRIPT_DIR/checks/sqlite_check.sh" "$file")
            echo "$result" | tee -a "$REPORT_FILE"
            
            if echo "$result" | grep -q "✅"; then
                ((PASSED++))
            elif echo "$result" | grep -q "⚠️"; then
                ((WARNINGS++))
            else
                ((FAILED++))
            fi
        fi
    done
    echo "" | tee -a "$REPORT_FILE"
fi

# ============================================================
# CHECK FILE BACKUPS
# ============================================================
if [ -n "$FILE_BACKUPS" ] && [ -d "$FILE_BACKUPS" ]; then
    echo "${CYAN}Checking file backups...${NC}" | tee -a "$REPORT_FILE"
    
    result=$(python3 "$SCRIPT_DIR/checks/file_check.py" "$FILE_BACKUPS")
    echo "$result" | tee -a "$REPORT_FILE"
    
    while IFS= read -r line; do
        if echo "$line" | grep -q "✅"; then
            ((PASSED++))
        elif echo "$line" | grep -q "⚠️"; then
            ((WARNINGS++))
        elif echo "$line" | grep -q "❌"; then
            ((FAILED++))
        fi
    done <<< "$result"
    echo "" | tee -a "$REPORT_FILE"
fi

# ============================================================
# SUMMARY
# ============================================================
echo "============================================================" | tee -a "$REPORT_FILE"
echo "📊 Summary: ${GREEN}$PASSED passed${NC}, ${RED}$FAILED failed${NC}, ${YELLOW}$WARNINGS warnings${NC}" | tee -a "$REPORT_FILE"

# Send email report if configured
if [ -n "$ALERT_EMAIL" ] && [ $FAILED -gt 0 ]; then
    SUBJECT="❌ KrakenWatch: $FAILED backup(s) failed verification"
    mail -s "$SUBJECT" "$ALERT_EMAIL" < "$REPORT_FILE" 2>/dev/null
    echo "📧 Alert sent to $ALERT_EMAIL" | tee -a "$REPORT_FILE"
elif [ -n "$ALERT_EMAIL" ]; then
    SUBJECT="✅ KrakenWatch: All $PASSED backups verified successfully"
    mail -s "$SUBJECT" "$ALERT_EMAIL" < "$REPORT_FILE" 2>/dev/null
    echo "📧 Report sent to $ALERT_EMAIL" | tee -a "$REPORT_FILE"
fi

# Clean up temp files
rm -rf "$TEMP_DIR"/*