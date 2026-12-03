{
  config,
  lib,
  ...
}: let
  inherit (lib) mkEnableOption mkIf mkOption types;
  cfg = config.godtamnix.system.shared-folder;
in {
  options.godtamnix.system.shared-folder = {
    enable = mkEnableOption "a directory shared read/write between all users";
    path = mkOption {
      type = types.str;
      default = "/srv/shared";
      description = "Location of the shared directory.";
    };
    group = mkOption {
      type = types.str;
      default = "users";
      description = "Group whose members can read and write the shared directory.";
    };
  };

  config = mkIf cfg.enable {
    systemd.tmpfiles.rules = [
      # setgid: everything created inside inherits the group instead of the
      # creator's primary group. No access for users outside the group.
      "d ${cfg.path} 2770 root ${cfg.group} - -"
      # Default ACLs override each user's umask for new entries, so files and
      # directories created here stay group-writable for everyone else.
      "a+ ${cfg.path} - - - - default:group::rwx,default:mask::rwx,default:other::---"
    ];
  };
}
