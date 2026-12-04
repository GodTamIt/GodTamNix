{
  config,
  lib,
  ...
}: let
  inherit (lib) mkIf;

  cfg = config.godtamnix.nix;
in {
  imports = [(lib.getFile "modules/common/nix/default.nix")];

  options.godtamnix.nix = {
    enable = lib.mkEnableOption "Nix settings";
  };

  config = mkIf cfg.enable {
    # On macOS we install Nix via the Determinate Systems installer, which
    # owns /etc/nix/nix.conf, the launchd daemon, and the _nixbld users.
    # nix-darwin must NOT try to manage any of that — otherwise activation
    # tries to delete the nixbld users/group and refuses ("would break nix").
    #
    # Settings normally configured here (nix.gc, nix.settings.substituters,
    # etc.) need to live in Determinate's config instead:
    #   /etc/nix/nix.custom.conf      (substituters, experimental-features, …)
    #   ~/.config/nix/nix.conf        (per-user overrides)
    nix.enable = false;

    # Determinate's /etc/nix/nix.conf `!include`s nix.custom.conf, which is the
    # sanctioned place for system-wide settings. Without these, llm-agents
    # packages (codex, herdr, agent-browser, ...) build from source on macOS.
    environment.etc."nix/nix.custom.conf" = {
      # Installer-generated stub, so nix-darwin may take ownership of it.
      knownSha256Hashes = ["3bd68ef979a42070a44f8d82c205cfd8e8cca425d91253ec2c10a88179bb34aa"];
      text = ''
        extra-substituters = https://cache.numtide.com
        extra-trusted-public-keys = niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=
      '';
    };
  };
}
