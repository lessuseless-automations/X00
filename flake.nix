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
            "x00/system.ncl" = ./00.00/system.ncl;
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

      # Refuses pushes that add a private system's terms to a public repository
      leakScan =
        pkgs:
        pkgs.rustPlatform.buildRustPackage {
          pname = "leak-scan";
          version = "0.1.0";
          src = ./leak-scan;
          cargoLock = {
            lockFile = ./leak-scan/Cargo.lock;
            outputHashes."nickel-embed-0.1.0" = "sha256-wlxWKd9u7E1s43FS1v28vJVJexuFOzp5xUrK+g6HmZY=";
          };
          nativeCheckInputs = [ pkgs.git ];
          meta.mainProgram = "leak-scan";
        };

      # The meta-system template: D01 is private, R01 public
      leakScanTemplate =
        pkgs:
        pkgs.runCommand "leak-scan-template"
          {
            nativeBuildInputs = [
              pkgs.git
              (leakScan pkgs)
            ];
            NICKEL_IMPORT_PATH = importPath false pkgs;
          }
          ''
            cp -r ${self}/templates/meta-system t && chmod -R u+w t && cd t
            export HOME=$TMPDIR GIT_AUTHOR_NAME=T GIT_AUTHOR_EMAIL=t@example.invalid
            export GIT_COMMITTER_NAME=T GIT_COMMITTER_EMAIL=t@example.invalid
            scan() { leak-scan range system.ncl research.ncl -- HEAD~1..HEAD; }
            git init -q && git add . && git commit -qm base
            echo "bird counts are public" > notes.md && git add notes.md && git commit -qm public
            scan
            echo "see notes-cli" >> notes.md && git commit -qam private
            set +e; scan; status=$?; set -e
            test "$status" -eq 1
            touch $out
          '';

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
        default = export pkgs self "00.00/system.ncl";
        example = export pkgs self "example.ncl";
        generated = generated pkgs;
        leak-scan = leakScan pkgs;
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
        system = export pkgs self "00.00/system.ncl";
        example = export pkgs self "example.ncl";
        instance = export pkgs "${self}/templates/system" "system.ncl";
        composition = export pkgs "${self}/templates/meta-system" "meta-system.ncl";
        custom = xdExport pkgs "${self}/templates/xd-system" "system.ncl";
        mixed = xdExport pkgs "${self}/templates/xd-meta-system" "meta-system.ncl";
        leak-scan = leakScan pkgs;
        leak-scan-template = leakScanTemplate pkgs;
        addresses =
          pkgs.runCommand "addresses"
            {
              nativeBuildInputs = [
                pkgs.nickel
                pkgs.jq
              ];
              NICKEL_IMPORT_PATH = importPath false pkgs;
            }
            ''
              cd ${self}
              bash tests/addresses.sh
              # The check must refuse a file that no ID claims
              cp -r ${self} "$TMPDIR/t" && chmod -R u+w "$TMPDIR/t" && touch "$TMPDIR/t/stray"
              (cd "$TMPDIR/t" && bash tests/addresses.sh 2>&1 || true) | grep -qx "addresses: no ID claims: stray"
              touch "$out"
            '';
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
