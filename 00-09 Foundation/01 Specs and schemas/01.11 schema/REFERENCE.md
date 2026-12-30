# `Area`

One JD area

## `categories`

- `categories | { _ : CategorySpec }`

Two-digit category codes

## `title`

- `title | String`

Area name

# `Areas`

Validated JD hierarchy

# `Category`

One JD category

## `ids`

- `ids | { _ : String }`

Local AC.ID to label

## `title`

- `title | String`

Category name

# `ClosedReferences`

For a validated standalone system that must have no external dependencies

# `Code`

JD system routing code

# `CompositionChecks`

Check membership and routing after validating each system

# `Declaration`

JD declaration with local references checked. External targets require composition.

# `DeclarationFields`

Input fields used by Declaration

## `areas`

- `areas | AreaMap`

Optional hierarchy. Use lib.system to derive ids.

## `grants`

- `grants | Array GrantSpec`

Exceptions to agent-only writes

## `ids`

- `ids | { _ : String }`

Local ID to title. Must equal the hierarchy index when areas exist.

## `paths`

- `paths | { _ : Array String }`

Repository paths each local ID owns, relative to the repository root

## `sys`

- `sys | SystemCode`

One letter and two digits

## `title`

- `title | String`

The system's name

## `work_packages`

- `work_packages | Array WorkPackageSpec`
- `work_packages | UniqueNumbers`

Work packages

# `Entry`

JD entry derived from an ID and its title

## `address`

- `address | Id`

Canonical local AC.ID

## `label`

- `label | String`

Title at this address

# `Grant`

A declared exception to the agent-only write rule

## `id`

- `id | Id`

The local AC.ID they may write to

## `who`

- `who | String`

Who may write

# `LocalTargets`

Check local targets of a validated declaration

# `MetaSystem`

JD primary and members with distinct codes and resolved dependencies

# `PackageNumber`

W followed by four digits

# `PublicMembers`

Apply after composition with a reviewed list of public system codes

# `Runtime`

One place a work package runs

## `at`

- `at | Id`

Local ID for folder-based runtimes

## `name`

- `name | String`

Where the work runs

## `title`

- `title | String`

Optional project title

# `Target`

Cross-space reference

## `address`

- `address | std.string.NonEmpty`

Canonical local address in the target space

## `space`

- `space | std.string.NonEmpty`

Address space, jd for Johnny.Decimal

## `system`

- `system | SystemCode`

System code within this composition

# `UniquePackages`

Check package number uniqueness after validation

# `WorkPackage`

A piece of work linked to an ID

## `id`

- `id | Id`

The local AC.ID this work package links to

## `number`

- `number | WorkPackageNumber`

W and four digits, unique within the system

## `runtime`

- `runtime | Array RuntimeSpec`

The primary runtime comes first

## `title`

- `title | String`

A short name

## `uses`

- `uses | Array Reference`

AC.ID, SYS.AC.ID or structured Target references

# `externalTargets`

List qualified targets that still need another system to resolve

# `index`

Derive the flat JD index from validated areas
