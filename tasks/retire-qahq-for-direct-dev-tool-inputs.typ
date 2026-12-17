#import "@local/mindtape:0.2.0": *

#show: task.with(
  title: "Retire qahq for direct dev-tool inputs",
  status: done(2026, 12, 17),
)

== Summary
The dev shell took jscpd and outdatty from qahq, so the root flake and lock
carried the whole QA bundle and its nested nixpkgs pins. Pin the two tools as
direct flake inputs under `nix/dev/` and load that dev partition from a
package-only root flake, matching ../mmz. The dev shell's packages and the
Justfile comment stay otherwise unchanged; the CI cache reads move to
mlavrinenko's Cachix.

== Scope
- Root `flake.nix`/`flake.lock`: flake-parts partitions; no qahq or dev inputs.
- `nix/dev/flake.nix`, `nix/dev/flake.lock`, `nix/dev/shell.nix`: direct
  `github:kucherenko/jscpd/v5.4.3` and pinned outdatty with
  `inputs.qahq.follows = ""`, plus the moved dev shell.
- `.github/workflows/ci.yml` and `release.yml`: substituter
  `https://mlavrinenko.cachix.org` and key
  `mlavrinenko.cachix.org-1:vNcY3Nf5Y1J0D30uNAwrw44CBHbHDd1tGiA18ANz4XY=`.
- `Justfile`: point the jscpd comment at `nix/dev/flake.nix`.
