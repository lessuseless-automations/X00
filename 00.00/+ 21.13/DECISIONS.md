# X00.21.13 decisions

## X00.21.13 · 2026-12-13 · Accepted · Scan public pushes for private terms

Decision Publish `leak-scan`, a Rust pre-push scanner built by the flake. It
derives its terms from the private and public system files through
nickel-embed, plus an optional terms file, and fails closed.

Rationale The one-way reference rule needs a check at the point where data
leaves. Deriving terms from the inventories keeps the list current without a
second registry. A hook catches mistakes before they reach the host.

Consequences X00 depends on nickel-embed at a pinned revision. Hooks are local
and can be skipped, so branch protection on the host remains necessary. The
meta-system template is the fixture: its private names must be refused.

Related work `x00-5vw`
