#!/usr/bin/env bash

set -u

# variables
## path
config_folder="./config"
config_file="$config_folder/database.conf"
backup_path="$config_folder/backups"

## values
setting="${1:-}"
new_value="${2:-}"
timestamp="$(date +%Y%m%d-%H%M%S)"
backup_file="${backup_path}/${timestamp}_database.conf.bak"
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
    echo 
    exit 2
fi

# New changes
saved_value="$(grep "^${setting}=" "$config_file")"
saved_line="${saved_value##*=}"
echo "$saved_line"

# Creates folder
if ! mkdir -p "$backup_path"; then
    echo "ERROR: cannot create path: $backup_path "
    exit 3
fi 

# timestamped backup
if [  -f $config_file  ] && [  -r $config_file  ]; then
     cp "$config_file" "$backup_file"
else
    exit 4
fi

# test
echo "change $setting to $new_value in $config_file path: $backup_path"

