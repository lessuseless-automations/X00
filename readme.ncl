# The source of README.md. The naming examples come from example.ncl.
let demo = import "example.ncl" in
let package = std.array.first demo.work_packages in
let id = package.id in
let sys = demo.sys in
let name = package.title in
let full = "%{package.number}~%{id} %{name}" in

let files = [
  ["system.ncl", "X00’s own public inventory"],
  ["lib.ncl", "checks area and category numbering and derives the ID index"],
  ["schema.ncl", "contracts for a system, its IDs and its work packages"],
  ["example.ncl", "a made-up system to copy"],
  ["readme.ncl", "the source of this file"],
  ["ci.ncl", "the source of the CI workflow"],
  ["systems.ncl", "the platforms the flake and CI cover"],
  ["flake.nix", "runs all of the above with Nix"],
  ["templates/system/", "the default standalone template"],
  ["templates/meta-system/", "a primary system and a second system composed with it"],
  ["REFERENCE.md", "every field, generated from `schema.ncl`"],
] in

let names = [
  ["ID", "`%{id}`, or `%{sys}.%{id}` from another system"],
  ["Work package, folder or JDex title", "`%{full}`"],
  ["Work package from another system", "`%{sys}.%{package.number}`"],
  ["claude.ai project title", "`%{sys}.%{full}`"],
  ["Repository description", "starts with the ID: `%{sys}.%{id} %{name}: ...`"],
] in

let lines = fun f xs => std.string.join "\n" (std.array.map f xs) in

m%"
<!-- Generated from readme.ncl. Do not edit. -->

# X00

X00 provides two starting points for [Johnny.Decimal](https://johnnydecimal.com).
Both use Nickel declarations and Nix. Neither requires an agent, tracker or
memory service. Each build exports JSON and leaves your folders untouched.

## Files

%{lines (fun f => "- `%{std.array.at 0 f}`: %{std.array.at 1 f}") files}

## Choose a template

In an empty folder, run one command.

| Starting point | Command |
| --- | --- |
| Single system (default) | `nix flake init -t github:lessuseless-automations/X00#system` |
| Multiple systems | `nix flake init -t github:lessuseless-automations/X00#meta-system` |

Omitting the fragment also selects the single system. Both templates start
with a fictional D01 declaration in `system.ncl`. Replace the code, title,
areas and work packages. Each system has a code even when you use local
addresses such as `11.11`.

The meta-system template adds `research.ncl` and `meta-system.ncl`.
The latter imports the primary declaration as `meta` and the others as
`systems`. Add a member by copying `research.ncl`, choosing a distinct code
and adding its import to the array. The shared `MetaSystem` contract checks
all declarations and rejects repeated codes. Local IDs may repeat across
systems. For example, `D01.11.11` and `R01.11.11` identify different projects.

Run `git init && git add .`, then `nix flake check` and `nix build`.
Read the JSON with `cat result`. Track the generated `flake.lock` to keep
the same schema revision across machines.

Your system imports `x00/lib.ncl` and its schema from this flake, so
`nix flake update x00` brings in changes to the schema.

GitHub's "Use this template" button does something else: it makes a full,
independent copy of this repository that does not follow later changes.

## Names

These are X00 conventions. Johnny.Decimal defines work packages
(`W0011~11.11 Title`), but not the system prefix on them.

| What | Form |
| --- | --- |
%{lines (fun n => "| %{std.array.at 0 n} | %{std.array.at 1 n} |") names}

Public projects are indexed here under `X00` IDs, like `X00.11.11`.

Repositories keep their own names. A repository is the lasting home of an ID;
a work package is a piece of work that uses one or more of them.

## Who can write

For agent-managed systems, `grants` describe exceptions to agent-only editing.
The templates do not enforce permissions.

## Public and private

References point one way: a private system may name public IDs, and a public
one never names private ones. Whatever a public project depends on must be
public too.

## With Nix

- `nix develop`: a shell with `nickel`
- `nix flake check`: checks both templates, X00, the example, invalid
  compositions and generated files
- `nix run .#generate`: rewrites the generated files after you edit a source
- `nix build`: exports X00 as JSON
- `nix build .#example`: exports the fictional system as JSON

`README.md`, `REFERENCE.md`, `systems.json`, both `templates/*/system.ncl` files and
`.github/workflows/ci.yml` are generated. Edit their `.ncl` sources instead.

From your own flake, `x00.lib.export pkgs ./. "system.ncl"` checks and exports
your system, and `x00.lib.shell pkgs` gives a shell that finds the schema.
"%
