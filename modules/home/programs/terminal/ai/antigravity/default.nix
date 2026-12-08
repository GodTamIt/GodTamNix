{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkIf mkOption types;

  cfg = config.godtamnix.programs.terminal.ai.antigravity;
in {
  options.godtamnix.programs.terminal.ai.antigravity = {
    enable = lib.mkEnableOption "Antigravity CLI (`agy`), Google's terminal coding agent";

    rules = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = ''
        Global rules, deployed to ~/.gemini/config/AGENTS.md. See
        https://antigravity.google/docs/rules
      '';
    };
  };

  config = mkIf cfg.enable {
    home = {
      packages = [pkgs.antigravity-cli];

      file.".gemini/config/AGENTS.md" = mkIf (cfg.rules != null) {
        source = cfg.rules;
      };
    };
  };
}
