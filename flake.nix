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
      # Every file lives in its Johnny.Decimal folder: area/category/ID.
      dir = {
        jdex = "00-09 Foundation/00 Standard zeros/00.00 JDex";
        schema = "00-09 Foundation/01 Specs and schemas/01.11 schema";
        lib = "00-09 Foundation/01 Specs and schemas/01.12 lib";
        example = "00-09 Foundation/01 Specs and schemas/01.13 example";
        readme = "00-09 Foundation/02 Documentation/02.11 readme";
        jd-system = "00-09 Foundation/03 Spec templates/03.11 jd-system";
        jd-meta-system = "00-09 Foundation/03 Spec templates/03.12 jd-meta-system";
        xd-system = "00-09 Foundation/03 Spec templates/03.13 xd-system";
        xd-meta-system = "00-09 Foundation/03 Spec templates/03.14 xd-meta-system";
        leak-scan = "20-29 Tools/21 Johnny.Decimal tools/21.13 leak-scan";
        meta-api = "20-29 Tools/21 Johnny.Decimal tools/21.14 meta-api";
        checks = "40-49 Infrastructure/41 Build and CI/41.12 checks";
        tracking = "50-59 Agents/51 Agent platforms/51.12 tracking adapter";
      };
      # A folder as a path. Store names cannot hold spaces, so name the copy.
      folder = name: builtins.path {
        path = ./. + "/${dir.${name}}";
        inherit name;
      };

      # systems.json is generated from systems.ncl
      systems = builtins.attrNames (builtins.fromJSON (builtins.readFile (./. + "/${dir.checks}/systems.json")));
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      importPath =
        withXD: pkgs:
        pkgs.linkFarm "x00-import-path" (
          {
            "x00/schema.ncl" = "${self}/${dir.schema}/schema.ncl";
            "x00/lib.ncl" = "${self}/${dir.lib}/lib.ncl";
            "x00/system.ncl" = "${self}/${dir.jdex}/system.ncl";
          }
          // nixpkgs.lib.optionalAttrs withXD {
            "x00/custom.ncl" = "${self}/${dir.lib}/custom.ncl";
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
            nickel export "${src}/${file}" > $out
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
          src = folder "leak-scan";
          cargoLock = {
            lockFile = (folder "leak-scan") + "/Cargo.lock";
            outputHashes."nickel-embed-0.1.0" = "sha256-wlxWKd9u7E1s43FS1v28vJVJexuFOzp5xUrK+g6HmZY=";
          };
          nativeCheckInputs = [ pkgs.git ];
          # Resolve x00/ imports to this revision's files, wherever they sit.
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postInstall = ''
            wrapProgram $out/bin/leak-scan --suffix NICKEL_IMPORT_PATH : ${importPath true pkgs}
          '';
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
            cp -r ${folder "jd-meta-system"} t && chmod -R u+w t && cd t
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

      # A read-only command over a JD system's or composition's checked export
      metaApi =
        pkgs: src: file:
        pkgs.writeShellApplication {
          name = "meta-api";
          runtimeInputs = [ pkgs.jq ];
          text = ''
            json=${export pkgs src file}
            prog="${folder "meta-api"}/meta-api.jq"
            usage() { echo "usage: meta-api export | systems | list | lookup ADDRESS" >&2; exit 2; }
            case "''${1:-}" in
              export) jq . "$json" ;;
              systems) jq --arg cmd systems --arg arg "" -f "$prog" "$json" ;;
              list) jq -r --arg cmd list --arg arg "" -f "$prog" "$json" ;;
              lookup) [ "$#" -eq 2 ] || usage; jq --arg cmd lookup --arg arg "$2" -f "$prog" "$json" ;;
              *) usage ;;
            esac
          '';
        };
      shell = shellWith false;
      xdExport = exportWith true;
      xdShell = shellWith true;

      generatedFiles = [
        "README.md"
        "${dir.schema}/REFERENCE.md"
        "${dir.checks}/systems.json"
        ".github/workflows/ci.yml"
        "${dir.jd-system}/system.ncl"
        "${dir.jd-meta-system}/system.ncl"
      ];

      generated =
        pkgs:
        pkgs.runCommand "generated"
          {
            nativeBuildInputs = [ pkgs.nickel ];
            NICKEL_IMPORT_PATH = importPath false pkgs;
          }
          ''
            mkdir -p $out/.github/workflows "$out/${dir.schema}" "$out/${dir.checks}" \
              "$out/${dir.jd-system}" "$out/${dir.jd-meta-system}"
            cd ${self}
            nickel export "${dir.readme}/readme.ncl" --format text > $out/README.md
            nickel doc "${dir.schema}/schema.ncl" --stdout > "$out/${dir.schema}/REFERENCE.md"
            nickel export "${dir.checks}/systems.ncl" > "$out/${dir.checks}/systems.json"
            echo '# Generated from ci.ncl. Do not edit.' > $out/.github/workflows/ci.yml
            nickel export "${dir.checks}/ci.ncl" --format yaml >> $out/.github/workflows/ci.yml
            echo '# Your system. Replace the made-up values with yours.' > "$out/${dir.jd-system}/system.ncl"
            sed -e '/^#/d' -e 's|import "lib.ncl"|import "x00/lib.ncl"|' "${dir.example}/example.ncl" >> "$out/${dir.jd-system}/system.ncl"
            cp "$out/${dir.jd-system}/system.ncl" "$out/${dir.jd-meta-system}/system.ncl"
          '';
    in
    {
      # For your own instance: x00.lib.export pkgs ./. "system.ncl"
      lib = {
        tracking = import (./. + "/${dir.tracking}/tracking.nix");
        api = metaApi;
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
          path = folder "xd-system";
          description = "One system using a custom xD address pattern";
        };
        xd-meta-system = {
          path = folder "xd-meta-system";
          description = "Compose JD and custom xD systems";
        };
        system = {
          path = folder "jd-system";
          description = "One Johnny.Decimal system";
        };
        meta-system = {
          path = folder "jd-meta-system";
          description = "Compose systems with distinct codes";
        };
      };

      packages = forAll (pkgs: {
        default = export pkgs self "${dir.jdex}/system.ncl";
        example = export pkgs self "${dir.example}/example.ncl";
        generated = generated pkgs;
        leak-scan = leakScan pkgs;
        meta-api = metaApi pkgs self "${dir.jdex}/system.ncl";
      });

      apps = forAll (pkgs: {
        meta-api = {
          type = "app";
          meta.description = "Look up X00's own addresses, read-only";
          program = "${metaApi pkgs self "${dir.jdex}/system.ncl"}/bin/meta-api";
        };
        generate = {
          type = "app";
          meta.description = "Rewrite the generated files from their Nickel sources";
          program = "${pkgs.writeShellScript "generate" (
            nixpkgs.lib.concatMapStrings (f: ''
              install -D -m644 "${generated pkgs}/${f}" "./${f}"
            '') generatedFiles
          )}";
        };
      });

      checks = forAll (pkgs: {
        trackingDisabled = assert self.lib.tracking { enabled = false; } == {}; pkgs.runCommand "tracking-disabled" {} "touch $out";
        system = export pkgs self "${dir.jdex}/system.ncl";
        example = export pkgs self "${dir.example}/example.ncl";
        instance = export pkgs "${self}/${dir.jd-system}" "system.ncl";
        composition = export pkgs "${self}/${dir.jd-meta-system}" "meta-system.ncl";
        custom = xdExport pkgs "${self}/${dir.xd-system}" "system.ncl";
        mixed = xdExport pkgs "${self}/${dir.xd-meta-system}" "meta-system.ncl";
        leak-scan = leakScan pkgs;
        leak-scan-template = leakScanTemplate pkgs;
        api =
          pkgs.runCommand "meta-api"
            {
              nativeBuildInputs = [
                (metaApi pkgs "${self}/${dir.jd-meta-system}" "meta-system.ncl")
                pkgs.jq
              ];
            }
            ''
              bash "${self}/${dir.checks}/api.sh"
              touch "$out"
            '';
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
              bash "${dir.checks}/addresses.sh"
              # The check must refuse a file that no ID claims
              cp -r ${self} "$TMPDIR/t" && chmod -R u+w "$TMPDIR/t" && touch "$TMPDIR/t/stray"
              (cd "$TMPDIR/t" && bash "${dir.checks}/addresses.sh" 2>&1 || true) | grep -qx "addresses: no ID claims: stray"
              # and a path claimed outside its ID's folder
              rm "$TMPDIR/t/stray"
              sed -i 's|01.13 example"\]|01.12 lib/custom.ncl"]|' "$TMPDIR/t/${dir.jdex}/system.ncl"
              (cd "$TMPDIR/t" && bash "${dir.checks}/addresses.sh" 2>&1 || true) | grep -q "claims a path outside its folder"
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
              bash "${dir.checks}/contracts.sh"
              touch "$out"
            '';
        generated = pkgs.runCommand "generated-is-current" { } (
          nixpkgs.lib.concatMapStrings (f: ''
            diff -u "${self}/${f}" "${generated pkgs}/${f}"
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
