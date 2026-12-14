#!/usr/bin/env bash
# Checks the JDex against the repository, both ways. Run from the repository
# root in `nix develop`, with jq on PATH. Every file must belong to an ID, every
# claimed path must exist, and decisions must sit in 00.00/+ <ID>/.
set -euo pipefail
jdex=00.00/system.ncl
json=$(nickel export "$jdex")
sys=$(jq -r .sys <<<"$json")
fail=0
bad() { echo "addresses: $*" >&2; fail=1; }

mapfile -t claimed < <(jq -r '.paths // {} | .[][]' <<<"$json")
for p in "${claimed[@]}"; do
  [ -e "$p" ] || bad "claimed path is missing: $p"
done
dupes=$(printf '%s\n' "${claimed[@]}" | sort | uniq -d)
[ -z "$dupes" ] || bad "claimed by more than one ID: $dupes"

while IFS= read -r -d '' file; do
  file=${file#./}
  owned=0
  for p in "${claimed[@]}"; do
    if [ "$file" = "$p" ] || [ "${file#"$p"/}" != "$file" ]; then owned=1; break; fi
  done
  [ "$owned" = 1 ] || bad "no ID claims: $file"
done < <(find . -path ./.git -prune -o \( -type f -o -type l \) -print0)

for entry in 00.00/* 00.00/.[!.]*; do
  [ -e "$entry" ] || continue
  name=${entry#00.00/}
  case "$name" in
    system.ncl) continue ;;
    "+ "*) ;;
    *) bad "00.00/ holds only system.ncl and + folders: $name"; continue ;;
  esac
  addr=${name#+ }
  if [[ "$addr" =~ ^([0-9]{2})\.00$ ]]; then
    jq -e --arg c "${BASH_REMATCH[1]}" '.ids | keys | any(startswith($c + "."))' <<<"$json" >/dev/null \
      || bad "no category for: $name"
  else
    jq -e --arg a "$addr" '.ids | has($a)' <<<"$json" >/dev/null || bad "no ID for: $name"
  fi
  for f in "$entry"/*; do
    [ "$(basename "$f")" = DECISIONS.md ] || bad "only DECISIONS.md belongs in $name: $f"
  done
  [ -f "$entry/DECISIONS.md" ] || continue
  while IFS= read -r heading; do
    [ "${heading#"## $sys.$addr · "}" != "$heading" ] || bad "heading belongs elsewhere: $entry: $heading"
  done < <(grep '^## ' "$entry/DECISIONS.md")
done

exit "$fail"
