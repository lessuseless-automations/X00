# Your system. Replace the made-up values with yours.
let lib = import "x00/lib.ncl" in
lib.system {
  sys = "D01",
  title = "Demo",
  areas = {
    "10-19" = {
      title = "Tools",
      categories = {
        "11" = {
          title = "Notes",
          ids = {
            "11.11" = "notes-cli",
            "11.12" = "sync-store",
          },
        },
      },
    },
  },
  work_packages = [
    {
      number = "W0011",
      id = "11.11",
      title = "notes-cli",
      runtime = [
        { name = "claude.ai", title = "D01.W0011~11.11 notes-cli" },
        { name = "claude-code", at = "11.11" },
      ],
      uses = ["11.11", "11.12"],
    },
  ],
}
