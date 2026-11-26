#!/usr/bin/env bash
# Phase 2 - HSM key management with SoftHSM2 over PKCS#11 (the same interface used by
# network HSMs such as Thales Luna). Keys are generated inside the token and never leave it.
set -euo pipefail
PHASE=hsm; source "$(dirname "$0")/common.sh"
banner "Phase 2: HSM key management (SoftHSM2 / PKCS#11)"

HSM="$WORK/hsm"; rm -rf "$HSM"; mkdir -p "$HSM/tokens"
export SOFTHSM2_CONF="$HSM/softhsm2.conf"   # lab-local token store, no root needed
cat > "$SOFTHSM2_CONF" <<EOF
directories.tokendir = $HSM/tokens
objectstore.backend = file
log.level = ERROR
EOF

MOD=""
for p in /usr/lib/softhsm/libsofthsm2.so /usr/lib/x86_64-linux-gnu/softhsm/libsofthsm2.so \
         /usr/lib/aarch64-linux-gnu/softhsm/libsofthsm2.so /usr/local/lib/softhsm/libsofthsm2.so; do
  [ -f "$p" ] && MOD="$p" && break
done
[ -n "$MOD" ] || { echo "libsofthsm2.so not found - run scripts/00_install.sh"; exit 1; }
note "PKCS#11 module: $MOD"

SO_PIN=87654321; USER_PIN=123456   # lab-only PINs
P11=(pkcs11-tool --module "$MOD" --token-label maple-token)

step "Initialise token 'maple-token' (Security Officer PIN + User PIN = split roles)"
softhsm2-util --init-token --free --label maple-token --so-pin "$SO_PIN" --pin "$USER_PIN" | sed 's/^/    /'

step "Generate an RSA-2048 signing key pair INSIDE the HSM"
"${P11[@]}" --login --pin "$USER_PIN" --keypairgen --key-type rsa:2048 \
  --label maple-signing-key-v1 --id 01 --usage-sign >/dev/null 2>&1

step "Generate an AES-256 data-encryption key INSIDE the HSM"
"${P11[@]}" --login --pin "$USER_PIN" --keygen --key-type AES:32 \
  --label maple-dek-v1 --id 10 --sensitive >/dev/null 2>&1

step "List objects on the token"
"${P11[@]}" --login --pin "$USER_PIN" --list-objects 2>/dev/null \
  | grep -E 'Object|label|ID|Usage|Access' | sed 's/^/    /'

step "Sign a payment batch file with the HSM private key"
echo "PAYMENT-BATCH 2026-11-25 count=42 total=104250.00 CAD" > "$HSM/batch.txt"
"${P11[@]}" --login --pin "$USER_PIN" --sign --mechanism SHA256-RSA-PKCS --id 01 \
  --input-file "$HSM/batch.txt" --output-file "$HSM/batch.sig" >/dev/null 2>&1

step "Export ONLY the public key and verify the signature outside the HSM with OpenSSL"
"${P11[@]}" --read-object --type pubkey --id 01 --output-file "$HSM/pub.der" >/dev/null 2>&1
openssl pkey -pubin -inform DER -in "$HSM/pub.der" -out "$HSM/pub.pem" 2>/dev/null \
  || openssl rsa -RSAPublicKey_in -inform DER -in "$HSM/pub.der" -pubout -out "$HSM/pub.pem" 2>/dev/null
check "Signature verifies with the public key" \
  openssl dgst -sha256 -verify "$HSM/pub.pem" -signature "$HSM/batch.sig" "$HSM/batch.txt"
sed 's/104250.00/904250.00/' "$HSM/batch.txt" > "$HSM/batch-tampered.txt"
check_fails "Tampered batch file fails verification" \
  openssl dgst -sha256 -verify "$HSM/pub.pem" -signature "$HSM/batch.sig" "$HSM/batch-tampered.txt"

step "Controls: the private key cannot be exported, and a wrong PIN is refused"
check_fails "Private key export is blocked (sensitive / non-extractable)" \
  bash -c "'${P11[0]}' --module '$MOD' --token-label maple-token --login --pin $USER_PIN --read-object --type privkey --id 01 --output-file '$HSM/stolen.der' && [ -s '$HSM/stolen.der' ]"
check_fails "Login with a wrong PIN is refused" \
  "${P11[@]}" --login --pin 000000 --list-objects

step "Key rotation: create v2 signing key; v1 kept for verifying old signatures"
"${P11[@]}" --login --pin "$USER_PIN" --keypairgen --key-type rsa:2048 \
  --label maple-signing-key-v2 --id 02 --usage-sign >/dev/null 2>&1
check "Token now holds signing keys v1 and v2" \
  bash -c "'${P11[0]}' --module '$MOD' --token-label maple-token --login --pin $USER_PIN --list-objects 2>/dev/null | grep -q maple-signing-key-v2"

{
  echo "# HSM key inventory - $(date -u +%FT%TZ)"
  echo; echo '```'
  softhsm2-util --show-slots 2>/dev/null | grep -E 'Slot|Label|Serial|Initialized' | head -12
  echo
  "${P11[@]}" --login --pin "$USER_PIN" --list-objects 2>/dev/null
  echo '```'
} > "$EVID/hsm_inventory.md"
note "Evidence written: evidence/hsm_inventory.md"
