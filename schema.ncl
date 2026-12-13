# Contracts for an X00 system and its work packages.
# A system declares its values and applies `Declaration` (see example.ncl).
let matches = fun pattern =>
  std.contract.from_predicate (fun v => std.is_string v && std.string.is_match pattern v)
in
let SystemCode = matches "^[A-Z][0-9]{2}$" in
let Id = matches "^[0-9]{2}\\.[0-9]{2}$" in
# An ID in this system, or in another one with its code in front
let Reference = matches "^([A-Z][0-9]{2}\\.)?[0-9]{2}\\.[0-9]{2}$" in
let WorkPackageNumber = matches "^W[0-9]{4}$" in

let Runtime = {
  name | doc "Where the work runs, like claude.ai or claude-code" | String,
  title | doc "The project's title, for runtimes that have projects" | String | optional,
  at | doc "The ID whose folder it runs in, for folder-based runtimes" | Id | optional,
} in

let WorkPackage = {
  number | WorkPackageNumber,
  id | doc "The ID this work package is linked to" | Id,
  title | String,
  runtime | doc "The first one is the primary" | Array Runtime | default = [],
  uses | doc "IDs this work draws on" | Array Reference | default = [],
} in

# Only agents edit a system. A grant is a declared exception.
let Grant = {
  who | String,
  id | Id,
} in

let unique_numbers =
  std.contract.from_predicate (fun packages =>
    let numbers = std.array.map (fun p => p.number) packages in
    std.array.length numbers
    == std.array.length
      (std.array.fold_left
        (fun seen n => if std.array.elem n seen then seen else seen @ [n])
        [] numbers)
  )
in

{
  Declaration = {
    sys | SystemCode,
    title | String,
    ids | doc "ID to title" | { _ : String },
    work_packages | Array WorkPackage | unique_numbers | default = [],
    grants | Array Grant | default = [],
  },
}
