#!/bin/bash

# ============================================================
# KrakenWatch — SQLite Backup Check
# Verifies integrity of .db and .sqlite backup files.
# ============================================================

BACKUP_FILE="$1"

# Get file info
FILENAME=$(basename "$BACKUP_FILE")
FILE_SIZE=$(du -h "$BACKUP_FILE" | cut -f1)

# ============================================================
# CHECK 1: Does the file exist and have content?
# ============================================================
if [ ! -f "$BACKUP_FILE" ]; then
    echo "❌ SQLite: $FILENAME — MISSING: file not found"
    exit 1
fi

if [ ! -s "$BACKUP_FILE" ]; then
    echo "❌ SQLite: $FILENAME — EMPTY: 0 bytes"
    exit 1
fi

# ============================================================
# CHECK 2: Is it a valid SQLite database?
# ============================================================
# SQLite files start with the magic bytes: "SQLite format 3\000"
FILE_HEADER=$(head -c 16 "$BACKUP_FILE")
if ! echo "$FILE_HEADER" | grep -q "SQLite format"; then
    echo "❌ SQLite: $FILENAME — CORRUPTED: not a valid SQLite database"
    exit 1
fi

# ============================================================
# CHECK 3: Run SQLite integrity check
# ============================================================
INTEGRITY_RESULT=$(sqlite3 "$BACKUP_FILE" "PRAGMA integrity_check;" 2>&1)

if [ "$INTEGRITY_RESULT" = "ok" ]; then
    # Count tables and rows for the report
    TABLE_COUNT=$(sqlite3 "$BACKUP_FILE" "SELECT COUNT(*) FROM sqlite_master WHERE type='table';" 2>/dev/null)
    ROW_COUNT=$(sqlite3 "$BACKUP_FILE" "SELECT COUNT(*) FROM sqlite_master WHERE type='table';" 2>/dev/null)
    
    echo "✅ SQLite: $FILENAME — $FILE_SIZE, integrity check passed ($TABLE_COUNT tables)"
else
    echo "❌ SQLite: $FILENAME — $FILE_SIZE, CORRUPTED: $INTEGRITY_RESULT"
fi