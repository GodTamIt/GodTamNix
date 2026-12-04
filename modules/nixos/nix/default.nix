{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkIf;
  inherit (lib.godtamnix) enabled;

  cfg = config.godtamnix.nix;
in {
  imports = [(lib.getFile "modules/common/nix/default.nix")];

  options.godtamnix.nix = {
    enable = lib.mkEnableOption "Nix settings";
  };

  config = mkIf cfg.enable {
    documentation = {
      man.cache = enabled;

      nixos = {
        enable = true;

        options = {
          warningsAreErrors = true;
          splitBuild = true;
        };
      };
    };

    # On all NixOS installs, provide basic debugging tools.
    environment.systemPackages = with pkgs; [
      # System utilities
      libva-utils
      usbutils
      pciutils

      # Filesystem Utilities
      btrfs-list
      dosfstools
      e2fsprogs
      exfatprogs

      # Basic development tools
      python3
    ];

    # NixOS config options
    # Check corresponding shared imported module
    nix = {
      # make builds run with low priority so my system stays responsive
      daemonCPUSchedPolicy = "batch";
      daemonIOSchedClass = "idle";
      daemonIOSchedPriority = 7;

      gc = {
        automatic = true;
        dates = "03:00";
        options = "--delete-older-than 30d";
      };

      optimise = {
        automatic = true;
        dates = ["04:00"];
      };

      settings = {
        auto-allocate-uids = true;
        # bail early on missing cache hits
        connect-timeout = 5;
        download-buffer-size = 268435456; # 256 MiB
        experimental-features = ["nix-command flakes cgroups auto-allocate-uids"];
        keep-going = true;
        use-cgroups = true;

        substituters = [
          "https://anyrun.cachix.org"
          "https://hyprland.cachix.org"
          "https://nix-gaming.cachix.org"
          "https://nixpkgs-wayland.cachix.org"
          "https://noflex.cachix.org"
          "https://cache.lantian.pub/lantian"
          "https://cache.nixos-cuda.org"
          "https://cache.nixos.org"
          "https://cache.numtide.com"
        ];
        trusted-public-keys = [
          "anyrun.cachix.org-1:pqBobmOjI7nKlsUMV25u9QHa9btJK65/C8vnO3p346s="
          "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
          "nix-gaming.cachix.org-1:nbjlureqMbRAxR1gJ/f3hxemL9svXaZF/Ees8vCUUs4="
          "nixpkgs-wayland.cachix.org-1:3lwxaILxMRkVhehr5StQprHdEo4IrE8sRho9R9HOLYA="
          "noflex.cachix.org-1:6mZzsTkmdPXIMbs8welUwvOi0PHg3s2lPgY6TChrmFU="
          "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
          "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
          "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
          "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        ];
      };
    };

    programs = {
      # Enable nix-ld to allow non-Nix binaries to run.
      nix-ld = {
        enable = true;
      };
    };
  };
}
