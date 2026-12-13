# Public work

Keep the public inventory in system.ncl. Verify the public source and
dependencies of each entry before publishing. Use fictional data in tests.
Regenerate outputs with `nix run .#generate` and check with `nix flake check`.

For an architectural choice, record the affected ID, date, status, rationale
and consequences in DECISIONS.md. Link the decision to its public work item.
Treat a proposal as open until accepted. Record superseding decisions explicitly.

Use Gebed for registered work or the repository's own Beads tracker when
working locally. Record dependencies only when one task needs another's output.
Before closing, read back the issue, link the change and report observed test
results. If tracking is unavailable, keep a pending note with the decision.
Keep private IDs, paths, task links and agent transcripts out of this repository.

For bootstrap changes, run `bash tests/bootstrap.sh` from the checkout. It uses
temporary directories and a local input override. Pass a full GitHub flake
reference ending in the published revision to test clean installs after release.
Use `nix develop .#custom` for xD imports.
