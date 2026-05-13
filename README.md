# server-reboot-alert

Sends an email alert after every server reboot with a filtered excerpt of the previous boot's system logs.

Uses `@reboot` cron and `journalctl -b -1` — no daemons, no dependencies beyond a working MTA.

> **Disclaimer:** This tool is a best-effort notification aid. It should not be your only line of defence against unexpected reboots. Always monitor your servers with a proper uptime and alerting system. The authors accept no liability for missed or delayed alerts, or any issues arising from the use of this software.

---

## Features

- Emails on every reboot, 15 seconds after boot to allow network and mail to come up
- Filters the previous boot's logs for shutdown, power loss, UPS, OOM, kernel panic, watchdog and emergency events
- Includes hostname, date, uptime and kernel version in the email body
- Defaults to `root` — works out of the box with no configuration
- Configurable recipient(s) and log line count via `/etc/default/server-reboot-alert`
- Skips silently if no previous boot exists (e.g. first boot after a fresh install)

**Example alert:**

```
Server   : server.example.com
Date     : 13/05/2025 at 03:42:11
Uptime   : up 2 minutes
Kernel   : 6.1.0-21-amd64

Relevant log entries from the previous boot (last 70 lines):
------------------------------------------------------------
May 12 23:11:04 server kernel: ACPI: Preparing to enter system sleep state S5
May 12 23:11:04 server systemd[1]: Reached target System Power Off.
...
------------------------------------------------------------
```

---

## Requirements

| Component | Notes |
|---|---|
| Linux with systemd | `journald` required |
| bash 4.x+ | |
| `mail` | `mailutils` or `bsd-mailutils` |
| Working MTA | Postfix, Exim, or msmtp relay |

---

## Installation

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Komorebihost/server-reboot-alert/main/install.sh)
```

The installer:
1. Downloads `host_restart_alert.sh` to `/usr/local/bin/`
2. Creates `/etc/default/server-reboot-alert` with default settings (preserved on update)
3. Installs a cron job in `/etc/cron.d/server-reboot-alert`

No reboot required after installation.

---

## Configuration

Edit `/etc/default/server-reboot-alert`:

```bash
# Single recipient
EMAIL=root

# Multiple recipients (comma-separated, no spaces)
# EMAIL=admin@example.com,ops@example.com

# Number of log lines to include in the email
LOG_LINES=70
```

Changes take effect on the next reboot — no restart needed.

---

## Updating

Re-run the installer to fetch the latest version:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Komorebihost/server-reboot-alert/main/install.sh)
```

Your `/etc/default/server-reboot-alert` config is never overwritten during updates.

---

## Troubleshooting email delivery

Verify your MTA is working:

```bash
echo "test" | mail -s "test" you@example.com
```

If that fails:

```bash
# Check what MTA is installed and running
systemctl status postfix exim4 sendmail 2>/dev/null

# Check the mail log
tail -30 /var/log/mail.log
```

### Option: use msmtp as a lightweight relay

If no MTA is available, `msmtp` is the recommended alternative. No daemon required.

```bash
# Debian / Ubuntu
apt install msmtp msmtp-mta -y

# RHEL / Fedora
dnf install msmtp -y

# Arch
pacman -S msmtp
```

Configure `/etc/msmtprc`:

```
defaults
tls            on
tls_trust_file /etc/ssl/certs/ca-certificates.crt
logfile        /var/log/msmtp.log

account        default
host           mail.yourprovider.com
port           587
auth           on
from           notify@yourdomain.com
user           notify@yourdomain.com
password       yourpassword
```

```bash
chmod 600 /etc/msmtprc
```

---

## Uninstall

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Komorebihost/server-reboot-alert/main/uninstall.sh)
```

Or manually:

```bash
rm -f /usr/local/bin/host_restart_alert.sh
rm -f /etc/cron.d/server-reboot-alert
rm -f /etc/default/server-reboot-alert
```

---

## How it works

A `@reboot` cron job fires 15 seconds after every boot. The script calls `journalctl -b -1` to read log entries from the **previous** boot and filters them by known critical keywords. If any matches are found, an email is sent. If this is the first boot (no previous journal), the script exits silently.

---

## Disclaimer

> This project is an independent, community-developed tool. It is **not affiliated with, endorsed by, or supported by** any Linux distribution, systemd, or mail software vendor.
>
> Use at your own risk. The authors accept no responsibility for missed alerts, mail delivery failures, or any other issues arising from the use of this software.

---

## License

MIT License — © 2025 [Komorebihost](https://komorebihost.com)

Permission is hereby granted, free of charge, to any person obtaining a copy of this software to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the software, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the software.

**THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND.**

---

## Contributing

Issues and pull requests are welcome.  
Repository: [github.com/Komorebihost/server-reboot-alert](https://github.com/Komorebihost/server-reboot-alert)  
Website: [komorebihost.com](https://komorebihost.com)
