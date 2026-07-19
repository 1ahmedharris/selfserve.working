#!/bin/bash


USER_COMMANDS=/selfserviac/users/user.commands.json
TEMP_LOGS=/selfserviac/users/audit.temp.log



if [ ! -f "$USER_COMMANDS" ]; then
  touch "$USER_COMMANDS"
  chmod 777 "$USER_COMMANDS"
  touch "$TEMP_LOGS"
  chmod 777 "$TEMP_LOGS"
  python3 /usr/local/sbin/commands.py
fi



TMP=$(mktemp)

ausearch -k "user_commands" -i > "$TMP"

sort "$TMP" "$TEMP_LOGS" | uniq -u >> "$TEMP_LOGS"


python3 /usr/local/sbin/audit-collector.py

exit