{
  config,
  lib,
  ...
}: let
  inherit (lib) mkIf;

  cfg = config.godtamnix.services.ssh-key-policy;
in {
  options.godtamnix.services.ssh-key-policy.enable = lib.mkEnableOption "the restricted OpenSSH user-key algorithm policy";

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = lib.versionAtLeast config.services.openssh.package.version "10.6";
        message = "godtamnix.services.ssh-key-policy requires OpenSSH 10.6 or newer to avoid the experimental ML-DSA wire format.";
      }
    ];

    services.openssh.settings.PubkeyAcceptedAlgorithms = "ssh-mldsa44-ed25519,ecdsa-sha2-nistp384,ecdsa-sha2-nistp521";
  };
}
