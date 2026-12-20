# node 26: rea-agents requires ^22.23.4 || ^24 || >=26.12.1; zlib.zstd* absent from node 20
FROM node:26-bookworm-slim@sha256:91800df00693b328158b9ed5ed77eb28d63afdba500fed37789eed57dc17e214

RUN apt-get update && apt-get install -y \
  git curl gh rsync python3 python3-pip python3-venv build-essential jq procps sudo \
  iputils-ping ca-certificates gnupg libssl-dev pkg-config tini \
  ripgrep unzip socat openssh-server \
  && rm -rf /var/lib/apt/lists/* \
  && pip3 install --break-system-packages graphifyy==0.9.112

# remove default node user: conflicts with UID 1000
RUN if getent passwd node; then userdel -r node; fi

RUN useradd -m -u 1000 -s /bin/bash opencode && \
  echo "opencode ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# terminfo xterm-ghostty: bookworm-slim lacks it; Ghostty SSH fails "missing or unsuitable terminal: xterm-ghostty"
COPY --chown=opencode:opencode terminfo/xterm-ghostty.ti /tmp/
RUN tic -x /tmp/xterm-ghostty.ti && rm /tmp/xterm-ghostty.ti

# Go toolchain installed at runtime into named volume /usr/local/go (common/toolchains.sh)
ENV GO_VERSION=1.22.5 \
  GOPATH=/home/opencode/go

RUN mkdir -p /home/opencode/.local/share/opencode/log \
  /home/opencode/.config/opencode \
  /home/opencode/app && \
  chown -R opencode:opencode /home/opencode

WORKDIR /home/opencode/app

# opencode pinned (npm tarball): a silent rebuild must not pull a broken release.
# Bump = OPENCODE_VERSION + OPENCODE_SHA1 (sha1sum of npm .tgz).
ARG OPENCODE_VERSION=2.6.4
ARG OPENCODE_SHA1=27fb787fa58bc20163ed8ffb2ddbe1caafd4e8a3
USER opencode
RUN curl -fsSL --retry 3 -o /tmp/oc.tgz \
     "https://registry.npmjs.org/@opencode/cli-linux-arm64/-/cli-linux-arm64-${OPENCODE_VERSION}.tgz" \
  && echo "${OPENCODE_SHA1}  /tmp/oc.tgz" | sha1sum -c - \
  && mkdir -p ~/.opencode/bin \
  && tar -xzf /tmp/oc.tgz -C /tmp \
  && install -m 0755 /tmp/package/bin/opencode ~/.opencode/bin/opencode \
  && rm -rf /tmp/oc.tgz /tmp/package

RUN mkdir -p ~/.npm-global && \
  npm config set prefix '~/.npm-global'

ENV PATH="/home/opencode/.npm-global/bin:/home/opencode/.local/bin:/home/opencode/.opencode/bin:${PATH}"

# no || true: a broken image must fail the build.
RUN npm install -g --fetch-retries=3 uipro-cli@2.2.3 defuddle@0.19.13

# CBM (codebase-memory-mcp) pinned upstream binary (SHA-256 verified).
# Bump = release URL + SHA-256.
RUN curl -fsSL --retry 3 -o /tmp/cbm.tgz https://github.com/DeusData/codebase-memory-mcp/releases/download/v0.12.1/codebase-memory-mcp-linux-arm64-portable.tar.gz \
  && echo "ed0f1f548cd79b121c401c2e9f7841c189a001af26d3768368088c24f6a53533  /tmp/cbm.tgz" | sha256sum -c - \
  && mkdir -p /home/opencode/.local/bin \
  && tar -xzf /tmp/cbm.tgz -C /home/opencode/.local/bin codebase-memory-mcp \
  && mv /home/opencode/.local/bin/codebase-memory-mcp /home/opencode/.local/bin/codebase-memory-mcp.tmp \
  && install -m 0755 /home/opencode/.local/bin/codebase-memory-mcp.tmp /home/opencode/.local/bin/codebase-memory-mcp \
  && rm -f /home/opencode/.local/bin/codebase-memory-mcp.tmp /tmp/cbm.tgz

# yt-dlp standalone binary (YouTube audio/metadata for video-transcribe).
# Bump = release URL + SHA-256.
RUN curl -fsSL --retry 3 -o /tmp/yt-dlp https://github.com/yt-dlp/yt-dlp/releases/download/2026.11.23/yt-dlp \
  && echo "e8665ed64d6b9172773e812f891fb707a0cb1ee8d9ef4fc1acb00cabee4c5256  /tmp/yt-dlp" | sha256sum -c - \
  && sudo install -m 0755 /tmp/yt-dlp /usr/local/bin/yt-dlp \
  && rm -f /tmp/yt-dlp

# skills init non-blocking: failure traced, build still green.
RUN graphify install --platform opencode || echo "WARN: graphify install failed" | tee -a /home/opencode/.build-warnings.log; \
  uipro init --ai opencode --global || echo "WARN: uipro init failed" | tee -a /home/opencode/.build-warnings.log; \
  true

# bun: required by opencode npm plugin auto-install.
RUN npm install -g bun@1.5.0

# REA (reverse-engineering MCP) pinned npm tarball (SHA-256).
# Bump = REA_VERSION + REA_SHA256 (sha256sum of registry .tgz).
ARG REA_VERSION=6.8.0
ARG REA_SHA256=8d542ec76a9cb350584b60a6c9c088706ff812d5bb5b094c20c95b6dc25698bb
RUN curl -fsSL --retry 3 -o /tmp/rea.tgz \
     "https://registry.npmjs.org/rea-agents/-/rea-agents-${REA_VERSION}.tgz" \
  && echo "${REA_SHA256}  /tmp/rea.tgz" | sha256sum -c - \
  && npm install -g /tmp/rea.tgz \
  && rm -f /tmp/rea.tgz

# Rex (terminal multiplexer) pinned stable-commit tarball.
# Bump = URL (stable commit) + REX_SHA256.
ARG REX_SHA256=8668f9a895c444e18c6df83094e290cdb920c5ae7cbc92eb4d3e12fc10d05cea
USER root
RUN curl -fsSL --retry 3 -o /tmp/rex.tgz \
     "https://blob.superlogical.com/download/rex/stable/fd6318a2a8b1aeb29f554dc25d55aaaa8febbdb0/rex-linux-arm64.tar.gz" \
  && echo "${REX_SHA256}  /tmp/rex.tgz" | sha256sum -c - \
  && tar -xzf /tmp/rex.tgz -C /tmp \
  && install -m 0755 /tmp/rex /usr/local/bin/rex \
  && ln -sf rex /usr/local/bin/rex-open \
  && rm -f /tmp/rex.tgz /tmp/rex \
  && rex version

# smoke test: required binaries must exist or the build fails.
USER opencode
RUN command -v defuddle && command -v bun && command -v graphify && command -v uipro \
  && command -v rea && command -v rex \
  && test -x /home/opencode/.opencode/bin/opencode \
  && defuddle --version && rex version && opencode --version \
  && echo "toolchain smoke OK"

USER root
COPY entrypoints/ /usr/local/bin/entrypoints/
RUN chmod +x /usr/local/bin/entrypoints/*.sh /usr/local/bin/entrypoints/common/*.sh && \
  chown -R opencode:opencode /usr/local/bin/entrypoints

USER opencode
ENV PATH="/backups/bin:/home/opencode/.opencode/bin:/home/opencode/.npm-global/bin:/home/opencode/.local/bin:${PATH}"
# login shells: profile.d drop-in survives rebuild.
USER root
RUN echo 'export PATH="/backups/bin:/home/opencode/.opencode/bin:/home/opencode/.npm-global/bin:$PATH"' > /etc/profile.d/backups-bin.sh && chmod 0644 /etc/profile.d/backups-bin.sh
USER opencode
SHELL ["/bin/bash", "-c"]

USER root

COPY sshd_config.tui /etc/ssh/sshd_config.tui

RUN install -d -m 0755 /run/sshd \
    && install -d -m 0700 -o opencode -g opencode /home/opencode/.ssh \
    && install -d -m 0755 -o opencode -g opencode /etc/ssh/hostkeys


# toolchain mount points (named volumes populated on first boot)
USER root
RUN install -d -m 0755 /usr/local/go \
    && install -d -m 0755 -o opencode -g opencode /home/opencode/.rustup /home/opencode/.cargo

USER opencode

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/entrypoints/tui.sh"]
