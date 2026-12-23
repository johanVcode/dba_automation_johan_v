#!/usr/bin/env bash

# Stop if a variable isn't set, so a typo doesn't fail silently
set -u

# variables
log_file=logs/database.log

# Find real errors: ERROR must come right after the time,
# so lines with other log levels (INFO, WARNING) are skipped
grep -E '^[0-9-]+ [0-9:]+ ERROR ' "$log_file"