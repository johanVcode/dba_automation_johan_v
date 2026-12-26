#!/usr/bin/env bash

set -u

# variables
## path
config_folder="./config"
config_file="$config_folder/database.conf"
backup_path="$config_folder/backups"

## values
setting="${1:-}" #setting made when we type it
new_value="${2:-}" #value made when we type it
timestamp="$(date +%Y%m%d-%H%M%S)" #timestamp
backup_file="${backup_path}/${timestamp}_database.conf.bak" #timestamp the backup file, so we dont lose the previous settings
lines="$(grep "^${setting}=" "$config_file")" #finds the whole line, key and value
value="${lines##*=}" #keeps the value but removes the key


# List keys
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

# Banana test for failure
if [  -z "$lines"  ];then
    echo
    echo "ERROR: no $setting" >&2
    echo
    exit 1
fi

# List values with keys
if [  "$#" -eq 1 ];then
    echo
    echo "$lines"
    echo
    echo "To change the value: bash scripts/config_script.sh <new value>"
    echo "EXAMPLE: bash scripts/config_script.sh database_name cooler_company"
    echo 
    exit 0
fi

# Creates folder
if ! mkdir -p "$backup_path"; then
    echo "ERROR: cannot create path: $backup_path" >&2
    exit 1
fi 

# timestamped backup
if [  -f $config_file  ] && [  -r $config_file  ]; then
     cp "$config_file" "$backup_file"
else
    echo "ERROR: cannot read $config_file, no copy was made" >&2
    exit 1
fi

sed -i "s|^$setting=.*|$setting=$new_value|" "$config_file"

# Read the file again
saved_line="$(grep "^${setting}=" "$config_file")"
saved_value="${saved_line##*=}"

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

