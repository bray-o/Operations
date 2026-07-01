#!/usr/bin/env python3

# ============================================================
# RavenArchive — New Incident Creator
# Creates a new incident report from the template.
# ============================================================

import os
import sys
import argparse
from datetime import datetime

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_DIR = os.path.dirname(SCRIPT_DIR)
TEMPLATES_DIR = os.path.join(PROJECT_DIR, 'templates')
INCIDENTS_DIR = os.path.join(PROJECT_DIR, 'incidents')

def parse_args():
    parser = argparse.ArgumentParser(description='Create a new incident report.')
    parser.add_argument('--title', required=True, help='Incident title')
    parser.add_argument('--severity', required=True, choices=['P1', 'P2', 'P3', 'P4'], help='Incident severity')
    parser.add_argument('--template', choices=['quick', 'full'], default='full', help='Template to use')
    return parser.parse_args()

def generate_incident_id(date_str, severity):
    """Generate a unique incident ID: INC-YYYY-MMDD-00X"""
    year_dir = os.path.join(INCIDENTS_DIR, str(datetime.now().year))
    os.makedirs(year_dir, exist_ok=True)
    
    existing = [f for f in os.listdir(year_dir) if f.startswith(f'INC-{date_str}')]
    count = len(existing) + 1
    return f'INC-{date_str}-{count:03d}'

def create_incident(args):
    today = datetime.now()
    date_str = today.strftime('%m%d')
    year_str = str(today.year)
    
    incident_id = generate_incident_id(date_str, args.severity)
    
    # Select template
    template_file = f'{args.template}-postmortem.md'
    template_path = os.path.join(TEMPLATES_DIR, template_file)
    
    if not os.path.exists(template_path):
        print(f"❌ Template not found: {template_path}")
        sys.exit(1)
    
    # Read template
    with open(template_path, 'r') as f:
        content = f.read()
    
    # Fill in known fields
    content = content.replace('[TITLE]', args.title)
    content = content.replace('YYYY-MM-DD', today.strftime('%Y-%m-%d'))
    content = content.replace('YYYY', year_str)
    content = content.replace('MMDD', date_str)
    content = content.replace('00X', incident_id.split('-')[-1])
    content = content.replace('INC-YYYY-MMDD-00X', incident_id)
    
    if args.severity in ['P3', 'P4']:
        content = content.replace('P1/P2', args.severity)
    elif args.severity in ['P1', 'P2']:
        content = content.replace('P3/P4', args.severity)
    
    # Write incident file
    year_dir = os.path.join(INCIDENTS_DIR, year_str)
    os.makedirs(year_dir, exist_ok=True)
    
    filename = f'{incident_id}.md'
    filepath = os.path.join(year_dir, filename)
    
    if os.path.exists(filepath):
        print(f"❌ Incident already exists: {filepath}")
        sys.exit(1)
    
    with open(filepath, 'w') as f:
        f.write(content)
    
    print(f"✅ Incident created: {filepath}")
    print(f"   ID: {incident_id}")
    print(f"   Title: {args.title}")
    print(f"   Severity: {args.severity}")
    print(f"   Template: {args.template}")
    print(f"\n📝 Open this file and fill in the details.")

if __name__ == '__main__':
    args = parse_args()
    create_incident(args)