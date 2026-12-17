# The dev shell. The root flake's `dev` partition loads this module with the
# inputs of nix/dev/flake.nix beside its own, so none of those inputs reach
# the lock of a flake that takes octrimmer as an input.
{ inputs, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    {
      # For `nix develop`:
      devShells.default = pkgs.mkShell {
        nativeBuildInputs = [
          # npm >= 11.5.1, for trusted publishing from .github/workflows/release.yml.
          pkgs.nodejs_24
          pkgs.just
          # `just e2e` reads opencode's JSON event stream and the trim
          # records back with jq; shellcheck keeps the script it lives in
          # under the same gate as the TypeScript.
          pkgs.jq
          pkgs.shellcheck
          # Lints .github/workflows, shellchecking their run: steps too.
          pkgs.actionlint
          # Scans every commit for secrets before the repo or npm sees them.
          pkgs.gitleaks
          # The Rust jscpd port, prebuilt on mlavrinenko's Cachix.
          inputs.jscpd.packages.${system}.default
          # README.md is rendered from docs/readme.typ by typlite, which
          # ships inside tinymist.
          pkgs.tinymist
          # Flags prose the code can outgrow; see outdatty.yaml.
          inputs.outdatty.packages.${system}.default
        ];
      };
    };
}
