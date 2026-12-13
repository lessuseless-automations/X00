let schema = import "schema.ncl" in
let entries = std.record.to_array in
let digit = std.string.substring 0 1 in
let valid_area = fun area =>
  let d = digit area.field in
  area.field == "%{d}0-%{d}9"
  && std.array.all (fun cat =>
    std.string.is_match "^[0-9]{2}$" cat.field
    && digit cat.field == d
    && std.array.all (fun id =>
      std.string.is_match "^[0-9]{2}\\.[0-9]{2}$" id
      && std.string.substring 0 2 id == cat.field
    ) (std.record.fields cat.value.ids)
  ) (entries area.value.categories)
in
let Hierarchy = std.contract.from_predicate (fun areas =>
  std.array.all valid_area (entries areas)
) in
{
  # Keep the flat ID index available to consumers of the original declaration.
  system = fun spec =>
    let tree = spec.areas | schema.Areas | Hierarchy in
    let categories = std.array.flat_map (fun a => std.record.values a.categories)
      (std.record.values tree) in
    (spec & { ids = std.record.merge_all (std.array.map (fun c => c.ids) categories) })
      | schema.Declaration,
}
