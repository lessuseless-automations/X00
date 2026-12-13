# A made-up system. Copy this file to start your own.
#   nickel export example.ncl
let x00 = import "schema.ncl" in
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
