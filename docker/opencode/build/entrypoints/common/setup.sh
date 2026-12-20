#!/bin/bash
# Setup module: sources common/* modules in fixed order.

source /usr/local/bin/entrypoints/common/core.sh
source /usr/local/bin/entrypoints/common/logs.sh
source /usr/local/bin/entrypoints/common/config-gen.sh

common_setup() {
    fix_permissions
    setup_directories
    generate_auth_config
    generate_opencode_config
    rotate_logs
    echo "Config OK: auth.json generated, opencode.json preserved (template)"
}
