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
  ["template/", "what a new system starts with"],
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

X00 is a public, abstracted starting point for running your work as a
[Johnny.Decimal](https://johnnydecimal.com) system that agents maintain.
You make your own system from it (`D01`, or any code you like) and change
what you need.

This is an early skeleton: the definitions exist, little tooling does.

## Files

%{lines (fun f => "- `%{std.array.at 0 f}`: %{std.array.at 1 f}") files}

## Make your own system

In an empty folder:

1. `nix flake init -t github:lessuseless-automations/X00`
2. In `system.ncl`, choose a system code (a letter and two digits) and replace
   the areas, categories, IDs and work packages with yours.
3. `git init && git add .`, then `nix flake check`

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

Only agents edit a system. Exceptions are declared as `grants`. Nothing
enforces this yet.

## Public and private

References point one way: a private system may name public IDs, and a public
one never names private ones. Whatever a public project depends on must be
public too.

## With Nix

- `nix develop`: a shell with `nickel`
- `nix flake check`: checks X00, the example and the template, and that generated
  files are current
- `nix run .#generate`: rewrites the generated files after you edit a source
- `nix build`: exports X00 as JSON
- `nix build .#example`: exports the fictional system as JSON

`README.md`, `REFERENCE.md`, `systems.json`, `template/system.ncl` and
`.github/workflows/ci.yml` are generated. Edit their `.ncl` sources instead.

From your own flake, `x00.lib.export pkgs ./. "system.ncl"` checks and exports
your system, and `x00.lib.shell pkgs` gives a shell that finds the schema.
"%
