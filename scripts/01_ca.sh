#!/usr/bin/env bash
# Phase 1 - Build a two-tier PKI (offline-style root + issuing intermediate) with OpenSSL,
# then run the certificate lifecycle: issue, verify, revoke, publish a CRL.
set -euo pipefail
PHASE=pki; source "$(dirname "$0")/common.sh"
banner "Phase 1: Two-tier PKI with OpenSSL"

CA="$WORK/ca"; STORE="$WORK/certstore"
rm -rf "$CA" "$STORE"
mkdir -p "$STORE/private" "$STORE/archive"

write_cnf() {  # $1 = CA directory, $2 = policy name
  cat > "$1/openssl.cnf" <<EOF
[ ca ]
default_ca = CA_default

[ CA_default ]
dir               = $1
certs             = \$dir/certs
crl_dir           = \$dir/crl
new_certs_dir     = \$dir/newcerts
database          = \$dir/index.txt
serial            = \$dir/serial
crlnumber         = \$dir/crlnumber
crl               = \$dir/crl/ca.crl.pem
private_key       = \$dir/private/ca.key.pem
certificate       = \$dir/certs/ca.cert.pem
default_md        = sha256
default_crl_days  = 30
default_days      = 90
preserve          = no
unique_subject    = no
copy_extensions   = copy
policy            = $2

[ policy_strict ]
countryName             = match
organizationName        = match
commonName              = supplied

[ policy_loose ]
countryName             = optional
organizationName        = optional
organizationalUnitName  = optional
commonName              = supplied

[ req ]
distinguished_name = req_dn
string_mask        = utf8only
default_md         = sha256

[ req_dn ]
commonName = Common Name

[ v3_ca ]
subjectKeyIdentifier   = hash
authorityKeyIdentifier = keyid:always,issuer
basicConstraints       = critical, CA:true
keyUsage               = critical, digitalSignature, cRLSign, keyCertSign

[ v3_intermediate_ca ]
subjectKeyIdentifier   = hash
authorityKeyIdentifier = keyid:always,issuer
basicConstraints       = critical, CA:true, pathlen:0
keyUsage               = critical, digitalSignature, cRLSign, keyCertSign

[ server_cert ]
basicConstraints       = CA:FALSE
subjectKeyIdentifier   = hash
authorityKeyIdentifier = keyid,issuer:always
keyUsage               = critical, digitalSignature, keyEncipherment
extendedKeyUsage       = serverAuth

[ crl_ext ]
authorityKeyIdentifier = keyid:always
EOF
}

init_ca() {  # $1 = CA directory
  mkdir -p "$1"/{certs,crl,newcerts,private,csr,issued}
  chmod 700 "$1/private"
  : > "$1/index.txt"; echo 1000 > "$1/serial"; echo 1000 > "$1/crlnumber"
}

step "Create Root CA (RSA 4096, 10 years)"
ROOT="$CA/root"; init_ca "$ROOT"; write_cnf "$ROOT" policy_strict
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:4096 -out "$ROOT/private/ca.key.pem" 2>/dev/null
chmod 400 "$ROOT/private/ca.key.pem"
openssl req -config "$ROOT/openssl.cnf" -new -x509 -days 3650 -sha256 -extensions v3_ca \
  -key "$ROOT/private/ca.key.pem" -subj "/C=CA/O=Maple Lab/CN=Maple Lab Root CA" \
  -out "$ROOT/certs/ca.cert.pem"

step "Create Issuing Intermediate CA (RSA 3072, 5 years) signed by the Root"
INT="$CA/intermediate"; init_ca "$INT"; write_cnf "$INT" policy_loose
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 -out "$INT/private/ca.key.pem" 2>/dev/null
chmod 400 "$INT/private/ca.key.pem"
openssl req -config "$INT/openssl.cnf" -new -sha256 -key "$INT/private/ca.key.pem" \
  -subj "/C=CA/O=Maple Lab/CN=Maple Lab Issuing CA 1" -out "$INT/csr/ca.csr.pem"
openssl ca -config "$ROOT/openssl.cnf" -extensions v3_intermediate_ca -days 1825 -notext -batch \
  -in "$INT/csr/ca.csr.pem" -out "$INT/certs/ca.cert.pem" 2>/dev/null
cat "$INT/certs/ca.cert.pem" "$ROOT/certs/ca.cert.pem" > "$INT/certs/ca-chain.cert.pem"

R="$ROOT/certs/ca.cert.pem"; I="$INT/certs/ca.cert.pem"
check "Root CA is self-signed and valid"             openssl verify -CAfile "$R" "$R"
check "Intermediate chains to the Root"              openssl verify -CAfile "$R" "$I"
check "Intermediate is restricted (pathlen:0)"       bash -c "openssl x509 -in '$I' -noout -ext basicConstraints | grep -q 'pathlen:0'"

# issue_leaf <name> <dns> <validity args...>
issue_leaf() {
  local name="$1" dns="$2"; shift 2
  openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out "$INT/issued/$name.key.pem" 2>/dev/null
  chmod 600 "$INT/issued/$name.key.pem"
  openssl req -new -sha256 -key "$INT/issued/$name.key.pem" -subj "/O=Maple Lab/CN=$dns" \
    -addext "subjectAltName=DNS:$dns" -out "$INT/csr/$name.csr.pem"
  openssl ca -config "$INT/openssl.cnf" -extensions server_cert -notext -batch "$@" \
    -in "$INT/csr/$name.csr.pem" -out "$INT/issued/$name.cert.pem" 2>/dev/null
}

step "Issue server certificates (a small 'certificate estate' to manage)"
issue_leaf app            app.maple.local            -days 90
issue_leaf payments-api   payments-api.maple.local   -days 5
issue_leaf legacy-portal  legacy-portal.maple.local  -startdate "$(utc_stamp '60 days ago')" -enddate "$(utc_stamp '2 days ago')"
issue_leaf old-intranet   old-intranet.maple.local   -days 90
for n in app payments-api legacy-portal old-intranet; do
  note "$n: $(openssl x509 -in "$INT/issued/$n.cert.pem" -noout -enddate)"
done

L="$INT/issued"
check "app.maple.local verifies against the chain"   openssl verify -CAfile "$R" -untrusted "$I" "$L/app.cert.pem"
check "SAN carries the DNS name"                      bash -c "openssl x509 -in '$L/app.cert.pem' -noout -ext subjectAltName | grep -q 'DNS:app.maple.local'"
check "Key matches certificate (public key compare)"  bash -c "[ \"\$(openssl x509 -in '$L/app.cert.pem' -noout -pubkey | sha256sum)\" = \"\$(openssl pkey -in '$L/app.key.pem' -pubout | sha256sum)\" ]"
check_fails "Expired certificate is rejected"        openssl verify -CAfile "$R" -untrusted "$I" "$L/legacy-portal.cert.pem"

step "Revoke old-intranet (reason: keyCompromise) and publish a CRL"
openssl ca -config "$INT/openssl.cnf" -revoke "$L/old-intranet.cert.pem" -crl_reason keyCompromise 2>/dev/null
openssl ca -config "$INT/openssl.cnf" -gencrl -out "$INT/crl/ca.crl.pem" 2>/dev/null
openssl crl -in "$INT/crl/ca.crl.pem" -noout -text | grep -E 'Serial Number|Revocation Date|Key Compromise' | sed 's/^ */    /'
check_fails "Revoked certificate fails CRL check"    openssl verify -crl_check -CRLfile "$INT/crl/ca.crl.pem" -CAfile "$R" -untrusted "$I" "$L/old-intranet.cert.pem"
check "Good certificate passes CRL check"            openssl verify -crl_check -CRLfile "$INT/crl/ca.crl.pem" -CAfile "$R" -untrusted "$I" "$L/app.cert.pem"

step "Deploy certificates to the monitored cert store"
for n in app payments-api legacy-portal old-intranet; do
  cp "$L/$n.cert.pem" "$STORE/$n.cert.pem"
  cp "$L/$n.key.pem"  "$STORE/private/$n.key.pem"
done

step "CA database (index.txt) - the issuance and revocation record"
sed 's/^/    /' "$INT/index.txt"
{
  echo "# PKI inventory - $(date -u +%FT%TZ)"
  echo; echo "Issuing CA database (V=valid, R=revoked, E=expired):"; echo '```'; cat "$INT/index.txt"; echo '```'
  echo; echo "CRL:"; echo '```'; openssl crl -in "$INT/crl/ca.crl.pem" -noout -text | head -25; echo '```'
} > "$EVID/pki_inventory.md"
note "Evidence written: evidence/pki_inventory.md"
