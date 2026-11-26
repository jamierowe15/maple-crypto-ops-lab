#!/usr/bin/env bash
# Phase 3 - HashiCorp Vault: secrets management, short-lived machine credentials,
# encryption-as-a-service with key rotation (Transit), and a Vault-run PKI.
# Runs Vault in DEV MODE (in-memory, auto-unsealed) - for learning only, never production.
set -euo pipefail
PHASE=vault; source "$(dirname "$0")/common.sh"
banner "Phase 3: HashiCorp Vault"

VB="${VAULT_BIN:-vault}"
command -v "$VB" >/dev/null 2>&1 || { [ "$VB" = vault ] && command -v bao >/dev/null 2>&1 && VB=bao; }
if ! command -v "$VB" >/dev/null 2>&1; then
  skip "Vault not installed - run scripts/00_install.sh"; exit 0
fi

V="$WORK/vault"; rm -rf "$V"; mkdir -p "$V"
export VAULT_ADDR="http://127.0.0.1:8200" VAULT_TOKEN="maple-root"   # dev-only root token

step "Start Vault dev server on 127.0.0.1:8200"
pkill -f "server -dev -dev-root-token-id=maple-root" 2>/dev/null || true
sleep 1
"$VB" server -dev -dev-root-token-id=maple-root -dev-listen-address=127.0.0.1:8200 > "$V/server.log" 2>&1 &
VPID=$!
trap 'kill $VPID 2>/dev/null || true' EXIT
for _ in $(seq 1 30); do "$VB" status >/dev/null 2>&1 && break; sleep 1; done
check "Vault is up and unsealed" bash -c "'$VB' status -format=json | jq -e '.sealed == false'"

step "Enable a file audit device (every request is logged - audit evidence)"
"$VB" audit enable file file_path="$EVID/vault_audit.log" >/dev/null
check "Audit device enabled" bash -c "'$VB' audit list | grep -q file"

# ---------------------------------------------------------------- secrets (KV v2)
step "Secrets: store, version and read an application secret (KV v2)"
"$VB" kv put secret/payments/db username=payments_app password='Lab-Only-P@ss-v1' >/dev/null
"$VB" kv put secret/payments/db username=payments_app password='Lab-Only-P@ss-v2' >/dev/null
note "current version: $("$VB" kv metadata get -format=json secret/payments/db | jq -r .data.current_version)"
check "Secret rotated to version 2"          bash -c "[ \"\$('$VB' kv get -field=password secret/payments/db)\" = 'Lab-Only-P@ss-v2' ]"
check "Version 1 still retrievable (rollback)" bash -c "[ \"\$('$VB' kv get -version=1 -field=password secret/payments/db)\" = 'Lab-Only-P@ss-v1' ]"

step "Least privilege: a read-only policy for the payments app"
"$VB" policy write payments-read - >/dev/null <<'EOF'
path "secret/data/payments/*" {
  capabilities = ["read"]
}
EOF

# ---------------------------------------------------------------- AppRole (dynamic, short-lived)
step "Machine identity: AppRole issues short-lived tokens (10 min TTL)"
"$VB" auth enable approle >/dev/null
"$VB" write auth/approle/role/payments-app token_policies=payments-read token_ttl=10m token_max_ttl=30m secret_id_ttl=60m >/dev/null
ROLE_ID=$("$VB" read -field=role_id auth/approle/role/payments-app/role-id)
SECRET_ID=$("$VB" write -f -field=secret_id auth/approle/role/payments-app/secret-id)
APP_TOKEN=$("$VB" write -field=token auth/approle/login role_id="$ROLE_ID" secret_id="$SECRET_ID")
check "App token can READ its secret"       env VAULT_TOKEN="$APP_TOKEN" "$VB" kv get secret/payments/db
check_fails "App token CANNOT WRITE the secret" env VAULT_TOKEN="$APP_TOKEN" "$VB" kv put secret/payments/db password=hacked
"$VB" kv put secret/hr/payroll api_key=lab-only >/dev/null
check_fails "App token CANNOT read other teams' secrets" env VAULT_TOKEN="$APP_TOKEN" "$VB" kv get secret/hr/payroll
check "App token expires within 10 minutes" bash -c "[ \$(VAULT_TOKEN='$APP_TOKEN' '$VB' token lookup -format=json | jq .data.ttl) -le 600 ]"
"$VB" token revoke "$APP_TOKEN" >/dev/null
check_fails "Revoked app token is refused"  env VAULT_TOKEN="$APP_TOKEN" "$VB" kv get secret/payments/db

# ---------------------------------------------------------------- Transit (key lifecycle)
step "Key management: Transit encryption key - encrypt, rotate, rewrap"
"$VB" secrets enable transit >/dev/null
"$VB" write -f transit/keys/card-data >/dev/null
PLAIN=$(printf '4111111111111111' | base64)   # standard public TEST card number
CT1=$("$VB" write -field=ciphertext transit/encrypt/card-data plaintext="$PLAIN")
note "ciphertext v1: ${CT1:0:40}..."
"$VB" write -f transit/keys/card-data/rotate >/dev/null
CT2=$("$VB" write -field=ciphertext transit/rewrap/card-data ciphertext="$CT1")
note "rewrapped  v2: ${CT2:0:40}..."
check "Key rotated to version 2"            bash -c "[ \$('$VB' read -format=json transit/keys/card-data | jq .data.latest_version) -eq 2 ]"
check "Rewrapped ciphertext uses key v2"    bash -c "[[ '$CT2' == vault:v2:* ]]"
check "Decrypts back to the original value" bash -c "[ \"\$('$VB' write -field=plaintext transit/decrypt/card-data ciphertext='$CT2' | base64 -d)\" = 4111111111111111 ]"
"$VB" write transit/keys/card-data/config min_decryption_version=2 >/dev/null
check_fails "Old v1 ciphertext refused after min_decryption_version=2" \
  "$VB" write transit/decrypt/card-data ciphertext="$CT1"

# ---------------------------------------------------------------- PKI secrets engine
step "Vault PKI: root + intermediate CA, role, issue short-lived cert, revoke"
"$VB" secrets enable pki >/dev/null
"$VB" secrets tune -max-lease-ttl=87600h pki >/dev/null
"$VB" write -field=certificate pki/root/generate/internal common_name="Maple Vault Root CA" ttl=87600h > "$V/vault_root.pem"
"$VB" write pki/config/urls issuing_certificates="$VAULT_ADDR/v1/pki/ca" crl_distribution_points="$VAULT_ADDR/v1/pki/crl" >/dev/null

"$VB" secrets enable -path=pki_int pki >/dev/null
"$VB" secrets tune -max-lease-ttl=43800h pki_int >/dev/null
"$VB" write -field=csr pki_int/intermediate/generate/internal common_name="Maple Vault Issuing CA" > "$V/int.csr"
"$VB" write -field=certificate pki/root/sign-intermediate csr=@"$V/int.csr" format=pem_bundle ttl=43800h > "$V/vault_int.pem"
"$VB" write pki_int/intermediate/set-signed certificate=@"$V/vault_int.pem" >/dev/null
"$VB" write pki_int/roles/maple-local allowed_domains=maple.local allow_subdomains=true max_ttl=72h >/dev/null

"$VB" write -format=json pki_int/issue/maple-local common_name=vault-api.maple.local ttl=24h > "$V/issued.json"
jq -r .data.certificate "$V/issued.json" > "$V/vault-api.cert.pem"
jq -r .data.private_key "$V/issued.json" > "$V/vault-api.key.pem"; chmod 600 "$V/vault-api.key.pem"
SERIAL=$(jq -r .data.serial_number "$V/issued.json")
note "issued vault-api.maple.local serial $SERIAL, $(openssl x509 -in "$V/vault-api.cert.pem" -noout -enddate)"
check "Vault-issued cert chains to the Vault root" \
  openssl verify -CAfile "$V/vault_root.pem" -untrusted "$V/vault_int.pem" "$V/vault-api.cert.pem"
check_fails "Role blocks names outside maple.local" \
  "$VB" write pki_int/issue/maple-local common_name=evil.example.com ttl=1h

# second cert to revoke, so the store keeps a valid vault-api cert for the monitor
SERIAL2=$("$VB" write -field=serial_number pki_int/issue/maple-local common_name=temp.maple.local ttl=1h)
"$VB" write pki_int/revoke serial_number="$SERIAL2" >/dev/null
check "Revoked serial appears on Vault's CRL" bash -c \
  "curl -s '$VAULT_ADDR/v1/pki_int/crl' | openssl crl -inform DER -noout -text | grep -qi \"\$(echo '$SERIAL2' | tr -d ':' | sed 's/^0*//')\""

STORE="$WORK/certstore"; mkdir -p "$STORE/private"
cp "$V/vault-api.cert.pem" "$STORE/vault-api.cert.pem"
cp "$V/vault-api.key.pem"  "$STORE/private/vault-api.key.pem"
note "vault-api cert deployed to the monitored cert store"

step "Stop Vault (dev mode is in-memory: everything above disappears)"
kill $VPID 2>/dev/null || true; trap - EXIT
note "Audit log: evidence/vault_audit.log ($(wc -l < "$EVID/vault_audit.log") entries, secrets HMAC-hashed)"
