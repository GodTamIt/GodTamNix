_: {
  perSystem = {
    pkgs,
    lib,
    ...
  }: let
    inputGroups = {
      core = {
        description = "Core Nix ecosystem";
        inputs = [
          "nixpkgs"
          "nixpkgs-unstable"
          "nixpkgs-master"
          "flake-parts"
          "llm-agents"
        ];
      };

      edge = {
        description = "bleeding edge and fast updating";
        inputs = [
          "nixpkgs-master"
          "nixpkgs-unstable"
          "claude-code-nix"
          "codex-cli-nix"
          "llm-agents"
          "noflex"
          "pi-nix"
          "rust-overlay"
        ];
      };

      system = {
        description = "system management";
        inputs = [
          "disko"
          "home-manager"
          "lanzaboote"
          "nix-darwin"
          "sops-nix"
        ];
      };

      apps = {
        description = "applications & packages";
        inputs = [
          "catppuccin"
          "llm-agents"
          "nix-index-database"
          "nixarr"
          "noflex"
          "paneru"
          "rust-overlay"
          "serpantinum"
          "stylix"
        ];
      };
    };

    mkUpdateApp = name: {
      description,
      inputs,
    }: {
      type = "app";
      meta.description = "Update ${description} inputs";
      program = lib.getExe (
        pkgs.writeShellApplication {
          name = "update-${name}";
          meta = {
            mainProgram = "update-${name}";
            description = "Update ${description} inputs";
          };
          text = ''
            set -euo pipefail

            echo "🔄 Updating ${description} inputs..."
            nix flake update ${lib.concatStringsSep " " inputs}

            echo "✅ ${description} inputs updated successfully!"
          '';
        }
      );
    };

    groupApps =
      lib.mapAttrs' (
        name: value: lib.nameValuePair "update-${name}" (mkUpdateApp name value)
      )
      inputGroups;
  in {
    apps =
      groupApps
      // {
        update-all = {
          type = "app";
          meta.description = "Update all flake inputs";
          program = lib.getExe (
            pkgs.writeShellApplication {
              name = "update-all";
              meta = {
                mainProgram = "update-all";
                description = "Update all flake inputs";
              };
              text = ''
                set -euo pipefail

                echo "🔄 Updating main flake lock..."
                nix flake update

                echo "🔄 Updating dev flake lock..."
                cd flake/dev && nix flake update

                echo "✅ All flake locks updated successfully!"
              '';
            }
          );
        };

        update-plugins = let
          pythonWithRich = pkgs.python3.withPackages (ps: with ps; [rich]);
        in {
          type = "app";
          meta.description = "Update plugin definitions/locks";
          program = lib.getExe (
            pkgs.writeShellApplication {
              name = "update-plugins";
              runtimeInputs = [
                pkgs.git
                pythonWithRich
              ];
              text = ''
                ${pythonWithRich}/bin/python3 ${./apps/scripts/update_plugins.py}
              '';
            }
          );
        };
      };
  };
}
