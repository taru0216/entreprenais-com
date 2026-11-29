#!/bin/sh
# Assert security.txt exists, has the required RFC 9116 fields, and has not expired.
f="${1:-.well-known/security.txt}"
[ -f "$f" ] || { echo "missing: $f" >&2; exit 1; }
grep -q '^Contact: ' "$f" || { echo "no Contact field" >&2; exit 1; }
exp=$(sed -n 's/^Expires: //p' "$f" | head -1)
[ -n "$exp" ] || { echo "no Expires field" >&2; exit 1; }
exp_s=$(date -u -d "$exp" +%s 2>/dev/null) || { echo "bad Expires: $exp" >&2; exit 1; }
now=$(date -u +%s)
[ "$exp_s" -gt "$now" ] || { echo "security.txt expired: $exp" >&2; exit 1; }
[ "$exp_s" -le $((now + 366*86400)) ] || { echo "Expires > 1 year ahead: $exp" >&2; exit 1; }
echo "ok: $f (Expires $exp)"
