#!/bin/bash
# Config-gen module: auth.json generation + opencode.json guard.

generate_auth_config() {
    echo "Generating auth.json..."
    local prov_id="${OPENCODE_PROVIDER_ID}"
    local api_key="${OPENCODE_API_KEY}"
    if [[ -n "$api_key" && ! $api_key == sk-* ]]; then
        api_key="sk-$api_key"
    fi
    jq -n --arg id "$prov_id" --arg key "$api_key" \
      '{ ($id): { "type": "api", "key": $key } }' > "$DATA_DIR/auth.json"
}

generate_opencode_config() {
    # never regenerate opencode.json: static template fed by {env:VAR}.
    if [[ ! -s "$CONFIG_DIR/opencode.json" ]]; then
        echo "WARN: $CONFIG_DIR/opencode.json missing or empty - restore from /backups, do not regenerate here." >&2
    else
        echo "opencode.json: static template verified, not regenerated"
    fi
}
