#!/usr/bin/env bash
# Regression test: every curl in install.sh that downloads a literal https URL must pin
# --proto =https, so a redirect cannot drop the download to plain http (SonarCloud S6506).
set -euo pipefail
cd "$(dirname "$0")/.."

bad=0
while IFS= read -r line; do
  case "$line" in
    *'--proto =https'*|*"--proto '=https'"*) ;;
    *) echo "FAIL: curl without --proto =https: ${line}"; bad=1 ;;
  esac
done < <(grep -nE '^[[:space:]]*curl[[:space:]].*"?https://' install.sh || true)

n=$(grep -cE '^[[:space:]]*curl[[:space:]].*"?https://' install.sh || true)
if [[ "$n" -lt 1 ]]; then echo "FAIL: found no https curl in install.sh (test is stale)"; exit 1; fi
if [[ "$bad" = 1 ]]; then exit 1; fi
echo "OK: $n https curl call(s) in install.sh pin --proto =https"
