# The source of .github/workflows/ci.yml
let systems = import "systems.ncl" in
{
  name = "check",
  on = { push = {}, pull_request = {} },
  permissions = { contents = "read" },
  jobs.check = {
    strategy = {
      "fail-fast" = false,
      matrix.include =
        std.record.to_array systems
        |> std.array.map (fun { field, value } => { system = field, os = value }),
    },
    "runs-on" = "${{ matrix.os }}",
    steps = [
      { uses = "actions/checkout@v7" },
      { uses = "cachix/install-nix-action@v32" },
      { run = "nix flake check --print-build-logs" },
    ],
  },
}
