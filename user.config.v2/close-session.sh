#!/bin/bash

case "$PAM_TYPE" in
    close_session) ;;
    *) exit 0 ;;
esac

SESSIONS=/selfserviac/sessions
USERS=/selfserviac/users
SESSIONS_FILE="$SESSIONS/user.sessions.json"
USER_HISTORY="$USERS/user.history.json"
USER="$PAM_USER"
UNIT="ssh-timer-${USER}"

if [ -f "$SESSIONS_FILE" ]; then

  NOW=$(date +%s)

  LOGIN_TIME=$(jq -r '.login_time' "$SESSIONS_FILE")
  TOTAL_TIME=$(jq -r '.total_time' "$SESSIONS_FILE")

  SESSION_TIME=$((NOW - LOGIN_TIME))
  NEW_TOTAL=$((TOTAL_TIME + SESSION_TIME))
  TIME_LEFT=$((5400 - NEW_TOTAL))

  if [ "$TIME_LEFT" -lt 0 ]; then
    TIME_LEFT=0
  fi

  TMP=$(mktemp)

  jq \
    --argjson now "$NOW" \
    --argjson total "$NEW_TOTAL" \
    --argjson time_left "$TIME_LEFT" \
    '
    .last_seen=$now |
    .end_time=$now |
    .total_time=$total |
    .time_left=$time_left |
    .active=false |
    .end_reason="logout"
    ' \
    "$SESSIONS_FILE" > "$TMP" &&
    mv "$TMP" "$SESSIONS_FILE"
fi



SESSION_TIME_MINUTES=$((SESSION_TIME / 60))

if [ -f "$USER_HISTORY" ]; then

  TMP2=$(mktemp)

  jq \
    --arg session "$SESSION_TIME_MINUTES" \
    '.session_times+=[$session]' \
    "$USER_HISTORY" > "$TMP2" &&
    mv "$TMP2" "$USER_HISTORY"
fi


export USER_NAME="$USER"

python3 /usr/local/sbin/error-collector.py

systemctl stop "${UNIT}.timer" 2>/dev/null


exit 0