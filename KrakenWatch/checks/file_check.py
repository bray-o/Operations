#!/usr/bin/env python3

# ============================================================
# KrakenWatch — File Backup Check
# Verifies regular file backups exist, have content,
# haven't shrunk, and match expected checksums.
# ============================================================

import os
import sys
import hashlib
import json
from datetime import datetime

BACKUP_DIR = sys.argv[1] if len(sys.argv) > 1 else None

if not BACKUP_DIR or not os.path.isdir(BACKUP_DIR):
    print(f"❌ Files: invalid or missing backup directory: {BACKUP_DIR}")
    sys.exit(1)

# File to store checksums from previous runs
CHECKSUM_FILE = os.path.join(os.path.dirname(__file__), "..", "temp", ".file_checksums.json")

def load_previous_checksums():
    """Load checksums from the last run for comparison."""
    if os.path.exists(CHECKSUM_FILE):
        with open(CHECKSUM_FILE, 'r') as f:
            return json.load(f)
    return {}

def save_checksums(checksums):
    """Save current checksums for next run's comparison."""
    os.makedirs(os.path.dirname(CHECKSUM_FILE), exist_ok=True)
    with open(CHECKSUM_FILE, 'w') as f:
        json.dump(checksums, f, indent=2)

def get_file_hash(filepath):
    """Calculate SHA256 hash of a file."""
    hasher = hashlib.sha256()
    with open(filepath, 'rb') as f:
        for chunk in iter(lambda: f.read(4096), b''):
            hasher.update(chunk)
    return hasher.hexdigest()

def format_size(size_bytes):
    """Convert bytes to human-readable size."""
    for unit in ['B', 'KB', 'MB', 'GB']:
        if size_bytes < 1024:
            return f"{size_bytes:.0f} {unit}"
        size_bytes /= 1024
    return f"{size_bytes:.0f} TB"

# Load previous checksums
previous = load_previous_checksums()
current = {}

# Scan backup directory
files = [f for f in os.listdir(BACKUP_DIR) if os.path.isfile(os.path.join(BACKUP_DIR, f))]

if not files:
    print(f"⚠️  Files: no files found in {BACKUP_DIR}")
    sys.exit(0)

for filename in sorted(files):
    filepath = os.path.join(BACKUP_DIR, filename)
    
    # Skip checksum file itself
    if filename.startswith('.'):
        continue
    
    # CHECK 1: Does the file have content?
    size = os.path.getsize(filepath)
    if size == 0:
        print(f"❌ Files: {filename} — EMPTY: 0 bytes")
        continue
    
    # CHECK 2: Has the file shrunk dramatically since last check?
    if filename in previous:
        prev_size = previous[filename].get('size', 0)
        if prev_size > 0:
            shrink_pct = ((prev_size - size) / prev_size) * 100
            if shrink_pct > 50:
                print(f"⚠️  Files: {filename} — {format_size(size)}, SHRUNK {shrink_pct:.0f}% since last check (was {format_size(prev_size)})")
                continue
    
    # CHECK 3: Does the checksum match the last verified copy?
    checksum = get_file_hash(filepath)
    if filename in previous:
        prev_checksum = previous[filename].get('checksum', '')
        if prev_checksum and checksum != prev_checksum:
            print(f"⚠️  Files: {filename} — {format_size(size)}, FILE CHANGED since last check (checksum mismatch)")
            continue
    
    # Store for next run
    current[filename] = {
        'size': size,
        'checksum': checksum,
        'last_checked': datetime.now().isoformat()
    }
    
    print(f"✅ Files: {filename} — {format_size(size)}, verified")

# Check for missing files
for prev_file in previous:
    if prev_file not in current and not prev_file.startswith('.'):
        print(f"❌ Files: {prev_file} — MISSING since last check")

# Save checksums for next run
save_checksums(current)