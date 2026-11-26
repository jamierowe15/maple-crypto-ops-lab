#!/usr/bin/env bash
# Phase 5 - TLS break/fix drills. Each scenario stands up a real TLS server with a common
# production fault, diagnoses it with openssl s_client / verify, applies the fix, and re-tests.
# Matches docs/RUNBOOK_TLS_TROUBLESHOOTING.md.
set -uo pipefail
PHASE=tls; source "$(dirname "$0")/common.sh"
banner "Phase 5: TLS troubleshooting drills"

CA="$WORK/ca"; R="$CA/root/certs/ca.cert.pem"; I="$CA/intermediate/certs/ca.cert.pem"
ISS="$CA/intermediate/issued"; T="$WORK/tls"; rm -rf "$T"; mkdir -p "$T"
REPORT="$EVID/tls_breakfix.md"
printf '# TLS break/fix drill results - %s\n\n| # | Fault | Symptom (before fix) | After fix |\n|---|---|---|---|\n' \
  "$(date -u +%FT%TZ)" > "$REPORT"

PORT=8443; SPID=""
start_server() {  # args passed to s_server
  PORT=$((PORT+1))
  openssl s_server -accept "$PORT" -quiet "$@" >/dev/null 2>&1 &
  SPID=$!
  for _ in $(seq 1 20); do (exec 3<>"/dev/tcp/127.0.0.1/$PORT") 2>/dev/null && break; sleep 0.2; done
}
stop_server() { kill "$SPID" 2>/dev/null; wait "$SPID" 2>/dev/null; true; }
# connect and return "N (message)" from 'Verify return code'
probe() {  # $1 = hostname to verify
  timeout 8 openssl s_client -connect "127.0.0.1:$PORT" -servername "$1" -CAfile "$R" \
    -verify_hostname "$1" </dev/null 2>/dev/null | sed -n 's/^ *Verify return code: //p' | tail -1
}
handshake() {  # $1 host, server args...
  local h="$1"; shift; start_server "$@"
  local out; out=$(probe "$h"); stop_server; echo "${out:-no handshake}"
}
row() { printf '| %s | %s | `%s` | `%s` |\n' "$1" "$2" "$3" "$4" >> "$REPORT"; note "before: $3"; note "after:  $4"; }

fresh_cert() {  # $1 name $2 dns -> valid cert signed by the lab issuing CA
  openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out "$T/$1.key.pem" 2>/dev/null
  openssl req -new -key "$T/$1.key.pem" -subj "/CN=$2" -addext "subjectAltName=DNS:$2" -out "$T/$1.csr" 2>/dev/null
  openssl ca -config "$CA/intermediate/openssl.cnf" -extensions server_cert -days 30 -notext -batch \
    -in "$T/$1.csr" -out "$T/$1.cert.pem" 2>/dev/null
}

APP_C="$ISS/app.cert.pem"; APP_K="$ISS/app.key.pem"

step "1. Incomplete chain - server does not send the intermediate"
B=$(handshake app.maple.local -cert "$APP_C" -key "$APP_K")
A=$(handshake app.maple.local -cert "$APP_C" -key "$APP_K" -cert_chain "$I")
row 1 "Missing intermediate" "$B" "$A"
check "Diagnosed as error 21/20 (unable to verify / no local issuer)" bash -c "[[ '$B' == 21* || '$B' == 20* ]]"
check "Fixed by serving the full chain (code 0)"           bash -c "[[ '$A' == 0* ]]"

step "2. Expired certificate"
fresh_cert legacy-new legacy-portal.maple.local
B=$(handshake legacy-portal.maple.local -cert "$ISS/legacy-portal.cert.pem" -key "$ISS/legacy-portal.key.pem" -cert_chain "$I")
A=$(handshake legacy-portal.maple.local -cert "$T/legacy-new.cert.pem" -key "$T/legacy-new.key.pem" -cert_chain "$I")
row 2 "Expired certificate" "$B" "$A"
check "Diagnosed as error 10 (certificate has expired)" bash -c "[[ '$B' == 10* ]]"
check "Fixed by deploying a renewed cert (code 0)"      bash -c "[[ '$A' == 0* ]]"

step "3. Hostname mismatch - client connects to a name the cert does not cover"
B=$(handshake portal.maple.local -cert "$APP_C" -key "$APP_K" -cert_chain "$I")
fresh_cert portal portal.maple.local
A=$(handshake portal.maple.local -cert "$T/portal.cert.pem" -key "$T/portal.key.pem" -cert_chain "$I")
row 3 "Hostname / SAN mismatch" "$B" "$A"
check "Diagnosed as error 62 (hostname mismatch)"           bash -c "[[ '$B' == 62* ]]"
check "Fixed by issuing a cert with the correct SAN (code 0)" bash -c "[[ '$A' == 0* ]]"

step "4. Untrusted self-signed certificate"
openssl req -x509 -newkey rsa:2048 -nodes -days 30 -subj "/CN=app.maple.local" \
  -addext "subjectAltName=DNS:app.maple.local" -keyout "$T/self.key.pem" -out "$T/self.cert.pem" 2>/dev/null
B=$(handshake app.maple.local -cert "$T/self.cert.pem" -key "$T/self.key.pem")
A=$(handshake app.maple.local -cert "$APP_C" -key "$APP_K" -cert_chain "$I")
row 4 "Self-signed / untrusted issuer" "$B" "$A"
check "Diagnosed as error 18 (self-signed certificate)"  bash -c "[[ '$B' == 18* ]]"
check "Fixed by using a CA-issued certificate (code 0)" bash -c "[[ '$A' == 0* ]]"

step "5. Revoked certificate still in service (CRL check)"
CRL="$CA/intermediate/crl/ca.crl.pem"
B=$(openssl verify -crl_check -CRLfile "$CRL" -CAfile "$R" -untrusted "$I" "$ISS/old-intranet.cert.pem" 2>&1 | grep -o 'error [0-9]*.*' | head -1)
fresh_cert intranet-new old-intranet.maple.local
A=$(openssl verify -crl_check -CRLfile "$CRL" -CAfile "$R" -untrusted "$I" "$T/intranet-new.cert.pem" 2>&1 | tail -1 | sed 's|.*/||')
row 5 "Revoked certificate" "$B" "$A"
check "Diagnosed as error 23 (certificate revoked)" bash -c "[[ '$B' == 'error 23'* ]]"
check "Fixed by re-issuing with a new key (OK)"     bash -c "[[ '$A' == *OK ]]"

step "6. Private key does not match certificate (service will not start)"
openssl s_server -accept $((PORT+50)) -cert "$APP_C" -key "$ISS/payments-api.key.pem" -naccept 1 </dev/null >"$T/mismatch.log" 2>&1 &
sleep 1; kill $! 2>/dev/null
C=$(openssl x509 -in "$APP_C" -noout -pubkey | sha256sum | cut -c1-16)
K=$(openssl pkey -in "$ISS/payments-api.key.pem" -pubout | sha256sum | cut -c1-16)
K2=$(openssl pkey -in "$APP_K" -pubout | sha256sum | cut -c1-16)
B="cert pubkey $C != key pubkey $K"; A="cert pubkey $C == key pubkey $K2"
row 6 "Key / certificate mismatch" "$B" "$A"
check "Server refused to start with mismatched key" grep -qi 'mismatch\|error' "$T/mismatch.log"
check "Fixed by pairing the correct key"           test "$C" = "$K2"

note "Evidence written: evidence/tls_breakfix.md"
