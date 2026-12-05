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
        ];
        shell = pkgs.fish;

        # Keep user services (e.g. herdr-core terminals/agents) running after
        # the last login session ends.
        extraOptions.linger = true;

        authorizedKeys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPCb/cyVAr89lBJUzEH2gjiDTP+JZJGECxlwQU9cUEuJ godtamit@BeastieMacBookV2"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINVma8utCSpsAs4XDWYESKGSs+Wc7PKtUspMUPaD36kn godtamit@IceCube"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIELizHggQNC5IjYQfxXhnxIZRXWJ4iC0R/FIj5fbeX4A godtamit@Shaq"
          (lib.removeSuffix "\n" (builtins.readFile ./ssh-keys/godtamit-mldsa44-ed25519.pub))
          (lib.removeSuffix "\n" (builtins.readFile ../BeastieServerV2/ssh-keys/godtamit-mldsa44-ed25519.pub))
          (lib.removeSuffix "\n" (builtins.readFile ../Shaq/ssh-keys/godtamit-mldsa44-ed25519.pub))
        ];
      };

      jlh = {
        fullName = lib.godtamnix.decode "TGFuY2UgSGFzc29u";
        initialPassword = "password";
        isTrusted = true;
        extraGroups = [
          "nix"
          "systemd-journal"
          "docker"
          "podman"
        ];
        shell = pkgs.fish;

        authorizedKeys = [
          (lib.godtamnix.decode
            "c3NoLWVkMjU1MTkgQUFBQUMzTnphQzFsWkRJMU5URTVBQUFBSUg2Q1M5MG1WZXNLL2t0ZlNkcjN3bFJXK1A1QnBRTjVyRmpERWZ5WElWWWwgbGFuY2UuaGFzc29uQGdtYWlsLmNvbQ==")
        ];
      };
    };
  };
}
