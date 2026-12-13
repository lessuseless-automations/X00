{
  description = "X00.00.00 - Meta-system core's source";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      # Check a system's Nickel file against its contracts and write it as JSON
      export =
        pkgs: src: file:
        pkgs.runCommand "system.json" { nativeBuildInputs = [ pkgs.nickel ]; } ''
          nickel export ${src}/${file} > $out
        '';
    in
    {
      # For your own instance: x00.lib.export pkgs ./. "system.ncl"
      lib = { inherit export; };

      packages = forAll (pkgs: { default = export pkgs self "example.ncl"; });
      checks = forAll (pkgs: { example = export pkgs self "example.ncl"; });
      devShells = forAll (pkgs: { default = pkgs.mkShell { packages = [ pkgs.nickel ]; }; });
    };
}
