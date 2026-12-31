#!/usr/bin/env bash
# Exercise the published interfaces, including direct contracts and constructors.
set -eu
preamble='
let schema = import "x00/schema.ncl" in
let lib = import "x00/lib.ncl" in
let xd = import "xd/main.ncl" in
let custom = import "x00/custom.ncl" in
let primary = import "00-09 Foundation/03 Spec templates/03.11 jd-system/system.ncl" in
let member = import "00-09 Foundation/03 Spec templates/03.12 jd-meta-system/research.ncl" in
let storage = import "00-09 Foundation/03 Spec templates/03.14 xd-meta-system/storage.ncl" in
let shelf = import "00-09 Foundation/03 Spec templates/03.13 xd-system/system.ncl" in
let base = { sys = "D01", title = "Demo", ids = { "11.11" = "Notes" } } in
let wp = { number = "W0001", id = "11.11", title = "Notes" } in
let uses = fun refs => (base & { work_packages = [wp & { uses = refs }] }) | schema.Declaration in
let target = { system = "S01", space = "shelf", address = "FF" } in
let hex = xd.pattern [
  xd.slot { name = "shelf", width = 2, alphabet = xd.alphabets.hex },
  xd.sep.label, xd.label,
] in
let blank = {sys = "S01", title = "Storage", space = "shelf"} in
'
accept() {
  echo "accept $1"
  nickel export <<< "$preamble $1" >/dev/null
}
reject() {
  echo "reject $2"
  if error=$(nickel export <<< "$preamble $2" 2>&1); then
    echo "Unexpected success: $2" >&2
    exit 1
  fi
  grep -Fq "$1" <<< "$error" || { echo "$error" >&2; exit 1; }
}

accept 'std.test.assert_all [lib.entries base == [{address="11.11",label="Notes"}]]'
accept 'base | schema.Declaration'
accept '[{meta=primary, systems=[member]} | schema.MetaSystem, {meta=primary, systems=[]} | schema.MetaSystem]'
accept 'primary | schema.ClosedReferences'
accept 'shelf | schema.ClosedReferences'
accept '(import "00-09 Foundation/03 Spec templates/03.12 jd-meta-system/meta-system.ncl") | (schema.PublicMembers ["D01","R01"])'
accept '(import "00-09 Foundation/03 Spec templates/03.14 xd-meta-system/meta-system.ncl") | (schema.PublicMembers ["R01","S01"])'
accept '(import "00-09 Foundation/00 Standard zeros/00.00 JDex/system.ncl") | schema.ClosedReferences'
accept 'uses ["11.11", "D01.11.11"]'
accept '{meta = uses ["R01.11.11"], systems = [member]} | schema.MetaSystem | (schema.PublicMembers ["D01","R01"])'
accept 'std.test.assert_all [schema.externalTargets (uses [target]) == [target]]'
accept 'custom.compose (uses [target]) [shelf]'
accept 'std.test.assert_all [shelf.entries.FF == {address=[255],label="Shelf"}]'
accept 'custom.compose storage [member]'
accept 'custom.compose member [storage]'
accept 'let p = xd.pattern [
  xd.slot {name="field",width=2},
  xd.slot {name="section",width=1,alphabet=xd.alphabets.of "ABCDEFGHIJKLMNOPQRSTUVWXYZ"},
  xd.slot {name="topic",width=2},xd.sep.label,xd.label
] in custom.system p {sys="T01", title="Topics", space="msc", ids={"68T05"="Learning"}}'

reject 'Duplicate system code' '{meta=primary, systems=[primary]} | schema.MetaSystem'
reject 'Duplicate system code' '{meta=primary, systems=[member, member]} | schema.MetaSystem'
reject 'contract broken' '{meta=primary, systems=[{sys="bad",title="Bad",ids={}}]} | schema.MetaSystem'
reject 'Duplicate system code' 'custom.compose shelf [storage]'
reject 'lib.system derives ids' 'lib.system (base & {areas={}})'
reject 'inconsistent' '(base & {areas={}}) | schema.Declaration'
reject 'Invalid local ID' '{sys="D01", title="Demo", ids={"FF"="Shelf"}} | schema.Declaration'
reject 'Expected matching JD' '{"x0-x9"={title="Invalid"}} | schema.Areas'
reject 'Expected matching JD' '{"10-29"={title="Invalid"}} | schema.Areas'
reject 'Expected matching JD' '{"10-19"={title="A",categories={"21"={title="B"}}}} | schema.Areas'
reject 'Expected matching JD' '{"10-19"={title="A",categories={"11"={title="B",ids={"12.11"="C"}}}}} | schema.Areas'
reject 'Duplicate work package' '(base & {work_packages=[wp,wp]}) | schema.Declaration'
reject 'Unknown work package' '(base & {work_packages=[wp & {id | force = "11.12"}]}) | schema.Declaration'
reject 'Unknown work package' '(base & {work_packages=[wp & {runtime=[{name="test",at="11.12"}]}]}) | schema.Declaration'
reject 'Unknown work package' '(base & {grants=[{who="Editor",id="11.12"}]}) | schema.Declaration'
reject 'contract broken' 'uses ["bad"]'
reject 'Unknown work package' 'uses ["11.12"]'
reject 'Unknown work package' 'uses ["D01.11.12"]'
reject 'External reference' 'uses ["R01.11.11"] | schema.ClosedReferences'
reject 'unreviewed public member' '{meta=primary, systems=[member]} | schema.MetaSystem | (schema.PublicMembers ["D01"])'
reject 'Unknown system' '{meta=uses ["Z99.11.11"], systems=[member]} | schema.MetaSystem'
reject 'Unknown system' '{meta=uses ["R01.11.12"], systems=[member]} | schema.MetaSystem'
reject 'Unknown system' 'custom.compose (uses [target & {space | force = "jd"}]) [shelf]'
reject 'Unknown system' 'custom.compose (uses [target & {address | force = "FE"}]) [shelf]'
reject 'Unknown system' 'custom.compose (uses [target & {system | force = "R01", space | force = "jd"}]) [member]'
reject 'Invalid or noncanonical' 'custom.system hex (blank & {ids={"GG"="Shelf"}})'
reject 'Invalid or noncanonical' 'custom.system hex (blank & {ids={"ff"="Shelf"}})'
reject 'Unknown work package' 'custom.system hex (blank & {ids={"FF"="Shelf"},work_packages=[wp]})'
export NICKEL_IMPORT_PATH="$NICKEL_IMPORT_PATH:$NICKEL_IMPORT_PATH/xd"
reject 'variable_width' 'import "xd/examples/dewey.ncl"'
