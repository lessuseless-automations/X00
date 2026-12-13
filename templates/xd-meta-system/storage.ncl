let xd = import "xd/main.ncl" in
let custom = import "x00/custom.ncl" in
let shelf = xd.pattern [
  xd.slot { name = "shelf", width = 2, alphabet = xd.alphabets.hex },
  xd.sep.label,
  xd.label,
] in
custom.system shelf {
  sys = "S01",
  title = "Storage",
  space = "shelf",
  ids = { "FF" = "Shelf" },
  work_packages = [
    {
      number = "W0001",
      id = "FF",
      title = "Shelf",
      uses = [{ system = "R01", space = "jd", address = "11.11" }],
    },
  ],
}
