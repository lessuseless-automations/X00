#!/usr/bin/env bash
# Checks the read-only meta-api against the JD meta-system template:
# D01 is the primary system, R01 a member. Needs meta-api and jq on PATH.
set -euo pipefail
is() { # address, jq test
  echo "lookup $1"
  meta-api lookup "$1" | jq -e "$2" >/dev/null
}
refused() {
  echo "refuse $1"
  if meta-api lookup "$1" >/dev/null 2>&1; then echo "meta-api answered $1" >&2; exit 1; fi
}
is D01.11.11 '.name == "notes-cli" and .folder == "10-19 Tools/11 Notes/11.11 notes-cli"'
is 11.11 '.address == "D01.11.11"'
is R01.11.11 '.name == "bird counts" and .category.title == "Surveys"'
is D01.W0011 '.id == "D01.11.11" and (.uses | length) == 2'
is D01.11.11 '.work_packages[0].address == "D01.W0011"'
is R01 '.kind == "system" and .ids == 1'
is D01.11 '.kind == "category" and (.ids | length) == 2'
is D01.10-19 '.kind == "area" and .title == "Tools"'
refused Z99.11.11
refused D01.99.99
refused R01.W0011
meta-api list | grep -qx $'R01.11.11\tbird counts'
meta-api systems | jq -e 'map(.system) == ["D01", "R01"]' >/dev/null
meta-api export | jq -e '.meta.sys == "D01"' >/dev/null
if meta-api write 11.11 >/dev/null 2>&1; then echo "meta-api accepted a write" >&2; exit 1; fi
echo "meta-api answers lookups and refuses writes."
