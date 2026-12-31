let schema = import "x00/schema.ncl" in
{
  meta = import "system.ncl",
  systems = [import "research.ncl"],
} | schema.MetaSystem
