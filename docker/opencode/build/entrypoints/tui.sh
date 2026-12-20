#!/bin/bash
# TUI entrypoint: root setup (sshd), then opencode user.
set -e

source /usr/local/bin/entrypoints/common/setup.sh
source /usr/local/bin/entrypoints/common/ssh.sh
source /usr/local/bin/entrypoints/common/toolchains.sh

# sshd needs root (container user is opencode)
sudo usermod -p "" opencode  # unlock: pubkey-only login, empty password
sudo install -d -m 0755 /run/sshd
# ssh-keygen -A concatenates the prefix into the path here -> generate keys explicitly (set -e fails loud).
if [ ! -f /etc/ssh/hostkeys/ssh_host_ed25519_key ]; then
  for k in rsa ecdsa ed25519; do
    sudo ssh-keygen -t $k -f /etc/ssh/hostkeys/ssh_host_${k}_key -N '' -q
  done
fi
sudo /usr/sbin/sshd -f /etc/ssh/sshd_config.tui

# export before any session starts so every pane (and opencode) gets truecolor.
export COLORTERM=truecolor

common_setup
setup_runtime_toolchains
setup_ssh_key
# Rex under opencode: stable socket UID 1000, no root-owned keys.
sudo chown -R opencode:opencode /home/opencode/.local/state/rex
/usr/local/bin/rex server start
/usr/local/bin/rex ls --json | jq -e '.sessions[] | select(.label=="opencode")' >/dev/null || /usr/local/bin/rex new opencode
# shared background service: owns sessions/DB; web UI via reverse proxy (host port 4096 -> 49374).
# empty password: stay localhost-only (never expose an unauthenticated service).
if [ -n "$OPENCODE_SERVER_PASSWORD" ]; then
  opencode service set hostname 0.0.0.0 || echo "WARN: service set hostname failed" >&2
  opencode service set password "$OPENCODE_SERVER_PASSWORD" || echo "WARN: service set password failed" >&2
else
  opencode service set hostname 127.0.0.1 || echo "WARN: service set hostname failed" >&2
  echo "WARN: OPENCODE_SERVER_PASSWORD empty - service stays localhost-only" >&2
fi
opencode service set port 49374 || echo "WARN: service set port failed" >&2
if [ -n "$OPENCODE_CORS_URL" ]; then
  opencode service set cors "$OPENCODE_CORS_URL" || echo "WARN: service set cors failed" >&2
else
  echo "WARN: OPENCODE_CORS_URL empty - cors not set" >&2
fi
opencode service start || echo "WARN: service start failed" >&2
echo "TUI mode — container stays alive for interactive sessions (sshd + rex)"

# agentix-server: LAN events pipe; tini reparents it, no supervisor/restart.
( "${AGENTIX_BIN:-/home/opencode/app/dev/tmux-agentix/target/release/agentix-server}" >/dev/null 2>&1 & ) || echo "WARN: agentix-server absent" >&2

exec tail -qF "$LOG_DIR/opencode.log" 2>/dev/null
