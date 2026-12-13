{
  description = "X00.00.00 - Meta-system core's source";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  inputs.xd = {
    url = "github:indeterminate-systems/xD/c7f555467af951b61cc1773aa5a2a5ca208a9ebf";
    flake = false;
  };

  outputs =
    {
      self,
      nixpkgs,
      xd,
    }:
    let
      # systems.json is generated from systems.ncl
      systems = builtins.attrNames (builtins.fromJSON (builtins.readFile ./systems.json));
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      importPath =
        withXD: pkgs:
        pkgs.linkFarm "x00-import-path" (
          {
            "x00/schema.ncl" = ./schema.ncl;
            "x00/lib.ncl" = ./lib.ncl;
            "x00/system.ncl" = ./system.ncl;
          }
          // nixpkgs.lib.optionalAttrs withXD {
            "x00/custom.ncl" = ./custom.ncl;
            "xd" = "${xd}/nickel";
          }
        );

      # Check a system's Nickel file against its contracts and write it as JSON
      exportWith =
        withXD: pkgs: src: file:
        pkgs.runCommand "system.json"
          {
            nativeBuildInputs = [ pkgs.nickel ];
            NICKEL_IMPORT_PATH = importPath withXD pkgs;
          }
          ''
            nickel export ${src}/${file} > $out
          '';

      # A shell where `nickel export system.ncl` finds the schema
      shellWith =
        withXD: pkgs:
        pkgs.mkShell {
          packages = [ pkgs.nickel ];
          NICKEL_IMPORT_PATH = importPath withXD pkgs;
        };

      export = exportWith false;
      shell = shellWith false;
      xdExport = exportWith true;
      xdShell = shellWith true;

      generatedFiles = [
        "README.md"
        "REFERENCE.md"
        "systems.json"
        ".github/workflows/ci.yml"
        "templates/system/system.ncl"
        "templates/meta-system/system.ncl"
      ];

      generated =
        pkgs:
        pkgs.runCommand "generated" { nativeBuildInputs = [ pkgs.nickel ]; } ''
          mkdir -p $out/.github/workflows $out/templates/{system,meta-system}
          cd ${self}
          nickel export readme.ncl --format text > $out/README.md
          nickel doc schema.ncl --stdout > $out/REFERENCE.md
          nickel export systems.ncl > $out/systems.json
          echo '# Generated from ci.ncl. Do not edit.' > $out/.github/workflows/ci.yml
          nickel export ci.ncl --format yaml >> $out/.github/workflows/ci.yml
          echo '# Your system. Replace the made-up values with yours.' > $out/templates/system/system.ncl
          sed -e '/^#/d' -e 's|import "lib.ncl"|import "x00/lib.ncl"|' example.ncl >> $out/templates/system/system.ncl
          cp $out/templates/system/system.ncl $out/templates/meta-system/system.ncl
        '';
    in
    {
      # For your own instance: x00.lib.export pkgs ./. "system.ncl"
      lib = {
        tracking = import ./tracking.nix;
        inherit
          export
          shell
          xdExport
          xdShell
          ;
      };

      # nix flake init -t github:lessuseless-automations/X00
      templates = {
        default = self.templates.jd-system;
        jd-system = self.templates.system;
        jd-meta-system = self.templates.meta-system;
        xd-system = {
          path = ./templates/xd-system;
          description = "One system using a custom xD address pattern";
        };
        xd-meta-system = {
          path = ./templates/xd-meta-system;
          description = "Compose JD and custom xD systems";
        };
        system = {
          path = ./templates/system;
          description = "One Johnny.Decimal system";
        };
        meta-system = {
          path = ./templates/meta-system;
          description = "Compose systems with distinct codes";
        };
      };

      packages = forAll (pkgs: {
        default = export pkgs self "system.ncl";
        example = export pkgs self "example.ncl";
        generated = generated pkgs;
      });

      apps = forAll (pkgs: {
        generate = {
          type = "app";
          meta.description = "Rewrite the generated files from their Nickel sources";
          program = "${pkgs.writeShellScript "generate" (
            nixpkgs.lib.concatMapStrings (f: ''
              install -D -m644 ${generated pkgs}/${f} ./${f}
            '') generatedFiles
          )}";
        };
      });

      checks = forAll (pkgs: {
        trackingDisabled = assert self.lib.tracking { enabled = false; } == {}; pkgs.runCommand "tracking-disabled" {} "touch $out";
        system = export pkgs self "system.ncl";
        example = export pkgs self "example.ncl";
        instance = export pkgs "${self}/templates/system" "system.ncl";
        composition = export pkgs "${self}/templates/meta-system" "meta-system.ncl";
        custom = xdExport pkgs "${self}/templates/xd-system" "system.ncl";
        mixed = xdExport pkgs "${self}/templates/xd-meta-system" "meta-system.ncl";
        contracts =
          pkgs.runCommand "bootstrap-contracts"
            {
              nativeBuildInputs = [ pkgs.nickel ];
              NICKEL_IMPORT_PATH = importPath true pkgs;
            }
            ''
              cd ${self}
              bash tests/contracts.sh
              touch "$out"
            '';
        generated = pkgs.runCommand "generated-is-current" { } (
          nixpkgs.lib.concatMapStrings (f: ''
            diff -u ${self}/${f} ${generated pkgs}/${f}
          '') generatedFiles
          + "touch $out\n"
        );
      });

      devShells = forAll (pkgs: {
        default = shell pkgs;
        custom = xdShell pkgs;
      });
    };
}
