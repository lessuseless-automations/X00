{
  description = "X00.00.00 - Meta-system core's source";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      # systems.json is generated from systems.ncl
      systems = builtins.attrNames (builtins.fromJSON (builtins.readFile ./systems.json));
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      # Check a system's Nickel file against its contracts and write it as JSON
      export =
        pkgs: src: file:
        pkgs.runCommand "system.json" { nativeBuildInputs = [ pkgs.nickel ]; } ''
          nickel export ${src}/${file} > $out
        '';

      generatedFiles = [
        "README.md"
        "REFERENCE.md"
        "systems.json"
        ".github/workflows/ci.yml"
      ];

      generated =
        pkgs:
        pkgs.runCommand "generated" { nativeBuildInputs = [ pkgs.nickel ]; } ''
          mkdir -p $out/.github/workflows
          cd ${self}
          nickel export readme.ncl --format text > $out/README.md
          nickel doc schema.ncl --stdout > $out/REFERENCE.md
          nickel export systems.ncl > $out/systems.json
          echo '# Generated from ci.ncl. Do not edit.' > $out/.github/workflows/ci.yml
          nickel export ci.ncl --format yaml >> $out/.github/workflows/ci.yml
        '';
    in
    {
      # For your own instance: x00.lib.export pkgs ./. "system.ncl"
      lib = { inherit export; };

      packages = forAll (pkgs: {
        default = export pkgs self "example.ncl";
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
        example = export pkgs self "example.ncl";
        generated = pkgs.runCommand "generated-is-current" { } (
          nixpkgs.lib.concatMapStrings (f: ''
            diff -u ${self}/${f} ${generated pkgs}/${f}
          '') generatedFiles
          + "touch $out\n"
        );
      });

      devShells = forAll (pkgs: { default = pkgs.mkShell { packages = [ pkgs.nickel ]; }; });
    };
}
