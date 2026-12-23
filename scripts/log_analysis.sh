#!/usr/bin/env bash

# Stop if a variable isn't set, so a typo doesn't fail silently
set -u

# Output channels:
#   0 = stdin   input, what the program reads
#   1 = stdout  normal output (echo uses this by default)
#   2 = stderr  error messages, sent there with >&2

# variables
log_file=logs/database.log
report_folder="reports"
report_file="$report_folder/error_report.txt"

# Folder creation needs to come before the grep
# else the script runs first before the folder exist
mkdir -p "$report_folder"

# Find real errors: ERROR must come right after the time,
# so lines with other log levels (INFO, WARNING) are skipped

function find_errors {
grep -E '^[0-9-]+ [0-9:]+ ERROR ' "$log_file" \
    > "$report_file"
}

# Run the function
# A function gives the grep a name, so I can call it
# instead of writing the whole line again
# if checks whether grep succeeded and picks the message.
# New to me: >&2 sends the error message to stderr
# instead of normal output (LLM-suggested the >&2)
if find_errors; then
    echo "OK: error report created!"
else
    echo "ERROR: error report not created!" >&2
    exit 1
fi
