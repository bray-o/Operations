# RavenArchive

**Transforming Incidents into Collective Intelligence**

RavenArchive is a postmortem documentation and operational knowledge toolkit that helps engineering teams capture, structure, and search incident learnings. It turns every outage into a permanent, searchable archive — so future engineers can learn from past failures instead of repeating them.

---

## Why RavenArchive

Systems fail. People forget. Teams change. But the lessons don't have to disappear. RavenArchive ensures every incident strengthens the organization by preserving timelines, root causes, action items, and lessons learned in a searchable knowledge base.

---

## How It Works

1. After an incident, create a report using the guided template
2. Build the timeline — what happened, when, who responded
3. Identify the real root cause — not just the symptom
4. Define concrete, assigned, deadline-bound action items
5. Publish to the archive — searchable by future on-call engineers

---

## Quick Start

```bash
# Create a new incident report
./tools/new-incident.py --title "Database Connection Pool Exhaustion" --severity P2

# Search past incidents
./tools/search.py --keyword "connection pool"

# Generate knowledge base index
./tools/index.py
```

Search output example:

```
📋 Found 2 incidents matching "connection pool":

1. INC-2025-0115-001: Database Connection Pool Exhaustion (P2)
   Root cause: Connection pool maxed at 100, leaky connections from ORM bug

2. INC-2026-0322-005: API Timeouts During Peak Traffic (P1)
   Root cause: Connection pool exhausted under 10x normal traffic
   Related to: INC-2025-0115-001

💡 Both incidents share root cause "connection pool exhaustion".
```

---

Incident Types Covered

Database outages, deploy failures, API degradation, queue backlogs, infrastructure failures, security incidents, and third-party service disruptions.

---

Requirements

· Python 3
· Git
· Markdown editor (any text editor works)

---

The Philosophy

Don't just fix the incident. Archive the lesson. Never solve the same problem twice.

If KrakenWatch asks "Can we recover when disaster strikes?", RavenArchive asks "Did we learn enough to prevent it happening again?"

---

Built by Brian Ogolla Oduor — Backend Engineer & Systems Architect at MwendaSoft