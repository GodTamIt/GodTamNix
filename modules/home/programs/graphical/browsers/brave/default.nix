{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.godtamnix.programs.graphical.browsers.brave;
in {
  options.godtamnix.programs.graphical.browsers.brave = {
    enable = lib.mkEnableOption "Brave Browser";

    commandLineArgs = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      description = "List of command line arguments to pass to Brave";
      default = [
        "--enable-features=UseOzonePlatform"
        "--ozone-platform=wayland"
      ];
    };

    dictionaries = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      description = "List of dictionaries to install";
      # Chromium on macOS uses the native system spellchecker, so hunspell
      # dictionaries are useless there. Linking them into Brave's
      # `~/Library/Application Support` is also blocked by macOS's app data
      # protection, which aborts Home Manager activation.
      default = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
        pkgs.hunspellDictsChromium.en_US
      ];
    };
  };

  config = lib.mkIf cfg.enable {
    programs.chromium = {
      enable = true;
      package = pkgs.brave;

      inherit (cfg) commandLineArgs dictionaries;
    };
  };
}
