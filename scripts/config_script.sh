#!/usr/bin/env bash

set -u

# Variables
# All variables are at the top so they are easy to find, with one exception:
# saved_line and saved_value are at the bottom, because Bash reads from top to
# bottom and they have to be read after the change

## Paths: saved as variables, so we don't have to retype them
config_folder="./config"
config_file="$config_folder/database.conf"
backup_path="$config_folder/backups"

## Input: what the user types after the script name
## Names like setting are easier to understand than $1 and $2
## Clear names also mean fewer human errors, like typos
## :- makes them empty if nothing is typed, otherwise set -u stops the script
## before it can show the list
setting="${1:-}"   # the key, typed first
new_value="${2:-}" # the new value, typed second

## Values the script works out by itself
timestamp="$(date +%Y%m%d-%H%M%S)" # date and time of this run
backup_file="${backup_path}/${timestamp}_database.conf.bak" # the timestamp in the name keeps old backups from being overwritten

# An insurance: if the config file is missing or can't be read, it says so and exits
# It has to be before lines, because lines is the first one that reads the file
if [ ! -r "$config_file" ]; then
    echo "ERROR: cannot read $config_file" >&2
    exit 1
fi

lines="$(grep "^${setting}=" "$config_file")" # finds the whole line, key and value
value="${lines##*=}" # removes the key and keeps the value

# List keys
# Shows all the keys when nothing is typed, so nobody has to open the config file
#
# I have to be honest: it took me some time to understand -f, -z and -eq.
# I don't know them all by heart yet, but I can look them up.
# I know where they go, I just lack experience. With time they will stick.
# The if/else blocks are simple: if the statement is true, it runs what comes after then
if [  "$#" -eq 0  ];then
    echo "List of keys:"
    echo
    grep '.*=' "$config_file" | cut -d= -f1
    echo
    echo "To see value: bash scripts/config_script.sh <keys>"
    echo "EXAMPLE: bash scripts/config_script.sh database_name"
    echo
    exit 0
fi

# Banana test: stops if the key doesn't exist
# If you type a wrong key, the script should say so instead of continuing
if [  -z "$lines"  ];then
    echo "ERROR: no $setting" >&2
    exit 1
fi

# Show the value of one key
# Runs when only a key is typed. Shows its value and explains how to change it,
# so you don't have to remember the command or open the config file
# More beginner friendly AND less prone to human error, win win
if [  "$#" -eq 1 ];then
    echo "$lines"
    echo
    echo "To change the value: bash scripts/config_script.sh <key> <new value>"
    echo
    echo "EXAMPLE: bash scripts/config_script.sh database_name cooler_company"
    echo
    exit 0
fi

# Simple code block, and the one I'm most proud of
# Checks if the value in the file is the same as the new value
# If it is, it says so and exits normally: no backup, no change
# This makes the script idempotent: running it twice changes nothing the second time
if [  "$value" = "$new_value"  ];then
    echo "INFO: value is the same, nothing changed"
    exit 0
fi 

# Creates folder
# with a simple error if it cant create it, idk why i added the error
# but my philosphy tells me to do so just in case.
if ! mkdir -p "$backup_path"; then
    echo "ERROR: cannot create path: $backup_path" >&2
    exit 1
fi 

# Timestamped backup
# A backup file is created. -f = regular file (not a directory or device file),
# -r = the file has read permission (for the user running the test)
#
# Silent bug pointed out by the LLM, I missed this one myself.
# I would NEVER have found it myself, so I want to point it out.
# The script needs to cp the config file, but nothing checked if the copy worked.
# If it failed, the script would just make the change without any backup at all.
#
# So I added a second if statement inside the first one, with a ! in front of cp.
# The cheat sheet for Bash test operators says that ! reverses the sense of the test,
# so it becomes "can I NOT copy?" If that's true, it exits.
# Without the ! it would be "can I copy?", and if the copy failed, it would silently continue.
# It took me a while to understand, but thanks to the cheat sheet it became easier.
#
# I tested it with chmod 500 on the backups folder: cp isn't allowed to write there,
# so it fails, and the script stops before anything changes.
if [  -f $config_file  ] && [  -r $config_file  ]; then
    if ! cp "$config_file" "$backup_file"; then
        echo "ERROR: no backup was made" >&2
        exit 1
    fi
else
    echo "ERROR: cannot read $config_file, no copy was made" >&2
    exit 1
fi

# sed is a stream editor, we input an option and add that option with a new value
# here i gotta be honest i was completely lost and didnt know how to 
# do a subtitute of text for when a new value is set
# then the LLM gave me the idea to use sed. 
sed -i "s|^$setting=.*|$setting=$new_value|" "$config_file"

# Read the file again after the change
# saved_value is like an empty box that gets filled later, from the file,
# after the script has changed it. That way it shows what is really there
# LLM-suggested, it took me a while to get why it has to be read again
saved_line="$(grep "^${setting}=" "$config_file")"
saved_value="${saved_line##*=}"


# Confirmation: does saved_value match new_value?
# If they match, the change is really in the file and it says SUCCESS
# If not, it fails with an error and shows where the backup is.
# This can happen if the new value has a pipe in it: sed uses pipes to know where the
# start, the replacement and the end are, so one extra makes it flip out
if [  "$saved_value" = "$new_value"  ];then
    echo "SUCCESS: new value has been added"
else
    echo "ERROR: wrong value, check $backup_file" >&2
    exit 1
fi

