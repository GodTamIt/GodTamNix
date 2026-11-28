{
  config,
  lib,
  ...
}: let
  inherit (lib) mkIf;

  cfg = config.godtamnix.services.ssh-agent;
in {
  options.godtamnix.services.ssh-agent = {
    enable = lib.mkEnableOption "the OpenSSH agent in place of gnome-keyring's gcr agent";
  };

  config = mkIf cfg.enable {
    # gcr's agent unlocks keys through a GUI prompt, which fails for sessions
    # without a reachable desktop (e.g. herdr-core terminals used remotely).
    # The OpenSSH agent takes keys via `ssh-add` or AddKeysToAgent from any tty.
    services.gnome.gcr-ssh-agent.enable = false;

    programs.ssh.startAgent = true;
  };
}
