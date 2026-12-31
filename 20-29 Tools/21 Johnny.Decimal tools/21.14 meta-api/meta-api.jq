# The read-only meta.API over one exported system or a composition.
# Input: the JSON that x00.lib.export writes. Arguments: $cmd and $arg.
# Nothing here writes; every answer is computed from the export.

def members: if has("meta") then [.meta] + .systems else [.] end;

# Where an ID sits in its system's hierarchy, and its Johnny.Decimal folder
def place($m; $id):
  [($m.areas // {}) | to_entries[] | .key as $a | .value.title as $at
   | .value.categories | to_entries[] | .key as $c | .value.title as $ct
   | select(.value.ids | has($id))
   | { area: { range: $a, title: $at }, category: { code: $c, title: $ct },
       folder: "\($a) \($at)/\($c) \($ct)/\($id) \(.value.ids[$id])" }]
  | first // { area: null, category: null, folder: null };

def package($m; $wp):
  { address: "\($m.sys).\($wp.number)", kind: "work package", system: $m.sys,
    number: $wp.number, title: $wp.title, id: "\($m.sys).\($wp.id)",
    name: $m.ids[$wp.id], runtime: ($wp.runtime // []), uses: ($wp.uses // []) };

def entry($m; $id):
  { address: "\($m.sys).\($id)", kind: "id", system: $m.sys, id: $id, name: $m.ids[$id] }
  + place($m; $id)
  + { paths: (($m.paths // {})[$id] // []),
      work_packages: [($m.work_packages // [])[] | select(.id == $id) | package($m; .)] };

def summary($m):
  { address: $m.sys, kind: "system", system: $m.sys, title: $m.title,
    ids: ($m.ids | length), work_packages: (($m.work_packages // []) | length),
    areas: [($m.areas // {}) | to_entries[] | { range: .key, title: .value.title }] };

def missing($a): error("meta-api: no such address: \($a)");

def lookup($a):
  members as $ms
  | (if ($a | test("^[A-Z][0-9]{2}(\\.|$)")) then { sys: $a[0:3], rest: $a[4:] }
     else { sys: $ms[0].sys, rest: $a } end) as $p
  | ([$ms[] | select(.sys == $p.sys)] | first) as $m
  | if $m == null then missing($a)
    elif $p.rest == "" then summary($m)
    elif ($p.rest | test("^[0-9]{2}\\.[0-9]{2}$")) then
      if $m.ids | has($p.rest) then entry($m; $p.rest) else missing($a) end
    elif ($p.rest | test("^W[0-9]{4}$")) then
      ([($m.work_packages // [])[] | select(.number == $p.rest)] | first) as $wp
      | if $wp == null then missing($a) else package($m; $wp) end
    elif ($p.rest | test("^[0-9]{2}$")) then
      ([$m.ids | keys[] | select(startswith($p.rest + "."))]) as $ids
      | if $ids == [] then missing($a)
        else { address: "\($m.sys).\($p.rest)", kind: "category", system: $m.sys,
               category: place($m; $ids[0]).category,
               ids: [$ids[] | { address: "\($m.sys).\(.)", name: $m.ids[.] }] } end
    elif ($p.rest | test("^[0-9]0-[0-9]9$")) then
      (($m.areas // {})[$p.rest]) as $area
      | if $area == null then missing($a)
        else { address: "\($m.sys).\($p.rest)", kind: "area", system: $m.sys,
               range: $p.rest, title: $area.title,
               categories: [$area.categories | to_entries[] | { code: .key, title: .value.title }] } end
    else missing($a) end;

def list:
  members[] as $m
  | ($m.ids | to_entries[] | "\($m.sys).\(.key)\t\(.value)"),
    (($m.work_packages // [])[] | "\($m.sys).\(.number)\t\(.title)");

if $cmd == "lookup" then lookup($arg)
elif $cmd == "list" then list
elif $cmd == "systems" then [members[] | summary(.)]
else error("meta-api: unknown command \($cmd)") end
