{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkIf;
  inherit (lib.godtamnix) enabled;

  cfg = config.godtamnix.suites.gaming;
in {
  options.godtamnix.suites.gaming = {
    enable = lib.mkEnableOption "common system-wide gaming configuration";
  };

  config = mkIf cfg.enable {
    programs = {
      steam = {
        enable = true;

        protontricks = enabled;
        gamescopeSession = enabled;

        # MangoHud is opt-in per process tree, so that it only draws on games
        # rather than on every Vulkan app. Users opt in through the
        # home-manager mangohud module's `enableForGames`.
        package = pkgs.steam.override {
          extraProfile = ''
            if [ "''${GODTAMNIX_MANGOHUD_GAMES:-}" = 1 ]; then
              export MANGOHUD=1 MANGOHUD_DLSYM=1
            fi
          '';
        };
        extraPackages = [pkgs.mangohud];

        extraCompatPackages = with pkgs; [
          proton-ge-bin
        ];
      };
    };
  };
}
