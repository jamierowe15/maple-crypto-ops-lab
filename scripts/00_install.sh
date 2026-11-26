#!/usr/bin/env bash
# Phase 0 - install the free tools this lab uses (Ubuntu / WSL2).
set -euo pipefail
PHASE=install; source "$(dirname "$0")/common.sh"
banner "Phase 0: Install tools"

need=()
for pkg in openssl softhsm2 opensc jq python3 curl gpg lsb-release; do
  dpkg -s "$pkg" >/dev/null 2>&1 || need+=("$pkg")
done
if ((${#need[@]})); then
  step "Installing: ${need[*]}"
  sudo apt-get update -qq
  sudo apt-get install -y -qq "${need[@]}"
else
  step "Base packages already installed"
fi

if ! command -v vault >/dev/null 2>&1; then
  step "Installing HashiCorp Vault from the official HashiCorp apt repository"
  curl -fsSL https://apt.releases.hashicorp.com/gpg \
    | sudo gpg --dearmor --yes -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" \
    | sudo tee /etc/apt/sources.list.d/hashicorp.list >/dev/null
  sudo apt-get update -qq
  sudo apt-get install -y -qq vault
else
  step "Vault already installed"
fi

step "Tool versions"
note "$(openssl version)"
note "$(softhsm2-util --version 2>/dev/null | head -1 | sed 's/^/SoftHSM /')"
note "$(vault version 2>/dev/null || echo 'Vault not found')"
check "OpenSSL available"   command -v openssl
check "SoftHSM2 available"  command -v softhsm2-util
check "pkcs11-tool available" command -v pkcs11-tool
check "Vault available"     command -v vault
