#!/bin/bash
# Renew the vault client identity of the opencode container (every 90 days).
# CSR generated here; signing happens on the CA host (CA key never leaves).
# Run: NODE2=user@host OPENBAO_DIR=/path/to/openbao BOUND_CIDRS=192.0.2.0/24 bash scripts/vault-client-renew.sh
set -euo pipefail
DIR="$(cd "$(dirname "$0")/.." && pwd)/vault-client"
NODE2="${NODE2:?set NODE2=user@host}"
OPENBAO_DIR="${OPENBAO_DIR:?set OPENBAO_DIR=<openbao dir on CA host>}"
BOUND_CIDRS="${BOUND_CIDRS:?set BOUND_CIDRS=<cidr>}"

openssl req -new -newkey ed25519 -nodes -keyout "$DIR/vault-client.key" \
  -subj "/CN=opencode-agent" -out /tmp/agent.csr 2>/dev/null
chmod 600 "$DIR/vault-client.key"
scp "$NODE2:$OPENBAO_DIR/ca/client-ca.pem" "$DIR/client-ca.pem"
scp /tmp/agent.csr "$NODE2:/tmp/"

echo "→ signature sur $NODE2 (mot de passe SSH ; token root si demandé)"
ssh -t "$NODE2" "OPENBAO_DIR=$(printf '%q' "$OPENBAO_DIR") BOUND_CIDRS=$(printf '%q' "$BOUND_CIDRS") bash -s" <<'REMOTE'
cd "$OPENBAO_DIR"
VT=$(bao print token 2>/dev/null) || { read -rsp "Root token: " VT; echo; }
openssl x509 -req -in /tmp/agent.csr -CA ca/client-ca.pem -CAkey ca/client-ca.key \
  -CAcreateserial -days 90 -extfile <(printf "extendedKeyUsage=clientAuth") \
  -out /tmp/agent-client.crt
curl -sS -X POST -H "X-Vault-Token: $VT" \
  -d "$(jq -n --arg c "$(cat /tmp/agent-client.crt)" --arg cidr "$BOUND_CIDRS" '{certificate:$c,policies:"ai-agent-sign",bound_cidrs:$cidr,token_ttl:"60m",token_max_ttl:"24h"}')" \
  http://127.0.0.1:3020/v1/auth/cert/certs/opencode-agent
rm /tmp/agent.csr
REMOTE

scp "$NODE2:/tmp/agent-client.crt" "$DIR/vault-client.crt"
ssh "$NODE2" 'rm -f /tmp/agent-client.crt'

cd "$(dirname "$DIR")"
docker compose up -d --force-recreate opencode
echo "✅ nouveau cert client en place (90 j) — container recréé"
