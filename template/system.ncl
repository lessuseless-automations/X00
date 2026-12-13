# Your system. Replace the made-up values with yours.
let x00 = import "x00/schema.ncl" in
{
  sys = "D01",
  title = "Demo",
  ids = {
    "11.11" = "notes-cli",
    "11.12" = "sync-store",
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
} | x00.Declaration
