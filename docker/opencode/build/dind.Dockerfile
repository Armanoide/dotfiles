# Generic DinD sandbox — autonomous docker daemon + sshd (pubkey only).
# Base is Alpine (docker:dind) — apk, not apt.
FROM docker:dind

# nftables: Docker 29 dockerd uses nft for NAT — without it, port publishing
# and outbound traffic from test containers silently break (Ports: {}).
RUN apk add --no-cache openssh-server nftables \
    && mkdir -p /run/sshd /root/.ssh \
    && ssh-keygen -A

COPY entrypoints/dind-entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 22 2375
ENTRYPOINT ["/entrypoint.sh"]
