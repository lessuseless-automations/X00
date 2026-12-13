let lib = import "lib.ncl" in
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
          },
        },
        "01" = { title = "Specs and schemas" },
        "03" = { title = "Spec templates" },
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
          },
        },
      },
    },
    "40-49" = {
      title = "Infrastructure",
      categories = {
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
          },
        },
      },
    },
  },
}
