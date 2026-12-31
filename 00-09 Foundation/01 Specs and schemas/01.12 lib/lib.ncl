let schema = import "x00/schema.ncl" in
{
  # A structured view for consumers. The JSON index remains a map of titles.
  entries = fun system =>
    std.record.to_array (system | schema.Declaration).ids
    |> std.array.map (fun pair =>
      { address = pair.field, label = pair.value } | schema.Entry),
  system = fun spec =>
    if std.record.has_field "ids" spec then
      std.fail_with "lib.system derives ids from areas. Omit the top-level ids field."
    else
      let tree = spec.areas | schema.Areas in
      (spec & { ids = schema.index tree }) | schema.Declaration,
}
