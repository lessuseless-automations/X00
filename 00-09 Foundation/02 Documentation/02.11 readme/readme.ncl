# The source of README.md. The naming examples come from example.ncl.
let demo = import "../../01 Specs and schemas/01.13 example/example.ncl" in
let package = std.array.first demo.work_packages in
let id = package.id in
let sys = demo.sys in
let name = package.title in
let full = "%{package.number}~%{id} %{name}" in

let files = [
  ["00-09 Foundation/00 Standard zeros/00.00 JDex/system.ncl", "the JDex: X00’s own public inventory and the paths each ID owns"],
  ["00-09 Foundation/00 Standard zeros/00.00 JDex/+ <ID>/DECISIONS.md", "decisions about one ID, as extended children of the JDex"],
  ["00-09 Foundation/01 Specs and schemas/01.11 schema/", "contracts for a system, its IDs and its work packages, and `REFERENCE.md`, every field, generated from `schema.ncl`"],
  ["00-09 Foundation/01 Specs and schemas/01.12 lib/", "`lib.ncl` derives the JD index and a structured entry view; `custom.ncl` validates custom patterns and composes mixed systems"],
  ["00-09 Foundation/01 Specs and schemas/01.13 example/", "a made-up system to copy"],
  ["00-09 Foundation/02 Documentation/02.11 readme/", "the source of this file"],
  ["00-09 Foundation/03 Spec templates/03.11 jd-system/", "the default standalone template"],
  ["00-09 Foundation/03 Spec templates/03.12 jd-meta-system/", "a primary JD system with a second JD member"],
  ["00-09 Foundation/03 Spec templates/03.13 xd-system/", "a custom hexadecimal inventory"],
  ["00-09 Foundation/03 Spec templates/03.14 xd-meta-system/", "a JD system with a custom member"],
  ["20-29 Tools/21 Johnny.Decimal tools/21.13 leak-scan/", "the pre-push leak scanner"],
  ["20-29 Tools/21 Johnny.Decimal tools/21.14 meta-api/", "the read-only meta-api"],
  ["40-49 Infrastructure/41 Build and CI/41.12 checks/", "shell checks run by the flake, including the address check, the source of the CI workflow and the platforms it covers"],
  ["50-59 Agents/51 Agent platforms/51.12 tracking adapter/", "the optional tracking adapter"],
  ["flake.nix", "runs all of the above with Nix"],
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

Use [Johnny.Decimal](https://johnnydecimal.com) or define local addresses with
[xD](https://github.com/indeterminate-systems/xD). Start with one system or
compose several. All four templates use Nickel and Nix and export JSON.
Agents, trackers and memory services are optional.

## Files

%{lines (fun f => "- `%{std.array.at 0 f}`: %{std.array.at 1 f}") files}

## Choose a template

In an empty folder, run one command.

| Starting point | Command |
| --- | --- |
| JD system (default) | `nix flake init -t github:lessuseless-automations/X00#jd-system` |
| JD meta-system | `nix flake init -t github:lessuseless-automations/X00#jd-meta-system` |
| Custom system | `nix flake init -t github:lessuseless-automations/X00#xd-system` |
| Mixed meta-system | `nix flake init -t github:lessuseless-automations/X00#xd-meta-system` |

The original `#system` and `#meta-system` names still select the JD templates.
Omitting the fragment selects `jd-system`.

Run `git init && git add .`, then `nix flake check` and `nix build`.
Read the JSON with `cat result`. Track `flake.lock` for reproducibility.
Use `nix flake update x00` to adopt later releases.

### JD declarations

Replace the fictional D01 in `system.ncl`. In `lib.system`, declare each
ID once under its category. The flat `ids` map remains available in JSON.
For structured records, `lib.entries system` yields values such as
`{ address = "11.11", label = "notes-cli" }`. Existing flat declarations
can still apply `schema.Declaration` directly. When both areas and a flat
index are supplied there, they must agree.

The JD meta-system adds `research.ncl` and `meta-system.ncl`. It imports
one primary declaration as `meta` and the others as `systems`. Codes must
be unique within each composition. Local IDs may repeat. For example,
`D01.11.11` and `R01.11.11` are distinct. Codes carry no access rights.

### Custom addresses

The custom templates use xD's [pinned Nickel sources](https://github.com/indeterminate-systems/xD/tree/c7f555467af951b61cc1773aa5a2a5ca208a9ebf/nickel)
under the [upstream license](https://github.com/indeterminate-systems/xD/blob/c7f555467af951b61cc1773aa5a2a5ca208a9ebf/LICENSE).
JD-only exports do not import xD. Change the pattern in `system.ncl` or
`storage.ncl` to choose a different grammar. Use one named space per system
and a pattern with a space before its label. The name `jd` is reserved.
`custom.system` checks canonical addresses, round-trips each label and
checks work-package links. For example, `W0001~FF Shelf` targets `FF`,
whose parsed address is `[255]`. The JSON `entries` map retains parsed
addresses and labels. Keep the Nickel sources to reconstruct the pattern.

Use `custom.compose` on the original declarations in `meta-system.ncl`.
Either kind of system can be primary. The example links a shelf to a JD
survey. For the opposite direction, put
`{ system = "S01", space = "shelf", address = "FF" }` in a JD work
package's `uses` list. Custom work packages use structured references.
JD work packages also accept `AC.ID` and `SYS.AC.ID` strings.

### Validation and upgrades

Malformed ranges, mismatched category prefixes, duplicate package numbers
and missing local ID targets now fail validation. Standalone declarations
can mention other systems. Inspect `schema.externalTargets system` for
references that still need resolution. Apply `schema.ClosedReferences`
after validation to disallow external targets. Composition checks every
reference against the target member's space and inventory.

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
public too. After checking the sources and dependencies, apply a reviewed
allowlist to the validated composition, for example
`group | (schema.PublicMembers ["D01", "R01"])`. This checks membership.
It cannot discover repository visibility or enforce filesystem permissions.

### Leak scan before public pushes

`nix build .#leak-scan` builds a scanner that refuses a push adding a private
system's terms to a public repository. It reads both system files and blocks
the private code followed by `.` or `-`, every private address, and each
private name the public system does not also use. An optional terms file adds
paths or hosts, one per line, and a line starting with `!` drops a name that
is too generic. Only commit messages, paths and added lines count. If the
scanner cannot run, the push is refused. In the public checkout, save this as
`.git/hooks/pre-push` and make it executable:

```sh
#!/bin/sh
exec /path/to/leak-scan pre-push /path/to/private/system.ncl \
  /path/to/public/system.ncl /path/to/private/leak-terms.txt
```

`leak-scan range PRIVATE PUBLIC [TERMS] -- --all` scans existing history.
`x00/` imports resolve to the public file's directory, then its parent,
then to `NICKEL_IMPORT_PATH`. The scanner built here also finds this
revision's X00 files. Hooks are local and `git push --no-verify` skips them,
so also protect the default branch on the host.

## With Nix

- `nix develop`: a shell with `nickel`
- `nix flake check`: checks all four templates, X00, the example, invalid
  compositions, the leak scanner, that every path has an address, and
  generated files
- `nix run .#generate`: rewrites the generated files after you edit a source
- `nix build`: exports X00 as JSON
- `nix build .#example`: exports the fictional system as JSON
- `nix build .#leak-scan`: builds the pre-push leak scanner
- `nix run .#meta-api -- lookup X00.11.11`: answers from X00's own JDex

`README.md`, `REFERENCE.md`, `systems.json`, the two JD template `system.ncl` files and
`.github/workflows/ci.yml` are generated. Edit their `.ncl` sources instead.

From your own flake, `x00.lib.export pkgs ./. "system.ncl"` checks and exports
your JD system. Use `x00.lib.shell pkgs` for its shell. The custom equivalents
are `x00.lib.xdExport` and `x00.lib.xdShell`. In this repository, run
`nix develop .#custom` for xD imports.

## Read-only meta-api

`x00.lib.api pkgs ./. "meta-system.ncl"` builds `meta-api` for a JD system or
composition. It reads the checked export and never writes.

- `meta-api lookup ADDRESS`: one entry as JSON, with its name, area, category,
  folder, owned paths and work packages. ADDRESS is `SYS.AC.ID`, `AC.ID` in the
  primary system, `SYS.W0011`, a category `SYS.11`, an area `SYS.10-19` or `SYS`.
- `meta-api list`: every address and its name, one per line
- `meta-api systems`: a summary of each system
- `meta-api export`: the whole composition as JSON

An unknown address exits with an error.

## Optional Gebed tracking

A deployment can evaluate a single MCP server with
`x00.lib.tracking { inherit inputs; command = "/opt/demo/agent-tools"; }`.
Supply pinned source paths named `vix`, `yen` and `nixpkgs` in `inputs`.
The executable must accept `mcp` and connect to your chosen board over
standard input and output. The adapter uses Vix’s Gebed contribution and
Yen’s list reducer. It installs no services. The returned `gebed` entry
can be passed to an MCP client. Use `{ enabled = false; }` for an empty
result without supplying inputs. All four templates work independently.
"%
