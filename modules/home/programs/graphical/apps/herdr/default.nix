{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkIf;

  cfg = config.godtamnix.programs.graphical.apps.herdr;
in {
  options.godtamnix.programs.graphical.apps.herdr = {
    enable = lib.mkEnableOption "Herdr desktop app for terminals and coding agents";
  };

  config = mkIf cfg.enable {
    # NOTE: herdr-app wraps herdr-core onto its PATH, so no separate CLI is needed.
    home.packages = [pkgs.herdr-app];
  };
}
