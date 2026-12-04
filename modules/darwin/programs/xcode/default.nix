{
  config,
  lib,
  ...
}: let
  inherit (lib) mkIf;

  cfg = config.godtamnix.programs.xcode;
  homebrewCfg = config.godtamnix.tools.homebrew;

  developerDir = "/Applications/Xcode.app/Contents/Developer";
  xcodebuild = "${developerDir}/usr/bin/xcodebuild";
in {
  options.godtamnix.programs.xcode = {
    enable = lib.mkEnableOption "Xcode (Mac App Store via mas — requires App Store sign-in)";
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = homebrewCfg.enable && homebrewCfg.masEnable;
        message = "godtamnix.programs.xcode requires godtamnix.tools.homebrew.{enable,masEnable} = true.";
      }
    ];

    godtamnix.tools.homebrew.masApps.Xcode = 497799835;

    # Post-install setup that `mas` doesn't do. Runs as root after the
    # `homebrew` activation step, so Xcode is present by the time this runs
    # (unless the App Store download failed, hence the guard). Each step
    # checks its own state first, so steady-state switches are silent no-ops.
    system.activationScripts.postActivation.text = ''
      if [ -x "${xcodebuild}" ]; then
        if [ "$(/usr/bin/xcode-select -p 2>/dev/null)" != "${developerDir}" ]; then
          echo "xcode: selecting ${developerDir}"
          /usr/bin/xcode-select -s "${developerDir}"
        fi

        if ! "${xcodebuild}" -license check >/dev/null 2>&1; then
          echo "xcode: accepting license"
          "${xcodebuild}" -license accept
        fi

        if ! "${xcodebuild}" -checkFirstLaunchStatus >/dev/null 2>&1; then
          echo "xcode: installing first-launch components"
          "${xcodebuild}" -runFirstLaunch
        fi
      fi
    '';
  };
}
