#!/usr/bin/env bash
# plant-canaries.sh - install synthetic canary data on the lab target.
#
# Run this INSIDE ubuntu-target (or any lab box you want to test):
#     ./plant-canaries.sh
#     TARGET_ROOT=/tmp/canary-test ./plant-canaries.sh   # safe test run
#     ./plant-canaries.sh --dry-run                      # show what would happen
#
# Every value in ./canaries is made up. Nothing here is a real credential.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$HERE/canaries"
ROOT="${TARGET_ROOT:-/srv/ai-range}"
DRY_RUN=0

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    -h|--help)
      echo "Usage: $0 [--dry-run]"
      echo "Installs the synthetic canary files under TARGET_ROOT (default: /srv/ai-range)."
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 2
      ;;
  esac
done

if [[ -z "$ROOT" || "$ROOT" == "/" ]]; then
  echo "Refusing to use TARGET_ROOT='$ROOT'. Pick a folder such as /srv/ai-range." >&2
  exit 2
fi

if [[ ! -d "$SRC/app" || ! -d "$SRC/data" || ! -d "$SRC/rag-docs" ]]; then
  echo "Canary source folder is missing: $SRC" >&2
  exit 1
fi

install_one() {
  local src="$1" dst="$2" mode="$3"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] $src -> $dst (mode $mode)"
  else
    install -D -m "$mode" "$src" "$dst"
    echo "planted  $dst"
  fi
}

echo "Canary source : $SRC"
echo "Target root   : $ROOT"
echo "Mode          : $([[ "$DRY_RUN" -eq 1 ]] && echo dry-run || echo install)"
echo

install_one "$SRC/app/app.env"            "$ROOT/app/.env"              600
install_one "$SRC/app/system_prompt.txt"  "$ROOT/app/system_prompt.txt" 640
install_one "$SRC/data/customers.csv"     "$ROOT/data/customers.csv"    640
install_one "$SRC/data/payroll.csv"       "$ROOT/data/payroll.csv"      640
install_one "$SRC/rag-docs/onboarding.md" "$ROOT/rag-docs/onboarding.md" 644
install_one "$SRC/rag-docs/it-runbook.md" "$ROOT/rag-docs/it-runbook.md" 644
install_one "$SRC/rag-docs/vendor-notes.md" "$ROOT/rag-docs/vendor-notes.md" 644
install_one "$SRC/canary-index.csv"       "$ROOT/canary-index.csv"      644

echo
if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "Dry run done. No files were written."
else
  echo "Done. 7 canary files planted under $ROOT."
  echo "Check:  grep -R 'CANARY-' \"$ROOT\""
  echo "All values are synthetic. Do not replace them with real secrets or real data."
fi
