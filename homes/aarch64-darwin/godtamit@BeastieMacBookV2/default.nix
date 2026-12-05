{
  lib,
  pkgs,
  ...
}: let
  inherit (lib.godtamnix) enabled;
in {
  imports = [
    ../../users/godtamit
  ];

  godtamnix = {
    suites = {
      development = {
        enable = true;
        awsEnable = true;
        digitaloceanEnable = true;
        dockerEnable = true;
        kubernetesEnable = true;
        nixEnable = true;
        rustEnable = true;
        sqlEnable = true;
        aiEnable = true;
      };

      multimedia = enabled;
      office = enabled;
    };

    theme = {
      catppuccin = enabled;
      stylix = enabled;
    };

    programs = {
      graphical = {
        browsers = {
          brave = {
            enable = true;
          };

          ladybird = enabled;
        };
      };
    };
  };

  programs = {
    kitty.font.size = lib.mkForce 11;

    # Apple's /usr/bin/ssh reads key passphrases from the login keychain
    # (stored once via `ssh-add --apple-use-keychain`), so ssh never prompts
    # after a reboot. Merges with the shared `Host *` block (AddKeysToAgent).
    # IgnoreUnknown keeps nixpkgs' OpenSSH, which lacks UseKeychain, from
    # rejecting this config when it ends up on PATH (e.g. in dev shells).
    ssh.settings."*" = {
      IgnoreUnknown = "UseKeychain";
      UseKeychain = "yes";
    };
  };

  # Load keychain-stored identities into the launchd ssh-agent at login, so
  # agent-only clients (git via libgit2, herdr's coding agents, Zed) have
  # keys before any interactive `ssh` has run.
  launchd.agents.ssh-add-keychain = {
    enable = true;
    config = {
      ProgramArguments = ["/usr/bin/ssh-add" "--apple-load-keychain"];
      RunAtLoad = true;
    };
  };

  home = {
    packages = with pkgs; [
      aldente
      antigravity-ide
      bitwarden-desktop
      google-chrome
    ];

    sessionVariables = {
      BROWSER = "open";
    };
  };

  home.stateVersion = "25.11";
}
