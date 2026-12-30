{
  description = "My custom xD meta-system, built on X00";

  inputs.x00.url = "github:lessuseless-automations/X00";

  outputs =
    { self, x00 }:
    let
      nixpkgs = x00.inputs.nixpkgs;
      forAll =
        f: nixpkgs.lib.genAttrs (builtins.attrNames x00.packages) (system: f nixpkgs.legacyPackages.${system});
      system = pkgs: x00.lib.xdExport pkgs self "meta-system.ncl";
    in
    {
      packages = forAll (pkgs: { default = system pkgs; });
      checks = forAll (pkgs: { system = system pkgs; });
      devShells = forAll (pkgs: { default = x00.lib.xdShell pkgs; });
    };
}
