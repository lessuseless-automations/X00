# Structural contracts are separate from inventory and composition checks.
let matches = fun pattern =>
  std.contract.from_predicate (fun v => std.is_string v && std.string.is_match pattern v)
in
let check = fun reason valid =>
  std.contract.from_validator (fun value =>
    if valid value then 'Ok else 'Error { message = reason })
in
let SystemCode = matches "^[A-Z][0-9]{2}$" in
let id_pattern = "^[0-9]{2}\\.[0-9]{2}$" in
let Id = matches id_pattern in
let JdReference = matches "^([A-Z][0-9]{2}\\.)?[0-9]{2}\\.[0-9]{2}$" in
let TargetSpec = {
  system | doc "System code within this composition" | SystemCode,
  space | doc "Address space, jd for Johnny.Decimal" | std.string.NonEmpty,
  address | doc "Canonical local address in the target space" | std.string.NonEmpty,
} in
let Reference = std.contract.any_of [JdReference, TargetSpec] in
let WorkPackageNumber = matches "^W[0-9]{4}$" in
let distinct = fun values => std.array.length values == std.array.length (std.array.dedup values) in
let EntrySpec = {
  address | doc "Canonical local AC.ID" | Id,
  label | doc "Title at this address" | String,
} in
let CategorySpec = {
  title | doc "Category name" | String,
  ids | doc "Local AC.ID to label" | { _ : String } | default = {},
} in
let AreaSpec = {
  title | doc "Area name" | String,
  categories | doc "Two-digit category codes" | { _ : CategorySpec } | default = {},
} in
let valid_area = fun area =>
  let digit = std.string.substring 0 1 area.field in
  std.string.is_match "^[0-9]0-[0-9]9$" area.field
  && area.field == "%{digit}0-%{digit}9"
  && std.array.all (fun cat =>
    std.string.is_match "^[0-9]{2}$" cat.field
    && std.string.substring 0 1 cat.field == digit
    && std.array.all (fun id =>
      std.string.is_match id_pattern id && std.string.substring 0 2 id == cat.field
    ) (std.record.fields cat.value.ids)
  ) (std.record.to_array area.value.categories)
in
let AreaMap = std.contract.Sequence [
  { _ : AreaSpec },
  check "Expected matching JD area ranges, categories and IDs"
    (fun areas => std.array.all valid_area (std.record.to_array areas)),
] in
let make_index = fun areas =>
  std.record.values areas
  |> std.array.flat_map (fun a => std.record.values a.categories)
  |> std.array.map (fun c => c.ids)
  |> std.record.merge_all
in
let RuntimeSpec = {
  name | doc "Where the work runs" | String,
  title | doc "Optional project title" | String | optional,
  at | doc "Local ID for folder-based runtimes" | Id | optional,
} in
let WorkPackageSpec = {
  number | doc "W and four digits, unique within the system" | WorkPackageNumber,
  id | doc "The local AC.ID this work package links to" | Id,
  title | doc "A short name" | String,
  runtime | doc "The primary runtime comes first" | Array RuntimeSpec | default = [],
  uses | doc "AC.ID, SYS.AC.ID or structured Target references" | Array Reference | default = [],
} in
let GrantSpec = {
  who | doc "Who may write" | String,
  id | doc "The local AC.ID they may write to" | Id,
} in
let UniqueNumbers = check "Duplicate work package number"
  (fun packages => distinct (std.array.map (fun p => p.number) packages))
in
let Fields = {
  sys | doc "One letter and two digits" | SystemCode,
  title | doc "The system's name" | String,
  areas | doc "Optional hierarchy. Use lib.system to derive ids." | AreaMap | optional,
  ids | doc "Local ID to title. Must equal the hierarchy index when areas exist." | { _ : String },
  work_packages | doc "Work packages" | Array WorkPackageSpec | UniqueNumbers | default = [],
  grants | doc "Exceptions to agent-only writes" | Array GrantSpec | default = [],
  paths
    | doc "Repository paths each local ID owns, relative to the repository root"
    | { _ : Array String }
    | optional,
} in

# Keep custom addresses opaque. Only the JD string form has a fixed prefix.
let target = fun owner ref =>
  if std.is_record ref then ref
  else if std.string.length ref == 5 then { system = owner, space = "jd", address = ref }
  else {
    system = std.string.substring 0 3 ref,
    space = "jd",
    address = std.string.substring 4 9 ref,
  }
in
let resolves = fun member ref =>
  member.sys == ref.system
  && std.record.get_or "space" "jd" member == ref.space
  && std.record.has_field ref.address member.ids
in
let all_uses = fun member valid =>
  std.array.all (fun wp => std.array.all (fun r => valid (target member.sys r)) wp.uses)
    member.work_packages
in
let LocalReferences = check "Unknown work package, runtime, grant, path owner or local dependency target"
  (fun member =>
    let exists = fun id => std.record.has_field id member.ids in
    std.array.all (fun wp =>
      exists wp.id && std.array.all (fun r =>
        !(std.record.has_field "at" r) || exists r.at
      ) (std.record.get_or "runtime" [] wp)
    ) member.work_packages
    && std.array.all (fun grant => exists grant.id) (std.record.get_or "grants" [] member)
    && std.array.all exists (std.record.fields (std.record.get_or "paths" {} member))
    && all_uses member (fun ref => ref.system != member.sys || resolves member ref))
in
let DeclarationSpec = std.contract.Sequence [
  Fields,
  check "Invalid local ID or index inconsistent with declared areas" (fun spec =>
    std.array.all (std.string.is_match id_pattern) (std.record.fields spec.ids)
    && (!(std.record.has_field "areas" spec) || make_index spec.areas == spec.ids)),
  LocalReferences,
] in
let group_members = fun group => [group.meta] @ group.systems in
let Composition = std.contract.Sequence [
  check "Duplicate system code" (fun group =>
    distinct (std.array.map (fun s => s.sys) (group_members group))),
  check "Unknown system, address space or dependency target" (fun group =>
    let members = group_members group in
    std.array.all (fun source => all_uses source (fun ref =>
      std.array.any (fun member => resolves member ref) members)) members),
] in
{
  Target | doc "Cross-space reference" = TargetSpec,
  Entry | doc "JD entry derived from an ID and its title" = EntrySpec,
  Area | doc "One JD area" = AreaSpec,
  Category | doc "One JD category" = CategorySpec,
  Areas | doc "Validated JD hierarchy" = AreaMap,
  Runtime | doc "One place a work package runs" = RuntimeSpec,
  WorkPackage | doc "A piece of work linked to an ID" = WorkPackageSpec,
  Grant | doc "A declared exception to the agent-only write rule" = GrantSpec,
  DeclarationFields | doc "Input fields used by Declaration" = Fields,
  Declaration | doc "JD declaration with local references checked. External targets require composition." = DeclarationSpec,
  MetaSystem
    | doc "JD primary and members with distinct codes and resolved dependencies"
    = std.contract.Sequence [
      { meta | DeclarationSpec, systems | Array DeclarationSpec },
      Composition,
    ],
  externalTargets
    | doc "List qualified targets that still need another system to resolve"
    = fun member =>
        member.work_packages
        |> std.array.flat_map (fun wp => std.array.map (target member.sys) wp.uses)
        |> std.array.filter (fun ref => ref.system != member.sys),
  ClosedReferences
    | doc "For a validated standalone system that must have no external dependencies"
    = check "External reference requires a reviewed composition"
      (fun s => all_uses s (resolves s)),
  PublicMembers
    | doc "Apply after composition with a reviewed list of public system codes"
    = fun approved => check "Composition contains an unreviewed public member"
        (fun group => std.array.all (fun m => std.array.elem m.sys approved) (group_members group)),
  index | doc "Derive the flat JD index from validated areas" = make_index,
  Code | doc "JD system routing code" = SystemCode,
  PackageNumber | doc "W followed by four digits" = WorkPackageNumber,
  UniquePackages | doc "Check package number uniqueness after validation" = UniqueNumbers,
  LocalTargets | doc "Check local targets of a validated declaration" = LocalReferences,
  CompositionChecks | doc "Check membership and routing after validating each system" = Composition,
}
