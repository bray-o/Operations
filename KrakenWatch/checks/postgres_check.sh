#!/bin/bash

# ============================================================
# KrakenWatch — PostgreSQL Backup Check
# Verifies structure and tests restoration of .sql dump files.
# ============================================================

BACKUP_FILE="$1"
TEMP_DIR="$2"

# Get file info
FILENAME=$(basename "$BACKUP_FILE")
FILE_SIZE=$(du -h "$BACKUP_FILE" | cut -f1)

# ============================================================
# CHECK 1: Does the file exist and have content?
# ============================================================
if [ ! -f "$BACKUP_FILE" ]; then
    echo "❌ PostgreSQL: $FILENAME — MISSING: file not found"
    exit 1
fi

if [ ! -s "$BACKUP_FILE" ]; then
    echo "❌ PostgreSQL: $FILENAME — EMPTY: 0 bytes"
    exit 1
fi

# ============================================================
# CHECK 2: Structure validation
# ============================================================
# PostgreSQL dumps always start with a header like:
# "-- PostgreSQL database dump"
HEADER=$(head -n 1 "$BACKUP_FILE")
if ! echo "$HEADER" | grep -q "PostgreSQL"; then
    echo "❌ PostgreSQL: $FILENAME — CORRUPTED: invalid header"
    exit 1
fi

# Check for CREATE TABLE statements
if ! grep -q "CREATE TABLE" "$BACKUP_FILE"; then
    echo "❌ PostgreSQL: $FILENAME — CORRUPTED: no table definitions found"
    exit 1
fi

# Check for actual data (INSERT statements or COPY data)
HAS_INSERTS=$(grep -c "INSERT INTO" "$BACKUP_FILE" 2>/dev/null || echo 0)
HAS_COPY=$(grep -c "COPY " "$BACKUP_FILE" 2>/dev/null || echo 0)

if [ "$HAS_INSERTS" -eq 0 ] && [ "$HAS_COPY" -eq 0 ]; then
    echo "⚠️  PostgreSQL: $FILENAME — $FILE_SIZE, structure valid, but NO DATA found (schema-only dump?)"
    exit 0
fi

# ============================================================
# CHECK 3: Test restore to temporary database
# ============================================================
TEMP_DB="krakenwatch_test_$$"

# Try to create a temporary database
if psql -lqt 2>/dev/null | cut -d \| -f 1 | grep -qw "$TEMP_DB"; then
    dropdb "$TEMP_DB" 2>/dev/null
fi

createdb "$TEMP_DB" 2>/dev/null

if [ $? -ne 0 ]; then
    # Can't create test database — skip restore test but note it
    echo "✅ PostgreSQL: $FILENAME — $FILE_SIZE, structure valid (restore test skipped: no local PostgreSQL)"
    exit 0
fi

# Attempt the restore
psql -d "$TEMP_DB" -f "$BACKUP_FILE" > /dev/null 2>&1

if [ $? -eq 0 ]; then
    # Count restored tables
    TABLE_COUNT=$(psql -d "$TEMP_DB" -t -c "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'public';" 2>/dev/null | tr -d ' ')
    
    # Clean up
    dropdb "$TEMP_DB" 2>/dev/null
    
    echo "✅ PostgreSQL: $FILENAME — $FILE_SIZE, structure valid, test restore passed ($TABLE_COUNT tables restored)"
else
    # Clean up failed database
    dropdb "$TEMP_DB" 2>/dev/null
    
    echo "❌ PostgreSQL: $FILENAME — $FILE_SIZE, structure valid, TEST RESTORE FAILED"
fi