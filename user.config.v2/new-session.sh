#!/bin/bash

case "$PAM_TYPE" in
    open_session) ;;
    *) exit 0 ;;
esac

SESSIONS=/selfserviac/sessions
USERS=/selfserviac/users
SESSIONS_FILE="$SESSIONS/user.sessions.json"
USER_HISTORY="$USERS/user.history.json"
USER="$PAM_USER"
UNIT="ssh-timer-${USER}"


[ -f "$SESSIONS_FILE" ] || exit 0

TIME_LEFT=$(jq -r '.time_left' "$FILE")

if [ "$TIME_LEFT" -le 0 ]; then
    exit 0
fi

NOW=$(date +%s)
TMP=$(mktemp)
jq \
  --argjson now "$NOW" \
  '.login_time=$now |
  .last_seen=$now |
  .active=true' \
  "$SESSIONS_FILE" > "$TMP" &&
  mv "$TMP" "$SESSIONS_FILE"



LOGINS=$(date)
TMP2=$(mktemp)

jq \
  --arg logins "$LOGINS" \
  '.login_times+=[$logins]' \
  "$USER_HISTORY" > "$TMP2" &&
  mv "$TMP2" "$USER_HISTORY"


systemd-run \
    --quiet \
    --unit="$UNIT" \
    --on-active="${TIME_LEFT}s" \
    /usr/bin/loginctl terminate-user "$USER"

exit 0