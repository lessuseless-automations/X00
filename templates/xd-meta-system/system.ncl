let lib = import "x00/lib.ncl" in
lib.system {
  sys = "R01",
  title = "Research",
  areas = {
    "10-19" = {
      title = "Fieldwork",
      categories = {
        "11" = {
          title = "Surveys",
          ids = { "11.11" = "bird counts" },
        },
      },
    },
  },
}
