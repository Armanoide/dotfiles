#!/bin/bash
# One-shot provisioning of the read-only SSH agent account on a Linux host.
# Run ON THE TARGET: sudo env NODE1=user@host bash provision-ssh-agent.sh
set -euo pipefail
NODE1="${NODE1:?set NODE1=user@host}"

id agent >/dev/null 2>&1 || useradd -m -s /bin/sh agent
usermod -aG adm agent
mkdir -p /home/agent/.ssh

scp "$NODE1:/home/agent/ssh-read-only.sh" /tmp/
scp "$NODE1:/home/agent/ssh-read-only.env" /tmp/
cp /tmp/ssh-read-only.sh /home/agent/
cp /tmp/ssh-read-only.env /home/agent/
rm -f /tmp/ssh-read-only.sh /tmp/ssh-read-only.env
chown -R agent:agent /home/agent
chmod 700 /home/agent/ssh-read-only.sh

printf 'Match User agent\n    ForceCommand /home/agent/ssh-read-only.sh\n    AllowTcpForwarding no\n    X11Forwarding no\n' > /etc/ssh/sshd_config.d/99-agent-jail.conf
sshd -t && systemctl reload ssh

# self-test: jail must accept a read command and refuse rm
sudo -u agent env SSH_ORIGINAL_COMMAND='cat /etc/hostname' sh /home/agent/ssh-read-only.sh
sudo -u agent env SSH_ORIGINAL_COMMAND='rm -rf /tmp/x' sh /home/agent/ssh-read-only.sh 2>/dev/null \
  && { echo "❌ jail fail-open"; exit 1; } || true
echo "✅ compte agent + jail prêts sur $(hostname)"
