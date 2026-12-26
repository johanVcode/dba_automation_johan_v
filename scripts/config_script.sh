#!/usr/bin/env bash

set -u

# variables
## path
config_folder="./config"
config_file="$config_folder/database.conf"
backup_path="$config_folder/backups"

## values
setting="$1"
new_value="$2"
timestamp="$(date +%Y%m%d-%H%M%S)"
backup_file="${backup_path}/${timestamp}_database.conf.bak"


# Making the folder, idempotent
mkdir -p 

# backup
if [  -f $config_file  ] && [  -r $config_file  ]; then
     cp "$config_file" "$backup_file"
else
    exit 1
fi

# test
echo "change $setting to $new_value in $config_file path: $backup_path"

