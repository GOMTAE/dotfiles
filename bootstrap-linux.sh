#!/usr/bin/env sh
# The root-only Linux and WSL steps that home-manager cannot do. Safe to run again.
set -eu

DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)

if [ "$(id -u)" -eq 0 ]; then
  as_root() { "$@"; }
else
  as_root() { sudo "$@"; }
fi

echo "==> Claude Code managed settings"
as_root install -d -m 755 /etc/claude-code/managed-settings.d
as_root install -m 644 "$DIR/claude-managed.json" \
  /etc/claude-code/managed-settings.d/10-dotfiles.json

echo "==> bubblewrap and socat (Claude worker sandbox)"
# From apt on purpose: Ubuntu 24.04's AppArmor only allows /usr/bin/bwrap.
if command -v bwrap >/dev/null 2>&1 && command -v socat >/dev/null 2>&1; then
  echo "    already installed"
else
  as_root apt-get install -y bubblewrap socat
fi

if [ "$(id -u)" -ne 0 ] && command -v loginctl >/dev/null 2>&1; then
  echo "==> lingering, so user services start at boot"
  as_root loginctl enable-linger "$(id -un)"
fi

if [ -e /proc/sys/fs/binfmt_misc/WSLInterop ] && [ "$(ps -p 1 -o comm=)" != systemd ]; then
  echo "WSL: add 'systemd=true' under '[boot]' in /etc/wsl.conf, then run 'wsl --shutdown'." >&2
fi

echo "==> Done. Still yours: Tailscale (inside WSL), then hq setup."
