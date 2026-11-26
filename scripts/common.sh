#!/usr/bin/env bash
# Shared helpers for every lab phase: paths, logging, and PASS/FAIL checks.

LAB_DIR="${LAB_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
WORK="$LAB_DIR/work"          # generated keys, certs, tokens (never committed)
EVID="$LAB_DIR/evidence"      # logs and reports you can show (committed)
CHECKS="$EVID/checks.tsv"
mkdir -p "$WORK" "$EVID"
PHASE="${PHASE:-lab}"

banner() { printf '\n\033[1;34m=== %s ===\033[0m\n' "$*"; }
step()   { printf '\033[0;36m--> %s\033[0m\n' "$*"; }
note()   { printf '    %s\n' "$*"; }

_record() { printf '%s\t%s\t%s\t%s\n' "$(date -u +%FT%TZ)" "$PHASE" "$1" "$2" >> "$CHECKS"; }

# check "description" command...   -> PASS if the command succeeds
check() {
  local d="$1"; shift
  if "$@" >/dev/null 2>&1; then
    printf '    \033[0;32m[PASS]\033[0m %s\n' "$d"; _record PASS "$d"
  else
    printf '    \033[0;31m[FAIL]\033[0m %s\n' "$d"; _record FAIL "$d"
  fi
}

# check_fails "description" command...   -> PASS if the command FAILS (a control working)
check_fails() {
  local d="$1"; shift
  if "$@" >/dev/null 2>&1; then
    printf '    \033[0;31m[FAIL]\033[0m %s\n' "$d"; _record FAIL "$d"
  else
    printf '    \033[0;32m[PASS]\033[0m %s\n' "$d"; _record PASS "$d"
  fi
}

skip() { printf '    \033[0;33m[SKIP]\033[0m %s\n' "$1"; _record SKIP "$1"; }

# OpenSSL date format for -startdate / -enddate, e.g. utc_stamp "30 days ago"
utc_stamp() { date -u -d "$1" +%y%m%d%H%M%SZ; }
