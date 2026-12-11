# Shared Umbriel session setup. Hosts pass their own TOML (outputs, workspaces,
# autostart apps, workspace rules) and get back the merged config plus the
# helpers the session needs.
{
  lib,
  pkgs,
}: hostConfig: let
  base = fromTOML (builtins.readFile ./umbriel.toml);
  host = fromTOML (builtins.readFile hostConfig);

  # Lists concatenate instead of the host replacing the base.
  merged =
    lib.recursiveUpdate base host
    // {
      general = base.general // (host.general or {}) // {autostart = base.general.autostart ++ (host.general.autostart or []);};
      window_rule = base.window_rule ++ (host.window_rule or []);
    };

  screenshot = pkgs.writeShellApplication {
    name = "umbriel-screenshot";
    runtimeInputs = with pkgs; [coreutils grim jq slurp umbriel wl-clipboard];
    text = builtins.readFile ./umbriel-screenshot.sh;
  };
in {
  packages =
    [screenshot]
    ++ (with pkgs; [bemoji clipman hypridle wofi wofi-pass]);

  configFiles = {
    "umbriel/config.toml".source = (pkgs.formats.toml {}).generate "umbriel-config.toml" merged;
    "umbriel/hypridle.conf".text = ''
      general {
        lock_cmd = pidof hyprlock || hyprlock
        before_sleep_cmd = pidof hyprlock || hyprlock
        after_sleep_cmd = umbriel msg dpms-on
      }

      listener {
        timeout = 300
        on-timeout = pidof hyprlock || hyprlock
      }

      listener {
        timeout = 600
        on-timeout = umbriel msg dpms-off
        on-resume = umbriel msg dpms-on
      }
    '';
  };

  hyprlock = {
    enable = true;

    settings = {
      background = {
        monitor = "";
        color = "rgb(1e1e2e)";
      };

      input-field = {
        monitor = "";
        size = "250, 50";
        halign = "center";
        valign = "center";
        outline_thickness = 3;
        outer_color = "rgb(cba6f7)";
        inner_color = "rgb(313244)";
        font_color = "rgb(cdd6f4)";
        fade_on_empty = false;
      };
    };
  };
}
