#!/bin/bash
# server-reboot-alert — https://github.com/Komorebihost/server-reboot-alert

# Load config — edit /etc/default/server-reboot-alert to change settings
[[ -f /etc/default/server-reboot-alert ]] && . /etc/default/server-reboot-alert

HOST="$(hostname -f)"
DATE="$(date +'%d/%m/%Y')"
TIME="$(date +'%T')"
UPTIME="$(uptime -p)"
KERNEL="$(uname -r)"

# Skip if no previous boot journal exists
if ! journalctl -b -1 --no-pager -q &>/dev/null; then
    exit 0
fi

REBOOT_LOG=$(journalctl -b -1 --no-pager -q \
    | grep -Ei 'recover|power|shut.?down|rsyslogd|ups|oom|panic|watchdog|reboot|halt|emergency|critical' \
    | grep -Ev 'UFW BLOCK|starting|watching system buttons|Stopped Cleaning Up|Started Crash recovery kernel|NetworkManager|systemd-logind' \
    | tail -n "$LOG_LINES")

[[ -z "$REBOOT_LOG" ]] && exit 0

mail -s "[ALERT] Server reboot: $HOST — $DATE $TIME" "$EMAIL" <<MAIL_EOF
Server   : $HOST
Date     : $DATE at $TIME
Uptime   : $UPTIME
Kernel   : $KERNEL

Relevant log entries from the previous boot (last $LOG_LINES lines):
------------------------------------------------------------
$REBOOT_LOG
------------------------------------------------------------

To change the alert recipient, edit /etc/default/server-reboot-alert
MAIL_EOF
