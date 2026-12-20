#!/bin/bash
# Toolchains module: Go, Rust and Docker CLI installed at runtime into named volumes (idempotent).

GO_VERSION="${GO_VERSION:-1.22.5}"

setup_runtime_toolchains() {
    if [ ! -x /usr/local/go/bin/go ]; then
        echo "Installing Go ${GO_VERSION} into /usr/local/go (first boot, ~1 min)..."
        sudo mkdir -p /usr/local/go
        curl -fsSL "https://go.dev/dl/go${GO_VERSION}.linux-arm64.tar.gz" \
            | sudo tar -C /usr/local -xz
        echo "Go installed: $(/usr/local/go/bin/go version)"
    fi

    if [ ! -x "$HOME/.cargo/bin/cargo" ]; then
        echo "Installing rustup into ~/.rustup + ~/.cargo (first boot, ~2 min)..."
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \
            | sh -s -- -y --no-modify-path
        echo "Rust installed: $($HOME/.cargo/bin/cargo --version)"
    fi

    # Docker CLI — static binary for the DinD sandbox (tcp://dind:2375).
    # Pinned to the docker:dind server version; re-downloaded only after a rebuild.
    if [ ! -x /usr/local/bin/docker ]; then
        echo "Installing Docker CLI (static, first boot)..."
        curl -fsSL "https://download.docker.com/linux/static/stable/aarch64/docker-29.10.1.tgz" \
            | tar -xz -C /tmp docker/docker
        sudo install -m 0755 /tmp/docker/docker /usr/local/bin/docker
        rm -f /tmp/docker/docker
        echo "Docker CLI installed: $(/usr/local/bin/docker version --format '{{.Client.Version}}')"
    fi

    export PATH="$HOME/.cargo/bin:/usr/local/go/bin:$PATH"
    # Persist PATH for login shells: volumes mount over ~/.cargo at runtime,
    # so the hook must live in profile.d (written every boot, idempotent).
    echo 'export PATH="$HOME/.cargo/bin:/usr/local/go/bin:$PATH"' | sudo tee /etc/profile.d/runtime-toolchains.sh > /dev/null
    sudo chmod 0644 /etc/profile.d/runtime-toolchains.sh
}
