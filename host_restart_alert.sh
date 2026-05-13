#!/bin/bash
# server-reboot-alert — https://github.com/Komorebihost/server-reboot-alert

# Recipient email
# Single  : EMAIL="admin@example.com"
# Multiple: EMAIL="admin@example.com,ops@example.com"
EMAIL="root"
HOST="$(hostname -f)"
DATE="$(date +'%d/%m/%Y')"
TIME="$(date +'%T')"
UPTIME="$(uptime -p)"
KERNEL="$(uname -r)"
LOG_LINES="${LOG_LINES:-70}"

# Previous boot logs — skip if this is the very first boot
if ! journalctl -b -1 --no-pager -q &>/dev/null; then
    exit 0
fi

REBOOT_LOG=$(journalctl -b -1 --no-pager -q \
    | grep -Ei 'recover|power|shut.?down|rsyslogd|ups|kernel|oom|panic|watchdog|reboot|halt|emergency|critical' \
    | grep -Ev 'starting|watching system buttons|Stopped Cleaning Up|Started Crash recovery kernel|NetworkManager|systemd-logind' \
    | tail -n "$LOG_LINES")

if [[ -z "$REBOOT_LOG" ]]; then
    exit 0
fi

mail -s "[ALERT] Server reboot: $HOST — $DATE $TIME" "$EMAIL" <<MAIL_EOF
Server   : $HOST
Date     : $DATE at $TIME
Uptime   : $UPTIME
Kernel   : $KERNEL

Relevant log entries from the previous boot (last $LOG_LINES lines):
------------------------------------------------------------
$REBOOT_LOG
------------------------------------------------------------

To change the alert recipient, set the EMAIL variable in /etc/default/server-reboot-alert
or edit this script directly.
MAIL_EOF
