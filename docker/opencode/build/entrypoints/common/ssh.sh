#!/bin/bash
# SSH module: per-connection mTLS OpenBao login -> ephemeral 10min signed cert -> ssh; nothing persists on disk.

OPENBAO_URL="${OPENBAO_URL:?OPENBAO_URL required}"
OPENBAO_RESOLVE="${OPENBAO_RESOLVE:?OPENBAO_RESOLVE required}"
OPENBAO_CERT="/home/opencode/.openbao/openbao-client.crt"
OPENBAO_KEY="/home/opencode/.openbao/openbao-client.key"
OPENBAO_CA="/home/opencode/.openbao/openbao-ca.pem"

create_ssh_wrapper() {
    local name="$1"
    local target_host="$2"
    local ssh_user="$3"
    local shell_type="$4"
    local wrapper_path="/usr/local/bin/ssh-${name}"

    echo "Creating 'ssh-${name}' wrapper -> ${ssh_user}@${target_host}..."

    echo -e "Host ${target_host}\n\tStrictHostKeyChecking no\n\tUser ${ssh_user}\n" >> /home/opencode/.ssh/config
    chmod 600 /home/opencode/.ssh/config

    # base64 roundtrip preserves quotes/globs across the 3 quoting layers (local bash -> wrapper -> remote shell).
    sudo tee "$wrapper_path" > /dev/null <<EOF
#!/bin/bash
# Ephemeral SSH identity per invocation; nothing survives the connection.
set -e
EPH=\$(mktemp -u /tmp/ssh-eph.XXXXXX)
cleanup() { rm -f "\$EPH" "\$EPH.pub" "\$EPH-cert.pub"; }
trap cleanup EXIT

token=\$(curl -sf --max-time 10 -X POST \\
    --cert ${OPENBAO_CERT} --key ${OPENBAO_KEY} --cacert ${OPENBAO_CA} --resolve ${OPENBAO_RESOLVE} \\
    ${OPENBAO_URL}/v1/auth/cert/login | python3 -c 'import sys,json;print(json.load(sys.stdin)["auth"]["client_token"])')

ssh-keygen -t ed25519 -f "\$EPH" -N "" -q
curl -sf --max-time 10 -X POST --cert ${OPENBAO_CERT} --key ${OPENBAO_KEY} --cacert ${OPENBAO_CA} \\
    -H "X-Vault-Token: \$token" \\
    --resolve ${OPENBAO_RESOLVE} \\
    -d "\$(python3 -c 'import json,sys;print(json.dumps({"public_key":open(sys.argv[1]).read().strip(),"ttl":"10m"}))' "\$EPH.pub")" \\
    ${OPENBAO_URL}/v1/ssh/sign/ai-agent-role | python3 -c 'import sys,json;print(json.load(sys.stdin)["data"]["signed_key"])' > "\$EPH-cert.pub"

if [ \$# -eq 0 ]; then
    exec ssh -i "\$EPH" -i "\$EPH-cert.pub" ${target_host} -t "${shell_type} -l"
fi
B64=\$(printf '%s' "\$*" | base64 -w0)
exec ssh -i "\$EPH" -i "\$EPH-cert.pub" ${target_host} -T "${shell_type} -lc 'echo \$B64 | base64 -d | sh'"
EOF
    sudo chmod +x "$wrapper_path"
}

setup_ssh_key() {
    mkdir -p /home/opencode/.ssh && chmod 700 /home/opencode/.ssh
    : > /home/opencode/.ssh/config && chmod 600 /home/opencode/.ssh/config

    if [ -f /home/opencode/.openbao/ssh-host.key ]; then
        cp /home/opencode/.openbao/ssh-host.key /home/opencode/.ssh/id_host_access
        chmod 600 /home/opencode/.ssh/id_host_access
    fi

    if [ -f /home/opencode/.openbao/ssh-sandbox.key ]; then
        cp /home/opencode/.openbao/ssh-sandbox.key /home/opencode/.ssh/id_sandbox
        chmod 600 /home/opencode/.ssh/id_sandbox
    fi

    # DinD sandbox: static key, root.
    echo -e "Host dind\n\tHostName dind\n\tPort 22\n\tUser root\n\tIdentityFile /home/opencode/.ssh/id_sandbox\n\tIdentitiesOnly yes\n\tStrictHostKeyChecking no\n" >> /home/opencode/.ssh/config

    if [ ! -f "$OPENBAO_CERT" ] || [ ! -f "$OPENBAO_KEY" ]; then
        echo "ERROR: openbao client identity missing — ssh-* wrappers will fail" >&2
    fi

    # host target uses a static key until a macOS agent account exists.
    if [ -n "$HOST_SSH_USER" ]; then
        # bk/scp use bare scp (no -i): static identity block required.
        echo -e "Host host.docker.internal\n\tHostName host.docker.internal\n\tUser ${HOST_SSH_USER}\n\tIdentityFile /home/opencode/.ssh/id_host_access\n\tIdentitiesOnly yes\n\tStrictHostKeyChecking no\n" >> /home/opencode/.ssh/config

        sudo tee /usr/local/bin/ssh-host > /dev/null <<EOF
#!/bin/bash
# shortcut: static key until macOS agent account exists, then switch to cert flow like the others
if [ \$# -eq 0 ]; then
    exec ssh -i /home/opencode/.ssh/id_host_access -o IdentitiesOnly=yes -o StrictHostKeyChecking=no -l ${HOST_SSH_USER} host.docker.internal -t "zsh -l"
fi
B64=\$(printf '%s' "\$*" | base64 -w0)
exec ssh -i /home/opencode/.ssh/id_host_access -o IdentitiesOnly=yes -o StrictHostKeyChecking=no -l ${HOST_SSH_USER} host.docker.internal -T "zsh -lc 'echo \$B64 | base64 -d | sh'"
EOF
        sudo chmod +x /usr/local/bin/ssh-host
    fi

    for env_var in $(env | grep '_SSH_HOST=' | cut -d= -f1); do
        local name="${env_var%_SSH_HOST}"
        [[ "$name" == "HOST" ]] && continue
        local target_host="${!env_var}"
        local ssh_user_var="${name}_SSH_USER"
        local ssh_shell_var="${name}_SSH_SHELL"
        local ssh_user="${!ssh_user_var:-agent}"
        local ssh_shell="${!ssh_shell_var:-zsh}"
        local name_lower
        name_lower=$(echo "$name" | tr '[:upper:]' '[:lower:]')
        create_ssh_wrapper "$name_lower" "$target_host" "$ssh_user" "$ssh_shell"
    done
}
