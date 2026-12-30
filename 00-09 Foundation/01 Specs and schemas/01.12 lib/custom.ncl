# xD owns local grammar. Keep its executable pattern until validation is complete.
let xd = import "xd/main.ncl" in
let schema = import "x00/schema.ncl" in
let Package = {
  number | schema.PackageNumber,
  id | std.string.NonEmpty,
  title | String,
  uses | Array schema.Target | default = [],
} in
let Fields = {
  sys | schema.Code,
  title | String,
  space | std.string.NonEmpty,
  ids | { _ : String },
  work_packages | Array Package | schema.UniquePackages | default = [],
} in
let parse_entry = fun pattern key title =>
  let entry = pattern.parse (key ++ " " ++ title) in
  if entry == null
    || !std.record.has_field "label" entry
    || entry.label != title
    || pattern.render entry.address != key
    || pattern.write entry != key ++ " " ++ title
  then std.fail_with "Invalid or noncanonical xD entry: %{key}"
  else entry
in
let build = fun grammar spec =>
  let checked = spec | Fields | schema.LocalTargets in
  let parsed = std.record.map (parse_entry grammar) checked.ids in
  let stack = { pattern | not_exported = grammar } & xd.units.work_packages in
  let check_link = fun wp =>
    let raw = "%{wp.number}~%{wp.id}" in
    let link = stack.work_packages.parse raw in
    link != null && link.link == (std.record.get wp.id parsed).address
      && stack.work_packages.write link == raw
  in
  if checked.space == "jd" then std.fail_with "The jd space is reserved for JD declarations"
  else if !std.array.all check_link checked.work_packages then
    std.fail_with "Work package link does not round-trip through xD"
  else checked & {
    entries = parsed,
    local_pattern | not_exported = grammar,
  }
in
let member = fun value =>
  if std.record.has_field "space" value then
    build value.local_pattern (std.record.remove "entries" (std.record.remove "local_pattern" value))
  else value | schema.Declaration
in
{
  system = build,
  compose = fun primary members =>
    { meta = member primary, systems = std.array.map member members }
      | schema.CompositionChecks,
}
