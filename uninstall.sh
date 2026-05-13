#!/bin/bash
# uninstall.sh — server-reboot-alert

set -euo pipefail

if [[ "$EUID" -ne 0 ]]; then
    echo "Run as root." >&2
    exit 1
fi

rm -f /usr/local/bin/host_restart_alert.sh
rm -f /etc/cron.d/server-reboot-alert
rm -f /etc/default/server-reboot-alert

echo "server-reboot-alert removed."
