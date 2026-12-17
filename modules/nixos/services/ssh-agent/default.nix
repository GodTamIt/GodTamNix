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

    # herdr-core scrubs SSH_AUTH_SOCK from the terminals it spawns, but they
    # inherit __NIXOS_SET_ENVIRONMENT_DONE, so startAgent's own fallback in
    # set-environment never runs there. Keep a live (e.g. forwarded) socket.
    environment.shellInit = ''
      if [ ! -S "$SSH_AUTH_SOCK" ] && [ -n "$XDG_RUNTIME_DIR" ]; then
        export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent"
      fi
    '';
    programs.fish.shellInit = ''
      if not test -S "$SSH_AUTH_SOCK"; and set -q XDG_RUNTIME_DIR
        set -gx SSH_AUTH_SOCK $XDG_RUNTIME_DIR/ssh-agent
      end
    '';
  };
}
