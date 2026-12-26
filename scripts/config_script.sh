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
    echo
    echo "ERROR: no $setting" >&2
    echo
    exit 1
fi

# Show the value of one key
# Runs when only a key is typed. Shows its value and explains how to change it,
# so you don't have to remember the command or open the config file
# More beginner friendly AND less prone to human error, win win
if [  "$#" -eq 1 ];then
    echo
    echo "$lines"
    echo
    echo "To change the value: bash scripts/config_script.sh <key> <new value>"
    echo "EXAMPLE: bash scripts/config_script.sh database_name cooler_company"
    echo 
    exit 0
fi

# Simple code block, and the one I'm most proud of
# Checks if the value in the file is the same as the new value
# If it is, it says so and exits normally: no backup, no change
# This makes the script idempotent: running it twice changes nothing the second time
if [  "$value" = "$new_value"  ];then
    echo
    echo "INFO: value is the same, nothing changed"
    echo
    exit 0
fi 


# Creates folder
# with a simple error if it cant create it, idk why i added the error
# but my philosphy tells me to do so just in case.
if ! mkdir -p "$backup_path"; then
    echo
    echo "ERROR: cannot create path: $backup_path" >&2
    echo
    exit 1
fi 

# timestamped backup
# backup file is created, -f = reguler file (not a directory or device file)
# -r file has read permission (for the user running the test)
# silent bug pointed out by LLM, this one i missed myself
# i would have never found it myself, NEVER! so i wanna point this out
# so the reason being is that we need to cp a file, but here
# we make a second statement so we dont get a silent bug
# so we do a reverse statement basically where we ask 
# if you cant cp the config_file to backup_file then exit
# or else it will just make the changes and not add a copy at all
# i dont quite understand it 100% why it wouldnt make a copy in backups folder. 
# and this is because of a lack of experiance
if [  -f $config_file  ] && [  -r $config_file  ]; then
    if ! cp "$config_file" "$backup_file"; then
        echo
        echo "ERROR: no backup was made" >&2
        echo
        exit 1
    fi
else
    echo
    echo "ERROR: cannot read $config_file, no copy was made" >&2
    echo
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
# If not, it fails with an error
if [  "$saved_value" = "$new_value"  ];then
    echo
    echo "SUCCESS: new value has been added"
    echo
else
    echo
    echo "ERROR: nothing changed" >&2
    echo
    exit 1
fi

