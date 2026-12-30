#!/usr/bin/env bash
# Exercise real flake init clients from this checkout or a published revision.
set -eu
# This script sits in area/category/ID, three folders below the root.
root=$(cd "$(dirname "$0")/../../.." && pwd)
ref=${1:-git+file:$root}
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
for name in default system jd-system meta-system jd-meta-system xd-system xd-meta-system; do
  echo "Checking $name"
  mkdir "$scratch/$name"
  (
    cd "$scratch/$name"
    if [ "$name" = default ]; then
      nix flake init -t "$ref"
    else
      nix flake init -t "$ref#$name"
    fi
    args=(--no-update-lock-file)
    if [ "$#" -eq 0 ]; then
      args=(--no-write-lock-file --override-input x00 "$ref")
    else
      nix flake lock --refresh
    fi
    nix flake check "${args[@]}" --cores 1 --max-jobs 1
    nix build "${args[@]}" --cores 1 --max-jobs 1
  )
done
cmp "$scratch/default/result" "$scratch/jd-system/result"
cmp "$scratch/system/result" "$scratch/jd-system/result"
cmp "$scratch/meta-system/result" "$scratch/jd-meta-system/result"
python3 - "$scratch" "$ref" <<'PY'
import json
from pathlib import Path
import sys

root = Path(sys.argv[1])
if sys.argv[2].startswith("github:"):
    revision = sys.argv[2].split("/")[-1]
    for lock in root.glob("*/flake.lock"):
        assert json.loads(lock.read_text())["nodes"]["x00"]["locked"]["rev"] == revision, lock

def result(name):
    return json.loads((root / name / "result").read_text())

assert result("jd-meta-system")["meta"] == result("jd-system")
assert result("xd-system")["entries"]["FF"] == {"address": [255], "label": "Shelf"}
mixed = result("xd-meta-system")
ref = mixed["systems"][0]["work_packages"][0]["uses"][0]
assert ref["system"] == mixed["meta"]["sys"]
assert ref["address"] in mixed["meta"]["ids"]
print("Seven selectors passed, including all legacy aliases.")
PY
