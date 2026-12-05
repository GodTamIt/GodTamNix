{
  pkgs,
  lib,
  ...
}: {
  godtamnix = {
    users = {
      godtamit = {
        fullName = lib.godtamnix.decode "Q2hyaXN0b3BoZXIgVGFt";
        initialPassword = "password";
        isTrusted = true;
        extraGroups = [
          "nix"
          "networkmanager"
          "systemd-journal"
          "lp"
          "tss"
          "power"
          "mpd"
          "docker"
          "podman"
          "media"
          "tor"
        ];
        shell = pkgs.fish;

        # Keep user services (e.g. herdr-core terminals/agents) running after
        # the last login session ends.
        extraOptions.linger = true;

        authorizedKeys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPCb/cyVAr89lBJUzEH2gjiDTP+JZJGECxlwQU9cUEuJ godtamit@BeastieMacBookV2"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINVma8utCSpsAs4XDWYESKGSs+Wc7PKtUspMUPaD36kn godtamit@IceCube"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIELizHggQNC5IjYQfxXhnxIZRXWJ4iC0R/FIj5fbeX4A godtamit@Shaq"
          (lib.removeSuffix "\n" (builtins.readFile ../IceCube/ssh-keys/godtamit-mldsa44-ed25519.pub))
        ];
      };
    };
  };

  users.groups = {
    media = {};
    tor = {};
  };
}
