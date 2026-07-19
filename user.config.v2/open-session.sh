#!/bin/bash



case "$PAM_TYPE" in
    open_session) ;;
    *) exit 0 ;;
esac

SESSIONS=/selfserviac/sessions
SESSIONS_FILE="$SESSIONS/user.sessions.json"
USERS=/selfserviac/users
USER_HISTORY="$USERS/user.history.json"
USER="$PAM_USER"
UID_NUM="$UID_NUM"
UNIT="ssh-timer-${USER}"

mkdir -p "$SESSIONS"



#
# Existing session state?
# Recover remaining quota.
#
if [ -f "$SESSIONS_FILE" ]; then
    exec /usr/local/sbin/new-session.sh
fi

NOW=$(date +%s)
cat > "$SESSIONS_FILE" <<EOF
{
  "user":"$USER",
  "login_time":$NOW,
  "last_seen":$NOW,
  "end_time":null,
  "total_time":0,
  "time_left":5400,
  "active":true,
  "end_reason":null
}
EOF



TIME=$(date)



if [ ! -d "$USERS" ]; then

  mkdir -p "$USERS"

  JSON=$(jq -n \
    --arg user "$USER" \
    --arg times "$TIME" \
    '{
      username: $user,
      uid: null,
      created: null,
      login_times: [$times],
      session_times: [],
      bash_history: [],
      commands: [],
      flagged_commands: [],
      errors: [],
      iso_volume: null
    }')

  echo "$JSON" > "$USER_HISTORY"
  chmod 777 "$USER_HISTORY"
  touch /selfserviac/users/user.error.log
  chmod 777 /selfserviac/users/user.error.log
fi



systemd-run \
    --quiet \
    --unit="$UNIT" \
    --on-active=5400s \
    /usr/bin/loginctl terminate-user "$USER"


exit 0