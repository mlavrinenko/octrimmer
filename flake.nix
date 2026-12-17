{
  description = "octrimmer — manual context trimmer for OpenCode";

  # Only what `packages.default` builds from. The dev shell's inputs sit in
  # nix/dev/flake.nix, so a flake that takes octrimmer as an input locks
  # these and nothing else.
  inputs = {
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    inputs@{ self, flake-parts, nixpkgs }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ flake-parts.flakeModules.partitions ];

      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-darwin"
        "x86_64-linux"
      ];

      # `nix develop` loads the dev partition, and with it nix/dev's inputs;
      # `nix build`, `nix run` and `nix flake check` never do.
      partitionedAttrs.devShells = "dev";
      partitions.dev = {
        extraInputsFlake = ./nix/dev;
        module = ./nix/dev/shell.nix;
      };

      flake = {
        # Home-manager: `programs.octrimmer.enable = true;` links the plugin into
        # ~/.config/opencode/plugins/, and the plugin registers its own skill.
        homeManagerModules.default =
          {
            config,
            lib,
            pkgs,
            ...
          }:
          let
            cfg = config.programs.octrimmer;
          in
          {
            options.programs.octrimmer = {
              enable = lib.mkEnableOption "octrimmer, the trim-context plugin for opencode";
              package = lib.mkOption {
                type = lib.types.package;
                default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
                defaultText = lib.literalExpression "octrimmer.packages.\${system}.default";
                description = "The octrimmer package to load.";
              };
            };
            config = lib.mkIf cfg.enable {
              xdg.configFile."opencode/plugins/octrimmer.js".source = cfg.package.plugin;
            };
          };
      };

      perSystem =
        { system, ... }:
        let
          pkgs = import nixpkgs { inherit system; };
          inherit (pkgs) lib;
        in
        {
          # The npm package as installed: dist/ beside skills/, which is where
          # the plugin looks for its skill. `.plugin` is the file to load.
          packages.default = pkgs.buildNpmPackage (finalAttrs: {
            pname = "octrimmer";
            version = (lib.importJSON ./package.json).version;
            src = lib.fileset.toSource {
              root = ./.;
              fileset = lib.fileset.unions [
                ./package.json
                ./package-lock.json
                ./index.ts
                ./lib
                ./skills
                ./tsconfig.json
                ./tsup.config.ts
                ./README.md
                ./LICENSE
              ];
            };
            # Read straight from the lock, so no hash goes stale on a bump.
            npmDeps = pkgs.importNpmLock { npmRoot = finalAttrs.src; };
            npmConfigHook = pkgs.importNpmLock.npmConfigHook;
            # package.json carries no scripts; the Justfile's `build` is this.
            dontNpmBuild = true;
            buildPhase = ''
              runHook preBuild
              npx tsup --silent
              runHook postBuild
            '';
            passthru.plugin = "${finalAttrs.finalPackage}/lib/node_modules/octrimmer/dist/index.js";
            meta = {
              description = "Manual context trimmer for opencode";
              homepage = "https://github.com/mlavrinenko/octrimmer";
              license = lib.licenses.mit;
            };
          });

          checks.default = self.packages.${system}.default;
        };
    };
}
