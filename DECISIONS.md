# X00 decisions

## X00.00.00 · 2026-12-13 · Accepted · Declare the hierarchy in Nickel

A flat repository keeps source paths stable when areas or categories change.
Declare the hierarchy in system.ncl and derive the flat ID index for consumers.
Keep the template fictional and independent of the public inventory.

Open issues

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
