ui            = true
disable_mlock = true

storage "raft" {
  path    = "/openbao/data"
  node_id = "node2"
}

# TLS terminated at Traefik (vault.ia.armanoide.net) — LAN is a segmented safe net
listener "tcp" {
  address     = "0.0.0.0:8200"
  tls_disable = "true"
}

listener "tcp" {
  address            = "0.0.0.0:8250"
  tls_cert_file = "/openbao/certs/vault-listener.crt"
  tls_key_file  = "/openbao/certs/vault-listener.key"
  tls_client_ca_file = "/openbao/certs/client-ca.pem"
  tls_require_and_verify_client_cert = true
}

api_addr     = "https://vault.ia.armanoide.net"
cluster_addr = "http://127.0.0.1:8201" # single-node raft, required with tls_disable

# OpenBao 2.x: audit is declarative only (API blocked since CVE-2025-6000).
# Syntax is audit "<type>" "<name>" + options{} — audit_device {} is silently ignored.
audit "file" "openbao-audit" {
  # description = "Vault access audit"
  description = "Audit des accès au coffre"

  options {
    file_path = "/openbao/data/audit.log"
    mode      = "0600"
    format    = "json"
    log_raw   = "false"
  }
}
