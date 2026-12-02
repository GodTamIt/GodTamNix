{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkIf;

  cfg = config.godtamnix.suites.office;
in {
  options.godtamnix.suites.office = {
    enable = lib.mkEnableOption "common office and document (word processing, spreadsheets, PDF) configuration";
  };

  config = mkIf cfg.enable {
    home.packages = with pkgs; [
      pdfcraft
    ];
  };
}
