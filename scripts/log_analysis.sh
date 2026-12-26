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

# here i gotta be totally honest, this was a suggestion by the LLM
# because he found a silent bug, i kinda understand why we need to
# have this, for chmod 640 this isnt a problem, but when someone
# with no permission runs it with chmod 440 it would silently fail
# if we dont make the silent bug out loud, the chmod 440 reader 
# will think that there is no issue when there is, that in production
# can be fatal, when we do have errors that needs to be handled
# depending on severity
# i cant take credit for this because this was way out of my scope
# but thx to the LLM i have some grasp to it, adding it but this is 
# not my code block, because if it was me i would just run the script
# over and over until i get the right output, this is a lack of experiance
# it does not mean i cant get there and find answers.
if ! echo -n >> "$report_file"; then
    echo "ERROR: cant write $report_file" >&2
    exit 2
fi

# Find real errors: ERROR must come right after the time,
# so lines with other log levels (INFO, WARNING) are skipped
# The date and time part of the regex is from my teacher. I wanted to use it
# but didn't know how, so the LLM helped me with the rest:
# ^ = start of the line, then date, time and ERROR
function find_errors {
grep -E '^[0-9-]+ [0-9:]+ ERROR ' "$log_file" \
    > "$report_file"
}

# Run the function
# A function gives the grep a name, so I can call it
# instead of writing the whole line again
# grep gives a number, and I save it in result: 0 = errors found, 1 = no errors
# found, 2 = something broke. The if looks at that number and picks the message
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
