# X00.21.14 decisions

## X00.21.14 · 2026-12-31 · Accepted · Start the meta-api read-only

Decision Publish `meta-api`, a command built by `x00.lib.api` from a JD
system's or composition's checked export. It answers `lookup`, `list`,
`systems` and `export`, and has no command that writes. A lookup takes
`SYS.AC.ID`, `AC.ID` in the primary system, `SYS.W0011`, a category, an area
or a system code, and returns the name, area, category, Johnny.Decimal folder,
owned paths and work packages. An unknown address is an error.

Rationale The meta entry point needs one way for people and agents to read
the whole system before anything is allowed to change it. Answering from the
Nickel export keeps Nickel the only source, and keeping it read-only leaves
ID allocation to reviewed reservations.

Consequences A private meta-system builds its own `meta-api` from its own
inventory, so X00 stays free of private names. Custom xD members are not
covered yet. A write path, if any, needs its own decision.
