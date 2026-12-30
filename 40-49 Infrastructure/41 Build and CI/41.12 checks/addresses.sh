#!/usr/bin/env bash
# Checks the JDex against the repository, both ways. Run from the repository
# root in `nix develop`, with jq on PATH. Every file must belong to an ID, every
# claimed path must exist and sit in its ID's folder (area/category/ID), unless
# it is one of the few files that tools look for at the root, and decisions
# must sit in the JDex folder under + <ID>/.
set -euo pipefail
jdexdir="00-09 Foundation/00 Standard zeros/00.00 JDex"
jdex="$jdexdir/system.ncl"
json=$(nickel export "$jdex")
sys=$(jq -r .sys <<<"$json")
fail=0
bad() { echo "addresses: $*" >&2; fail=1; }

# Each ID's folder, from the hierarchy: "10-19 Area/11 Category/11.11 Name"
declare -A folder
while IFS=$'\t' read -r id dir; do folder[$id]=$dir; done < <(jq -r '
  .areas | to_entries[] | .key as $a | .value.title as $at
  | .value.categories | to_entries[] | .key as $c | .value.title as $ct
  | .value.ids | to_entries[]
  | [.key, "\($a) \($at)/\($c) \($ct)/\(.key) \(.value)"] | @tsv' <<<"$json")

mapfile -t claimed < <(jq -r '.paths // {} | .[][]' <<<"$json")
for p in "${claimed[@]}"; do
  [ -e "$p" ] || bad "claimed path is missing: $p"
done
dupes=$(printf '%s\n' "${claimed[@]}" | sort | uniq -d)
[ -z "$dupes" ] || bad "claimed by more than one ID: $dupes"

while IFS=$'\t' read -r id p; do
  case "$p" in */*) ;; *) continue ;; esac
  f=${folder[$id]:-}
  [ -n "$f" ] || { bad "no ID for paths of: $id"; continue; }
  [ "$p" = "$f" ] || [ "${p#"$f"/}" != "$p" ] || bad "$id claims a path outside its folder ($f): $p"
done < <(jq -r '.paths // {} | to_entries[] | .key as $k | .value[] | [$k, .] | @tsv' <<<"$json")

while IFS= read -r -d '' file; do
  file=${file#./}
  owned=0
  for p in "${claimed[@]}"; do
    if [ "$file" = "$p" ] || [ "${file#"$p"/}" != "$file" ]; then owned=1; break; fi
  done
  [ "$owned" = 1 ] || bad "no ID claims: $file"
done < <(find . -path ./.git -prune -o \( -type f -o -type l \) -print0)

for entry in "$jdexdir"/* "$jdexdir"/.[!.]*; do
  [ -e "$entry" ] || continue
  name=${entry#"$jdexdir"/}
  case "$name" in
    system.ncl) continue ;;
    "+ "*) ;;
    *) bad "the JDex folder holds only system.ncl and + folders: $name"; continue ;;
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
