#!/usr/bin/env bash
# Phase 4 - run the certificate monitor: first report-only, then with auto-renewal.
set -uo pipefail
PHASE=lifecycle; source "$(dirname "$0")/common.sh"
banner "Phase 4: Certificate lifecycle automation"
MON="$LAB_DIR/scripts/04_cert_monitor.py"
export LAB_DIR

step "Scan 1 - report only (what would an on-call analyst see?)"
python3 "$MON" --report "$EVID/cert_inventory_before.csv" | sed 's/^/    /'
rc=${PIPESTATUS[0]}
check "Monitor alerts (exit 2) while lab certs are expiring/expired" test "$rc" -eq 2

step "Scan 2 - with --renew (auto re-key + renew + validate + archive)"
python3 "$MON" --renew --report "$EVID/cert_inventory_after.csv" | sed 's/^/    /'
rc=${PIPESTATUS[0]}
check "No lab-CA certificate left CRITICAL or EXPIRED (exit 0)" test "$rc" -eq 0

S="$WORK/certstore"; CA="$WORK/ca"
check "Renewed payments-api cert verifies against the chain" \
  openssl verify -CAfile "$CA/root/certs/ca.cert.pem" -untrusted "$CA/intermediate/certs/ca.cert.pem" "$S/payments-api.cert.pem"
check "Renewed cert matches its new private key" bash -c \
  "[ \"\$(openssl x509 -in '$S/payments-api.cert.pem' -noout -pubkey | sha256sum)\" = \"\$(openssl pkey -in '$S/private/payments-api.key.pem' -pubout | sha256sum)\" ]"
check "Old certificate/key pairs were archived, not deleted" bash -c "ls '$S'/archive/*/payments-api.cert.pem"
check "Revoked cert was NOT auto-renewed (flagged as incident)" \
  bash -c "grep -q 'old-intranet.*REVOKED.*INCIDENT' '$EVID/cert_inventory_after.csv'"
