{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkIf;

  cfg = config.godtamnix.programs.terminal.ai.herdr;
in {
  options.godtamnix.programs.terminal.ai.herdr = {
    enable = lib.mkEnableOption "herdr-core, the terminal backend for coding agents (provides `hc`)";
    app.enable = lib.mkEnableOption "the Herdr desktop app";
  };

  config = mkIf cfg.enable {
    # herdr-core on PATH gives the `hc` CLI and lets other machines' Herdr
    # apps find a core here over ssh. The app wraps the same core for itself.
    home.packages =
      [pkgs.herdr-core]
      ++ lib.optional cfg.app.enable pkgs.herdr-app;
  };
}
