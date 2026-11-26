#!/usr/bin/env bash
# Maple Crypto Ops Lab - one command to build and test the whole lab.
#   ./run_lab.sh              install tools (if needed) + run every phase
#   ./run_lab.sh --no-install run every phase, skip the install step
#   ./run_lab.sh pki hsm      run only the named phases (install pki hsm vault lifecycle tls)
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; export LAB_DIR
S="$LAB_DIR/scripts"; EVID="$LAB_DIR/evidence"; mkdir -p "$EVID"

declare -A RUN=([install]=00_install.sh [pki]=01_ca.sh [hsm]=02_hsm.sh [vault]=03_vault.sh [lifecycle]=04_lifecycle.sh [tls]=05_tls_breakfix.sh)
ORDER=(install pki hsm vault lifecycle tls)

phases=()
if [ $# -eq 0 ]; then phases=("${ORDER[@]}")
elif [ "$1" = "--no-install" ]; then phases=("${ORDER[@]:1}")
else phases=("$@"); fi
# lifecycle and tls need the PKI built in this run
for p in "${phases[@]}"; do
  [[ " ${phases[*]} " != *" pki "* && ( $p == lifecycle || $p == tls ) && ! -d "$LAB_DIR/work/ca" ]] && phases=(pki "${phases[@]}") && break
done

: > "$EVID/checks.tsv"
LOG="$EVID/run_$(date -u +%Y%m%dT%H%M%SZ).log"
START=$(date +%s)
{
  echo "Maple Crypto Ops Lab - run started $(date -u +%FT%TZ) on $(uname -sr)"
  for p in "${phases[@]}"; do
    [ -n "${RUN[$p]:-}" ] || { echo "Unknown phase: $p"; continue; }
    bash "$S/${RUN[$p]}" || echo "    Phase '$p' exited with an error"
  done
} 2>&1 | tee "$LOG"

pass=$(grep -c $'\tPASS\t' "$EVID/checks.tsv" || true)
fail=$(grep -c $'\tFAIL\t' "$EVID/checks.tsv" || true)
skip=$(grep -c $'\tSKIP\t' "$EVID/checks.tsv" || true)
{
  echo "# Maple Crypto Ops Lab - run summary"
  echo
  echo "- Run: $(date -u +%FT%TZ) ($(( $(date +%s) - START ))s) on \`$(uname -sr)\`"
  echo "- Tools: $(openssl version | cut -d' ' -f1-2), SoftHSM $(softhsm2-util --version 2>/dev/null | head -1), $(vault version 2>/dev/null | cut -d' ' -f1-2 || echo 'Vault not installed')"
  echo "- Result: **$pass passed, $fail failed, $skip skipped**"
  echo
  echo "| Phase | Result | Check |"; echo "|---|---|---|"
  awk -F'\t' '{printf "| %s | %s | %s |\n", $2, $3, $4}' "$EVID/checks.tsv"
  echo
  echo "Full console log: \`$(basename "$LOG")\`"
} > "$EVID/SUMMARY.md"

printf '\n\033[1m%s passed, %s failed, %s skipped\033[0m  ->  evidence/SUMMARY.md\n' "$pass" "$fail" "$skip"
[ "$fail" -eq 0 ]
