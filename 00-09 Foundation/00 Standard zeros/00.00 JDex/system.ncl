let lib = import "x00/lib.ncl" in
lib.system {
  sys = "X00",
  title = "Meta-system core's source",
  areas = {
    "00-09" = {
      title = "Foundation",
      categories = {
        "00" = {
          title = "Standard zeros",
          ids = {
            "00.00" = "JDex",
            "00.02" = "Task and project management",
            "00.05" = "Lair",
          },
        },
        "01" = {
          title = "Specs and schemas",
          ids = {
            "01.11" = "schema",
            "01.12" = "lib",
            "01.13" = "example",
          },
        },
        "02" = {
          title = "Documentation",
          ids = { "02.11" = "readme" },
        },
        "03" = {
          title = "Spec templates",
          ids = {
            "03.11" = "jd-system",
            "03.12" = "jd-meta-system",
            "03.13" = "xd-system",
            "03.14" = "xd-meta-system",
          },
        },
        "04" = {
          title = "Libraries",
          ids = {
            "04.11" = "rust-nickel + nickel-embed",
            "04.12" = "py-ncl",
            "04.13" = "go-ncl",
            "04.14" = "gleam-ncl",
            "04.15" = "ncl-binder-er",
            "04.16" = "marimo-typst-anywidget",
          },
        },
      },
    },
    "10-19" = {
      title = "Definitions",
      categories = {
        "11" = {
          title = "Organizing schemes",
          ids = {
            "11.11" = "xD",
            "11.12" = "jd-nnn",
          },
        },
      },
    },
    "20-29" = {
      title = "Tools",
      categories = {
        "21" = {
          title = "Johnny.Decimal tools",
          ids = {
            "21.11" = "jd-org-task",
            "21.12" = "xjd-lint",
            "21.13" = "leak-scan",
            "21.14" = "meta-api",
          },
        },
      },
    },
    "40-49" = {
      title = "Infrastructure",
      categories = {
        "41" = {
          title = "Build and CI",
          ids = {
            "41.11" = "flake",
            "41.12" = "checks",
          },
        },
        "42" = {
          title = "Dev templates",
          ids = {
            "42.11" = "nix-dev-environment-templates",
          },
        },
      },
    },
    "50-59" = {
      title = "Agents",
      categories = {
        "51" = {
          title = "Agent platforms",
          ids = {
            "51.11" = "xdg-agents",
            "51.12" = "tracking adapter",
          },
        },
      },
    },
  },
  # Every tracked path belongs to one ID. The address check tests both ways.
  # Each ID's files live in its folder, area/category/ID. Paths at the root
  # are the few that tools only look for there (Nix, GitHub, agents, Beads).
  paths = {
    "00.00" = ["00-09 Foundation/00 Standard zeros/00.00 JDex"],
    "00.02" = [".beads"],
    "00.05" = ["AGENTS.md", "CLAUDE.md"],
    "01.11" = ["00-09 Foundation/01 Specs and schemas/01.11 schema"],
    "01.12" = ["00-09 Foundation/01 Specs and schemas/01.12 lib"],
    "01.13" = ["00-09 Foundation/01 Specs and schemas/01.13 example"],
    "02.11" = ["00-09 Foundation/02 Documentation/02.11 readme", "README.md"],
    "03.11" = ["00-09 Foundation/03 Spec templates/03.11 jd-system"],
    "03.12" = ["00-09 Foundation/03 Spec templates/03.12 jd-meta-system"],
    "03.13" = ["00-09 Foundation/03 Spec templates/03.13 xd-system"],
    "03.14" = ["00-09 Foundation/03 Spec templates/03.14 xd-meta-system"],
    "21.13" = ["20-29 Tools/21 Johnny.Decimal tools/21.13 leak-scan"],
    "21.14" = ["20-29 Tools/21 Johnny.Decimal tools/21.14 meta-api"],
    "41.11" = ["flake.nix", "flake.lock"],
    "41.12" = ["40-49 Infrastructure/41 Build and CI/41.12 checks", ".github"],
    "51.12" = ["50-59 Agents/51 Agent platforms/51.12 tracking adapter"],
  },
  # Work packages for the public tools built in this repository. Each one is
  # the project where that tool's work happens.
  work_packages = [
    {
      number = "W0001",
      id = "04.11",
      title = "rust-nickel + nickel-embed",
      runtime = [{ name = "claude.ai", title = "X00.W0001~04.11 rust-nickel + nickel-embed" }],
      uses = ["04.11"],
    },
    {
      number = "W0002",
      id = "04.15",
      title = "ncl-binder-er",
      runtime = [{ name = "claude.ai", title = "X00.W0002~04.15 ncl-binder-er" }],
      uses = ["04.15"],
    },
    {
      number = "W0003",
      id = "11.11",
      title = "xD",
      runtime = [{ name = "claude.ai", title = "X00.W0003~11.11 xD" }],
      uses = ["11.11"],
    },
    {
      number = "W0004",
      id = "11.12",
      title = "jd-nnn",
      runtime = [{ name = "claude.ai", title = "X00.W0004~11.12 jd-nnn" }],
      uses = ["11.12"],
    },
    {
      number = "W0005",
      id = "51.11",
      title = "xdg-agents",
      runtime = [{ name = "claude.ai", title = "X00.W0005~51.11 xdg-agents" }],
      uses = ["51.11"],
    },
  ],
}
