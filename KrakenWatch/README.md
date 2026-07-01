```markdown
# KrakenWatch

**Detect Backup Failures Before Disaster Strikes**

KrakenWatch is an automated backup verification tool that continuously validates PostgreSQL, SQLite, and file-based backups through integrity checks and test restores. It finds corruption, incomplete archives, and failed recovery scenarios before you need them — because a backup isn't a backup until it restores.

---

## Why KrakenWatch

Most backups are never tested until someone needs them. That's the worst time to discover they're broken. KrakenWatch watches the depths — proving every backup works before disaster strikes.

---

## What It Checks

- **PostgreSQL dumps** — Validates structure, completeness, and runs actual test restores
- **SQLite databases** — Runs integrity checks and test queries
- **File backups** — Verifies files exist, aren't empty, haven't shrunk, and match checksums

---

## How It Works

1. You tell it where your backups are in a simple config file
2. It inspects each backup for structure and integrity
3. It tests actual restoration to a temporary location
4. It sends a clear report — what passed, what failed, what needs attention
5. It runs on a schedule so you never have to remember

---

## Quick Start

```bash
# Edit the config file
nano config/krakenwatch.conf

# Run it
./krakenwatch.sh
```

Example output:

```
🔍 KrakenWatch — Scanning the depths for hidden failures...

✅ PostgreSQL: orders_db.sql — 142 MB, structure valid, test restore passed
❌ PostgreSQL: inventory.sql — CORRUPTED: missing table definitions
✅ SQLite: app_data.db — 12 MB, integrity check passed
⚠️  Files: images_backup/ — 2 files missing since last check

📊 Summary: 3 passed, 1 failed, 1 warning
📧 Report sent to brian@mwendasoft.com
```

---

Requirements

· Bash (Linux, macOS, or WSL on Windows)
· Python 3
· PostgreSQL client (psql) — for test restores
· SQLite3 — for integrity checks
· Cron or Task Scheduler — for scheduling

---

Configuration

```
# krakenwatch.conf
POSTGRES_BACKUPS=/backups/postgres/
SQLITE_BACKUPS=/backups/sqlite/
FILE_BACKUPS=/backups/files/
ALERT_EMAIL=brian@mwendasoft.com
CHECK_SCHEDULE=daily
```

---

The Philosophy

Don't assume. Verify. Don't hope. Test. Don't wait for the Kraken to surface. Watch for it.

A backup isn't a backup until it restores. KrakenWatch proves every one before you need it.

---

Built by Brian Ogolla Oduor — Backend Engineer & Systems Architect at MwendaSoft

```