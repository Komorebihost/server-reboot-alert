#!/bin/bash
# install.sh — server-reboot-alert installer
# https://github.com/Komorebihost/server-reboot-alert

set -euo pipefail

SCRIPT_URL="https://raw.githubusercontent.com/Komorebihost/server-reboot-alert/main/host_restart_alert.sh"
INSTALL_PATH="/usr/local/bin/host_restart_alert.sh"
CRON_FILE="/etc/cron.d/server-reboot-alert"
ENV_FILE="/etc/default/server-reboot-alert"

if [[ "$EUID" -ne 0 ]]; then
    echo "Run as root." >&2
    exit 1
fi

echo "Downloading script..."
curl -fsSL "$SCRIPT_URL" -o "$INSTALL_PATH"
chmod +x "$INSTALL_PATH"

# Create env file only if it doesn't already exist
if [[ ! -f "$ENV_FILE" ]]; then
    cat > "$ENV_FILE" <<EOF
# server-reboot-alert configuration
# Set a custom recipient (single or comma-separated)
# EMAIL=root
# EMAIL=admin@example.com,ops@example.com
EMAIL=root
LOG_LINES=70
EOF
    echo "Config file created: $ENV_FILE"
fi

# Install cron job — loads env file first
cat > "$CRON_FILE" <<EOF
# server-reboot-alert
SHELL=/bin/bash
@reboot root sleep 15 && . /etc/default/server-reboot-alert && bash $INSTALL_PATH
EOF

echo ""
echo "Done. Script installed at $INSTALL_PATH"
echo "Edit $ENV_FILE to customise the recipient email."
echo "The alert will fire automatically on the next reboot."
