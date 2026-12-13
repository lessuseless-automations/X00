{
  description = "X00.00.00 - Meta-system core's source";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      # systems.json is generated from systems.ncl
      systems = builtins.attrNames (builtins.fromJSON (builtins.readFile ./systems.json));
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      importPath = pkgs: pkgs.linkFarm "x00-import-path" {
        "x00/schema.ncl" = ./schema.ncl;
        "x00/lib.ncl" = ./lib.ncl;
        "x00/system.ncl" = ./system.ncl;
      };

      # Check a system's Nickel file against its contracts and write it as JSON
      export =
        pkgs: src: file:
        pkgs.runCommand "system.json"
          {
            nativeBuildInputs = [ pkgs.nickel ];
            NICKEL_IMPORT_PATH = importPath pkgs;
          }
          ''
            nickel export ${src}/${file} > $out
          '';

      # A shell where `nickel export system.ncl` finds the schema
      shell =
        pkgs:
        pkgs.mkShell {
          packages = [ pkgs.nickel ];
          NICKEL_IMPORT_PATH = importPath pkgs;
        };

      generatedFiles = [
        "README.md"
        "REFERENCE.md"
        "systems.json"
        ".github/workflows/ci.yml"
        "template/system.ncl"
      ];

      generated =
        pkgs:
        pkgs.runCommand "generated" { nativeBuildInputs = [ pkgs.nickel ]; } ''
          mkdir -p $out/.github/workflows $out/template
          cd ${self}
          nickel export readme.ncl --format text > $out/README.md
          nickel doc schema.ncl --stdout > $out/REFERENCE.md
          nickel export systems.ncl > $out/systems.json
          echo '# Generated from ci.ncl. Do not edit.' > $out/.github/workflows/ci.yml
          nickel export ci.ncl --format yaml >> $out/.github/workflows/ci.yml
          echo '# Your system. Replace the made-up values with yours.' > $out/template/system.ncl
          sed -e '/^#/d' -e 's|import "lib.ncl"|import "x00/lib.ncl"|' example.ncl >> $out/template/system.ncl
        '';
    in
    {
      # For your own instance: x00.lib.export pkgs ./. "system.ncl"
      lib = { inherit export shell; };

      # nix flake init -t github:lessuseless-automations/X00
      templates.default = {
        path = ./template;
        description = "A system that takes its schema from X00";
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
        system = export pkgs self "system.ncl";
        example = export pkgs self "example.ncl";
        instance = export pkgs "${self}/template" "system.ncl";
        generated = pkgs.runCommand "generated-is-current" { } (
          nixpkgs.lib.concatMapStrings (f: ''
            diff -u ${self}/${f} ${generated pkgs}/${f}
          '') generatedFiles
          + "touch $out\n"
        );
      });

      devShells = forAll (pkgs: { default = shell pkgs; });
    };
}
