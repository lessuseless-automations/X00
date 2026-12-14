# X00.00.00 decisions

## X00.00.00 · 2026-12-13 · Accepted · Declare the hierarchy in Nickel

A flat repository keeps source paths stable when areas or categories change.
Declare the hierarchy in system.ncl and derive the flat ID index for consumers.
Keep the template fictional and independent of the public inventory.

Related issues

- `x00-2y8` Reject an additional hand-written ID index and nonnumeric area ranges.
- `x00-g1m` Validate local references and reject dependencies on nonpublic systems.
- `x00-fji` Add regression cases for these failures to the flake checks.

## X00.00.00 · 2026-12-13 · Accepted · Bootstrap one system or a meta-system

A single system can use local AC.ID addresses. When several systems share a
workspace, SYS.AC.ID distinguishes projects with the same local address.
Keep the standalone template as the default. Offer a meta-system template
and a shared contract for validating each declaration and enforcing distinct
system codes. Both templates work without agent services. Each installation
chooses its own inventory and members.

Implementation and checks are tracked in `x00-bfq`.

## X00.00.00 · 2026-12-13 · Accepted · Choose addressing and composition independently

Offer jd-system, jd-meta-system, xd-system and xd-meta-system. Preserve the
original JD selectors and their JSON shape. A code selects a system within
its composition. Each system interprets its own addresses. A typed target
keeps that interpretation explicit when two members use different grammars.

Use pinned xD Nickel patterns for custom addresses. Keep JD entry labels
as strings on disk and expose a structured view for callers. Validate local
targets at declaration time and external targets when membership is known.
Require a separate visibility review for public compositions.

Tracked under `x00-qgr`, `x00-2y8`, `x00-g1m` and `x00-fji`.

## X00.00.00 · 2026-12-13 · Accepted · Optional tracking adapter

For x00-gke, expose `lib.tracking` separately from inventory exports. Reuse
the Vix Gebed role and Yen MCP sink reducer to keep one protocol definition.
Callers supply source pins and an executable implementing the MCP subcommand.
They control registry selection and isolation. No template enables tracking.

## X00.00.00 · 2026-12-13 · Accepted · Review decisions across sessions

Decision Read existing decisions before edits and link committed decisions
to their owning issues after verification.

Rationale A future session can recover the choice and inspect its evidence
without a transcript or a memory service.

Consequences Offline review remains available. Reconcile pending evidence
when tracking resumes. Issue closure requires separate review.

Related work `x00-srr`

## X00.00.00 · 2026-12-13 · Accepted · Address every repository path

Decision Every tracked path in the repository belongs to an ID in the JDex.
The JDex lives in folder `00.00/`: the index `system.ncl` at its top level,
and decisions as extended children `00.00+ <ID>`, one folder per ID, in
`00.00/+ <ID>/DECISIONS.md`. Category-wide decisions use `+ AC.00`. An
optional `paths` field in a declaration maps each local ID to the paths it
owns. Code paths stay flat, as decided in "Declare the hierarchy in Nickel".
`tests/addresses.sh` fails the flake check when a tracked file is claimed by
no ID, when a claimed path does not exist, when `00.00/` holds anything else,
when a `+` folder names no ID or category, or when a heading's address
differs from its folder. Slot `.05` is named Lair, the agents' home, in place
of the official name AI.

Rationale The JDex is the source of truth for what the repository contains.
Johnny.Decimal keeps notes on an entry with the JDex and splits long notes
into extended children, so decisions sit beside the index, keyed by the ID
they concern. Flat code paths stay stable when an item changes category;
only its `+` folder is renamed.

Consequences `system.ncl` moved to `00.00/system.ncl`. The flake keeps the
import name `x00/system.ncl`, so dependent systems are unaffected, but local
paths such as pre-push hooks change. Decision tooling reads the `00.00/`
tree instead of one file. The `paths` field is optional, so existing
declarations and their JSON are unchanged. Template decisions stay outside
the copied template folders. The new IDs are listed in `00.00/system.ncl`.

Related work `x00-6v1`
