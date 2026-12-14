#!/usr/bin/env bash
# Pre-delivery scan: hardcoded secrets, likely personal data, and files that
# should be reviewed before handover. Read-only. No network access.
# Prints file:line and the type of match, never the matched value.
#
# Usage: bash scan.sh <folder>
# Exit:  0 = no matches / 1 = matches to review / 2 = wrong usage
#
# This is a net that reduces misses. It does not catch everything.

set -u

TARGET="${1:-}"
if [ -z "$TARGET" ] || [ ! -d "$TARGET" ]; then
  echo "Usage: bash scan.sh <folder>" >&2
  exit 2
fi

EXCLUDES="--exclude-dir=node_modules --exclude-dir=.git --exclude-dir=venv --exclude-dir=.venv --exclude-dir=.next --exclude-dir=__pycache__ --exclude-dir=vendor --exclude=scan.sh"
KEYS='sk-ant-[A-Za-z0-9_-]{20,}|sk-(proj-)?[A-Za-z0-9_-]{20,}|AKIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|xox[abprs]-[A-Za-z0-9-]{10,}|hooks\.slack\.com/services/[A-Za-z0-9/]+|discord(app)?\.com/api/webhooks/[0-9]+|AIza[0-9A-Za-z_-]{35}|(sk|rk)_live_[0-9A-Za-z]{20,}|-----BEGIN [A-Z ]*PRIVATE KEY-----'
FOUND=0

# $1 = label, $2 = extra grep flag (may be empty), $3 = pattern
check() {
  label="$1"; flags="$2"; pattern="$3"
  # shellcheck disable=SC2086
  hits=$(grep -rnIE $flags $EXCLUDES -e "$pattern" "$TARGET" 2>/dev/null | cut -d: -f1,2)
  if [ -n "$hits" ]; then
    FOUND=1
    echo "$hits" | while IFS= read -r h; do echo "  $h  [$label]"; done
  fi
}

echo "== Folder: $TARGET"
echo ""
echo "== 1. Hardcoded secrets (values are not shown)"
check "known key, webhook or private key format" "" "$KEYS"
check "connection string with a password" "" '[a-z][a-z0-9+]*://[^/:@ ]+:[^/@ ]+@'
check "assignment that looks like a secret" "-i" '(api[_-]?key|apikey|secret|token|passw(or)?d|pwd|access[_-]?key|client[_-]?secret|webhook[_-]?url)["'"'"' ]*[:=] *["'"'"'][^"'"'"' ]{8,}["'"'"']'

echo ""
echo "== 2. Likely personal data (example.com and similar are ignored)"
# shellcheck disable=SC2086
mail_hits=$(grep -rnoIE $EXCLUDES -e '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' "$TARGET" 2>/dev/null \
  | grep -vE '@(example\.(com|org|net)|.*\.example|users\.noreply\.github\.com)' | cut -d: -f1,2 | sort -u)
if [ -n "$mail_hits" ]; then
  FOUND=1
  echo "$mail_hits" | while IFS= read -r h; do echo "  $h  [email address]"; done
fi
check "phone number, international format" "" '(^|[^0-9A-Za-z])\+[1-9][0-9]{0,2}[ .-]?\(?[0-9]{1,4}\)?([ .-]?[0-9]{2,4}){2,3}([^0-9]|$)'
check "phone number, US format" "" '(^|[^0-9.-])(\([0-9]{3}\) ?|[0-9]{3}[.-])[0-9]{3}[.-][0-9]{4}([^0-9-]|$)'
check "US Social Security number format" "" '(^|[^0-9-])[0-9]{3}-[0-9]{2}-[0-9]{4}([^0-9-]|$)'
check "card-like number" "" '(^|[^0-9])([0-9]{4}[- ]){3}[0-9]{4}([^0-9]|$)'

echo ""
echo "== 3. Files to open before handover"
files=$(find "$TARGET" \( -name node_modules -o -name .git -o -name venv -o -name .venv \) -prune -o -type f \( \
  -name '.env' -o -name '.env.*' -o -name '*.pem' -o -name '*.key' -o -name '*.p12' -o -name 'id_rsa*' -o -name 'id_ed25519*' \
  -o -name 'credentials*.json' -o -name 'service-account*.json' -o -name '*.sqlite' -o -name '*.db' \
  -o -name '*.csv' -o -name '*.xlsx' -o -name '*.tsv' \) -print 2>/dev/null \
  | grep -vE '\.env\.(example|sample|template)$')
if [ -n "$files" ]; then
  FOUND=1
  echo "$files" | while IFS= read -r f; do echo "  $f  [may hold keys or real data]"; done
fi

echo ""
echo "== 4. Git history"
if git -C "$TARGET" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  hist=$(git -C "$TARGET" log -p --all 2>/dev/null | grep -cE -e "$KEYS")
  if [ "${hist:-0}" -gt 0 ]; then
    FOUND=1
    echo "  $hist line(s) in the history look like keys. Deleting them from current files does not remove them."
    echo "  -> Revoke and reissue those keys."
  else
    echo "  No known key formats in the history."
  fi
  tracked=$(git -C "$TARGET" ls-files 2>/dev/null | grep -E '(^|/)\.env$')
  if [ -n "$tracked" ]; then
    FOUND=1
    echo "  .env is tracked by git: $tracked"
  fi
else
  echo "  Not a git repository (skipped)."
fi

echo ""
if [ "$FOUND" -eq 0 ]; then
  echo "== Result: no matches. Continue with the review by eye."
  exit 0
else
  echo "== Result: matches to review. Open each one and sort it: real / sample / not a problem."
  exit 1
fi
