{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.godtamnix.programs.graphical.browsers.ladybird;
in {
  options.godtamnix.programs.graphical.browsers.ladybird = {
    enable = lib.mkEnableOption "Ladybird";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [pkgs.ladybird];
  };
}
