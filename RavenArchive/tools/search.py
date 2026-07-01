#!/usr/bin/env python3

# ============================================================
# RavenArchive — Incident Search
# Searches past incidents by keyword.
# ============================================================

import os
import sys
import argparse
import re
from datetime import datetime

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_DIR = os.path.dirname(SCRIPT_DIR)
INCIDENTS_DIR = os.path.join(PROJECT_DIR, 'incidents')

def parse_args():
    parser = argparse.ArgumentParser(description='Search past incidents.')
    parser.add_argument('--keyword', required=True, help='Search term')
    parser.add_argument('--max-results', type=int, default=20, help='Maximum results')
    parser.add_argument('--year', help='Search specific year (e.g., 2026)')
    return parser.parse_args()

def extract_field(content, field):
    """Extract a field value from incident markdown."""
    pattern = rf'\*\*{field}:\*\*\s*(.+)'
    match = re.search(pattern, content)
    return match.group(1).strip() if match else 'Unknown'

def search_incidents(keyword, max_results, year_filter=None):
    results = []
    
    years_to_search = [year_filter] if year_filter else os.listdir(INCIDENTS_DIR)
    
    for year in years_to_search:
        year_dir = os.path.join(INCIDENTS_DIR, year)
        if not os.path.isdir(year_dir):
            continue
        
        for filename in os.listdir(year_dir):
            if not filename.endswith('.md'):
                continue
            
            filepath = os.path.join(year_dir, filename)
            
            with open(filepath, 'r') as f:
                content = f.read()
            
            if keyword.lower() in content.lower():
                incident_id = extract_field(content, 'Incident ID')
                if incident_id == 'Unknown':
                    incident_id = filename.replace('.md', '')
                
                date = extract_field(content, 'Date')
                duration = extract_field(content, 'Duration')
                severity = extract_field(content, 'Severity')
                
                # Find the sentence containing the keyword for context
                lines = content.split('\n')
                context = ''
                for line in lines:
                    if keyword.lower() in line.lower():
                        context = line.strip()
                        break
                
                results.append({
                    'id': incident_id,
                    'title': filename.replace('.md', '')[17:],  # Remove INC-YYYY-MMDD-00X-
                    'date': date,
                    'duration': duration,
                    'severity': severity,
                    'context': context,
                    'filepath': filepath
                })
    
    # Sort by date (most recent first)
    results.sort(key=lambda r: r['date'], reverse=True)
    
    return results[:max_results]

def find_related_incidents(results):
    """Identify incidents that share root causes."""
    # Simple implementation — flag if multiple results found
    if len(results) > 1:
        return "Multiple incidents found. Review for shared root causes."
    return None

if __name__ == '__main__':
    args = parse_args()
    
    print(f"🔍 RavenArchive — Searching for \"{args.keyword}\"...\n")
    
    results = search_incidents(args.keyword, args.max_results, args.year)
    
    if not results:
        print(f"📭 No incidents found matching \"{args.keyword}\".")
        sys.exit(0)
    
    print(f"📋 Found {len(results)} incident(s) matching \"{args.keyword}\":\n")
    
    for i, r in enumerate(results, 1):
        print(f"{i}. {r['id']}: {r['title']}")
        print(f"   Date: {r['date']} | Duration: {r['duration']} | Severity: {r['severity']}")
        print(f"   Context: \"{r['context'][:100]}{'...' if len(r['context']) > 100 else ''}\"")
        print()
    
    related = find_related_incidents(results)
    if related:
        print(f"💡 {related}")