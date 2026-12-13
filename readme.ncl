# The source of README.md. The naming examples come from example.ncl.
let demo = import "example.ncl" in
let package = std.array.first demo.work_packages in
let id = package.id in
let sys = demo.sys in
let name = package.title in
let full = "%{package.number}~%{id} %{name}" in

let files = [
  ["schema.ncl", "contracts for a system, its IDs and its work packages"],
  ["example.ncl", "a made-up system to copy"],
  ["readme.ncl", "the source of this file"],
  ["ci.ncl", "the source of the CI workflow"],
  ["systems.ncl", "the platforms the flake and CI cover"],
  ["flake.nix", "runs all of the above with Nix"],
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
You make your own system from it (`M01`, or any code you like) and change
what you need.

This is an early skeleton: the definitions exist, little tooling does.

## Files

%{lines (fun f => "- `%{std.array.at 0 f}`: %{std.array.at 1 f}") files}

## Make your own system

1. Copy `schema.ncl` and `example.ncl` into your own repository.
2. Choose a system code: a letter and two digits.
3. Replace the IDs and work packages with yours.
4. Check it: `nickel export example.ncl`

## Names

These are X00 conventions. Johnny.Decimal defines work packages
(`W0011~11.11 Title`), but not the system prefix on them.

| What | Form |
| --- | --- |
%{lines (fun n => "| %{std.array.at 0 n} | %{std.array.at 1 n} |") names}

Public projects are indexed here under `X00` IDs, like `X00.41.11`.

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
- `nix flake check`: checks the example, and that generated files are current
- `nix run .#generate`: rewrites the generated files after you edit a source
- `nix build`: writes the example as JSON

`README.md`, `REFERENCE.md`, `systems.json` and `.github/workflows/ci.yml` are
generated. Edit their `.ncl` sources instead.

From your own flake, `x00.lib.export pkgs ./. "system.ncl"` checks and exports
your system.
"%
