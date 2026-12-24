#!/usr/bin/env bash

# Stop if a variable isn't set, so a typo doesn't fail silently
set -u

# Output channels:
#   0 = stdin   input, what the program reads
#   1 = stdout  normal output (echo uses this by default)
#   2 = stderr  error messages, sent there with >&2

# Which log to check
# $1 is what i type after the script name when i run it, and log_file saves it.
# So i dont have to edit the script every time i want to check another log.
# :- is the backup: if i type nothing it uses logs/database.log,
# so the script doesnt break.
# New to me, LLM-suggested. Took me a while to get it
log_file="${1:-logs/database.log}"

# variables (i know by heart)
report_folder="reports"
report_file="$report_folder/error_report.txt"

# Check the log first, so a missing log doesn't empty the old report
# here i forgot about the if [  ] then statments, and was suggested by Claude
# to add a so called checking condition, so when we do grep it checks
# first instead of checking at the same time while grepping
# used if [ ] before in dlorg_johan_v, but checking first is new for me
if [ ! -r "$log_file" ]; then
    echo "ERROR: cannot read $log_file" >&2
    exit 1
fi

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
find_errors
result=$?

if [  "$result" -eq 0  ]; then
    echo "OK: error report created!"
elif [  "$result" -eq 1  ]; then
    echo "OK: no errors found!"
else
    echo "ERROR: error report not created!" >&2
    exit 2
fi
