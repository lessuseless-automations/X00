# Contracts for an X00 system and its work packages.
# A system declares its values and applies `Declaration` (see example.ncl).
# REFERENCE.md is generated from the doc strings here.
let matches = fun pattern =>
  std.contract.from_predicate (fun v => std.is_string v && std.string.is_match pattern v)
in
let SystemCode = matches "^[A-Z][0-9]{2}$" in
let Id = matches "^[0-9]{2}\\.[0-9]{2}$" in
# An ID in this system, or in another one with its code in front
let Reference = matches "^([A-Z][0-9]{2}\\.)?[0-9]{2}\\.[0-9]{2}$" in
let WorkPackageNumber = matches "^W[0-9]{4}$" in

let Category = {
  title | String,
  ids | { _ : String } | default = {},
} in
let AreaMap = { _ : {
  title | String,
  categories | { _ : Category } | default = {},
} } in

let RuntimeSpec = {
  name | doc "Where the work runs, like claude.ai or claude-code" | String,
  title | doc "Optional. The project's title, for runtimes that have projects" | String | optional,
  at | doc "Optional. The ID whose folder it runs in, for folder-based runtimes" | Id | optional,
} in

let WorkPackageSpec = {
  number | doc "W and four digits, like W0011. Unique within a system" | WorkPackageNumber,
  id | doc "The AC.ID this work package is linked to" | Id,
  title | doc "A short name" | String,
  runtime | doc "Where it runs. The first one is the primary" | Array RuntimeSpec | default = [],
  uses | doc "IDs it draws on, as AC.ID or SYS.AC.ID" | Array Reference | default = [],
} in

# Only agents edit a system. A grant is a declared exception.
let GrantSpec = {
  who | doc "Who may write" | String,
  id | doc "The AC.ID they may write to" | Id,
} in

let UniqueNumbers =
  std.contract.from_predicate (fun packages =>
    let numbers = std.array.map (fun p => p.number) packages in
    std.array.length numbers
    == std.array.length
      (std.array.fold_left
        (fun seen n => if std.array.elem n seen then seen else seen @ [n])
        [] numbers)
  )
in

let DeclarationSpec = {
  sys | doc "The system code: a letter and two digits" | SystemCode,
  title | doc "The system's name" | String,
  areas | doc "Optional hierarchy for systems built with lib.system" | AreaMap | optional,
  ids | doc "ID to title" | { _ : String },
  work_packages | doc "A list of work packages" | Array WorkPackageSpec | UniqueNumbers | default = [],
  grants | doc "A list of grants" | Array GrantSpec | default = [],
} in
let UniqueCodes = std.contract.from_predicate (fun group =>
  let codes = [group.meta.sys] @ std.array.map (fun s => s.sys) group.systems in
  std.array.all (fun code =>
    std.array.length (std.array.filter (fun c => c == code) codes) == 1
  ) codes
) in

{
  Areas | doc "Area ranges containing numbered categories and their ID titles" = AreaMap,
  Runtime | doc "One place a work package runs" = RuntimeSpec,
  WorkPackage | doc "A piece of work linked to an ID" = WorkPackageSpec,
  Grant | doc "A declared exception to the agent-only write rule" = GrantSpec,
  Declaration | doc "A whole system" = DeclarationSpec,
  MetaSystem
    | doc "A primary declaration in meta and an array of declarations in systems. All system codes must be distinct."
    = std.contract.Sequence [
      { meta | DeclarationSpec, systems | Array DeclarationSpec },
      UniqueCodes,
    ],
}
