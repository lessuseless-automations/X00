# X00 decisions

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

## X00.00.00 · 2026-12-13 · Proposed · Scan public pushes for private terms

Decision Publish `leak-scan`, a Rust pre-push scanner built by the flake. It
derives its terms from the private and public system files through
nickel-embed, plus an optional terms file, and fails closed.

Rationale The one-way reference rule needs a check at the point where data
leaves. Deriving terms from the inventories keeps the list current without a
second registry. A hook catches mistakes before they reach the host.

Consequences X00 depends on nickel-embed at a pinned revision. Hooks are local
and can be skipped, so branch protection on the host remains necessary. The
meta-system template is the fixture: its private names must be refused.

Related work `x00-PENDING`
