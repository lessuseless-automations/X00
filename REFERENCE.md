# `Areas`

Area ranges containing numbered categories and their ID titles

# `Declaration`

A whole system

## `areas`

- `areas | AreaMap`

Optional hierarchy for systems built with lib.system

## `grants`

- `grants | Array GrantSpec`

A list of grants

## `ids`

- `ids | { _ : String }`

ID to title

## `sys`

- `sys | SystemCode`

The system code: a letter and two digits

## `title`

- `title | String`

The system's name

## `work_packages`

- `work_packages | Array WorkPackageSpec`
- `work_packages | UniqueNumbers`

A list of work packages

# `Grant`

A declared exception to the agent-only write rule

## `id`

- `id | Id`

The AC.ID they may write to

## `who`

- `who | String`

Who may write

# `MetaSystem`

A primary declaration in meta and an array of declarations in systems. All system codes must be distinct.

# `Runtime`

One place a work package runs

## `at`

- `at | Id`

Optional. The ID whose folder it runs in, for folder-based runtimes

## `name`

- `name | String`

Where the work runs, like claude.ai or claude-code

## `title`

- `title | String`

Optional. The project's title, for runtimes that have projects

# `WorkPackage`

A piece of work linked to an ID

## `id`

- `id | Id`

The AC.ID this work package is linked to

## `number`

- `number | WorkPackageNumber`

W and four digits, like W0011. Unique within a system

## `runtime`

- `runtime | Array RuntimeSpec`

Where it runs. The first one is the primary

## `title`

- `title | String`

A short name

## `uses`

- `uses | Array Reference`

IDs it draws on, as AC.ID or SYS.AC.ID
