#!/usr/bin/env bash
set -euo pipefail

# Keep upstream's service definition and bind it only to Umbriel sessions.
install -Dm644 /usr/share/noctalia/assets/noctalia.service /usr/lib/systemd/user/noctalia.service
sed -i 's/^# *WantedBy=umbriel-session\.target$/WantedBy=umbriel-session.target/' /usr/lib/systemd/user/noctalia.service
grep -qx 'WantedBy=umbriel-session.target' /usr/lib/systemd/user/noctalia.service
systemctl --global enable noctalia.service

# Atomic images ship defaults in /usr/etc; existing /etc files take precedence.
install -d /usr/etc/greetd
cat > /usr/etc/greetd/config.toml <<'CONFIG'
[terminal]
vt = 1

[default_session]
command = "/usr/bin/noctalia-greeter-session"
user = "greeter"
CONFIG
systemctl enable greetd.service
systemctl set-default graphical.target
