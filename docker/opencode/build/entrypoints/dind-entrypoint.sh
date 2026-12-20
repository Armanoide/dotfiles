#!/bin/sh
# Generic DinD sandbox: internal docker daemon (tcp://0.0.0.0:2375, no TLS —
# reachable only on the compose network) + sshd (pubkey only).
set -e

mkdir -p /run/sshd

cat > /etc/ssh/sshd_config <<'CFG'
Port 22
PermitRootLogin prohibit-password
PasswordAuthentication no
PubkeyAuthentication yes
CFG

export DOCKER_HOST=tcp://localhost:2375
DOCKER_TLS_CERTDIR= /usr/local/bin/dockerd-entrypoint.sh &

i=0
until docker version >/dev/null 2>&1; do
  i=$((i+1))
  [ $i -ge 30 ] && { echo "internal docker daemon did not come up" >&2; exit 1; }
  sleep 1
done

exec /usr/sbin/sshd -D
