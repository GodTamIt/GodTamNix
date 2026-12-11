{
  lib,
  pkgs,
  config,
  ...
}: let
  inherit (lib.godtamnix) enabled;

  herdr = config.godtamnix.programs.terminal.ai.herdr;

  umbrielScreenshot = pkgs.writeShellApplication {
    name = "umbriel-screenshot";
    runtimeInputs = with pkgs; [coreutils grim jq slurp umbriel wl-clipboard];
    text = builtins.readFile ./umbriel-screenshot.sh;
  };
in {
  imports = [
    ../../users/godtamit
  ];

  godtamnix = {
    # This gets the basic nix options setup.
    nix = enabled;

    suites = {
      development = {
        enable = true;
        awsEnable = true;
        digitaloceanEnable = true;
        dockerEnable = true;
        kubernetesEnable = true;
        nixEnable = true;
        rustEnable = true;
        sqlEnable = true;
        aiEnable = true;
      };

      gaming = enabled;
      multimedia = enabled;
      office = enabled;

      video = {
        enable = true;
        kdenliveEnable = true;
        obsEnable = true;
      };
    };

    theme = {
      catppuccin = enabled;
      gtk = {
        enable = true;
        usePortal = true;
      };
      qt = enabled;
      stylix = enabled;
    };

    programs = {
      graphical = {
        bars = {
          serpantinum = {
            enable = true;
            # Serpantinum only keys by connector name, so these follow the NVIDIA 620
            # numbering (left = DP-2, right = DP-3) and need updating if it changes again.
            wallpapers = {
              DP-2 = "${pkgs.godtamnix.wallpapers}/share/wallpapers/cyberpunk-mclaren-0.png";
              DP-3 = "${pkgs.godtamnix.wallpapers}/share/wallpapers/cyberpunk-mclaren-1.png";
            };
            settings = {
              wallpaperDir = "${pkgs.godtamnix.wallpapers}/share/wallpapers";
              bar = {
                position = "top";
                style = "solid";
                workspaceCount = 5;
                autohide = false;
                hideEmptyWorkspaces = false;
                batStyle = "button";
                timeStyle = "classic";
                timeShowDate = false;
                time.format = "ddd, MMM d HH:mm:ss";
                sysmonStats = ["cpu" "ram"];
                modules = {
                  left = ["workspaces" "timedate" "weather"];
                  center = ["focus"];
                  right = ["media" "wifi" "bt" "vol" "sysmon" "left" "bat"];
                };
              };
              theme = {
                fontFamily = "Noto Sans";
                elementOpacity = 85;
                activePreset = "Mocha";
                matugen = false;
                colors = {
                  base = "#11111b";
                  mantle = "#181825";
                  surface0 = "#1e1e2e";
                  text = "#cdd6f4";
                  subtext1 = "#bac2de";
                  blue = "#b4befe";
                };
              };
              general = {
                weatherUnit = "imperial";
                location = {
                  city = "Jersey City";
                  timezone = "America/New_York";
                  latitude = 40.7178;
                  longitude = -74.0431;
                };
                performance = false;
                quickactions = true;
              };
              dock.enabled = false;
              idle = {
                enabled = false;
                lockOnSleep = false;
              };
              notifications.dnd = false;
            };
          };
        };

        browsers = {
          brave = {
            enable = true;
            commandLineArgs = [
              # Note:
              #   * https://github.com/chromium/chromium/blob/main/docs/gpu/vaapi.md#vaapi-on-linux
              #   * https://canonical.github.io/inbrowser-encode-test/
              "--enable-features=UseOzonePlatform,VaapiOnNvidiaGPUs,AcceleratedVideoEncoder"
              "--ozone-platform=wayland"

              # TODO(https://issues.chromium.org/issues/476172415): Remove once fixed
              "--disable-features=WaylandWpColorManagerV1"
            ];
          };

          google-chrome = enabled;
          ladybird = enabled;
        };

        desktop = {
          wayland = enabled;
          # hyprland = enabled;
          niri = enabled;
        };

        launchers = {
          vicinae = enabled;
        };
      };
    };
  };

  programs = {
    direnv = {
      config = {
        whitelist = {
          prefix = [
            "${config.home.homeDirectory}/src/assist"
          ];
        };
      };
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

    wlogout = {
      enable = true;

      layout = [
        {
          label = "lock";
          action = "hyprlock";
          text = "Lock";
          keybind = "l";
        }
        # {
        #   label = "hibernate";
        #   action = "systemctl hibernate";
        #   text = "Hibernate";
        #   keybind = "h";
        # }
        {
          label = "logout";
          action = "loginctl terminate-user $USER";
          text = "Logout";
          keybind = "e";
        }
        {
          label = "shutdown";
          action = "systemctl poweroff";
          text = "Shutdown";
          keybind = "s";
        }
        {
          label = "suspend";
          action = "systemctl suspend";
          text = "Suspend";
          keybind = "u";
        }
        {
          label = "reboot";
          action = "systemctl reboot";
          text = "Reboot";
          keybind = "r";
        }
      ];
    };
  };

  services = {
    udiskie = {
      enable = true;
      automount = true;
    };
  };

  home = {
    packages = with pkgs; [
      audacity
      bemoji
      clipman
      hypridle
      # CUDA-enabled build (Cycles GPU rendering + OptiX), cached on cache.nixos-cuda.org
      pkgsCuda.blender
      onlyoffice-desktopeditors
      thunar
      umbrielScreenshot
      wofi
      wofi-pass
      zoom-us
    ];

    sessionVariables = {
      BROWSER = "firefox";
    };
  };

  xdg = {
    portal = {
      enable = true;
      extraPortals = with pkgs; [
        xdg-desktop-portal-gtk
        xdg-desktop-portal-gnome
        xdg-desktop-portal-umbriel
      ];
      config.common.default = "*";
      config.umbriel.default = ["umbriel" "gtk"];
    };

    mimeApps = {
      enable = true;

      defaultApplications = {
        "text/html" = "firefox.desktop";
        "x-scheme-handler/http" = "firefox.desktop";
        "x-scheme-handler/https" = "firefox.desktop";
        "x-scheme-handler/about" = "firefox.desktop";
        "x-scheme-handler/unknown" = "firefox.desktop";
        "application/xhtml+xml" = "firefox.desktop";
        "application/x-extension-htm" = "firefox.desktop";
        "application/x-extension-html" = "firefox.desktop";
        "application/x-extension-shtml" = "firefox.desktop";
        "application/x-extension-xhtml" = "firefox.desktop";
        "application/x-extension-xht" = "firefox.desktop";
      };
    };

    configFile =
      {
        # Herdr's default macros rewrite these chords before apps can see them.
        "herdr-app/keys.json" = lib.mkIf (herdr.enable && herdr.app.enable) {
          # Herdr seeds its own keys.json on first run, which blocks activation.
          force = true;
          source = pkgs.runCommand "herdr-app-keys.json" {nativeBuildInputs = [pkgs.jq];} ''
            jq '.terminal += {"ctrl-backspace": "terminal", "ctrl-left": "terminal", "ctrl-right": "terminal"}' \
              "${pkgs.herdr-app.src}/defaults/keys.json" > "$out"
          '';
        };
        "umbriel/config.toml".source = ./umbriel.toml;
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
      }
      # niri host-specific config (outputs, workspace pinning, mouse, autostart).
      # The generic config.kdl in the shared user config pulls this in via
      # `include "host.kdl"`. Gated so it only deploys when niri is enabled here.
      // lib.optionalAttrs config.godtamnix.programs.graphical.desktop.niri.enable {
        "niri/host.kdl".source = ./niri-host.kdl;
      };
  };

  wayland.windowManager.hyprland = {
    settings = {
      device = [
        {
          name = "keyboard";
          kb_layout = "us";
        }
        {
          name = "mouse";
          sensitivity = -0.5;
        }
      ];
      exec-once = [
        "[workspace 4 silent] ferdium"
        "[workspace 4 silent] signal-desktop"
        "[workspace 6 silent] ytmdesktop"
        "[workspace 5 silent] firefox"
        "[workspace 2 silent] antigravity-ide"
      ];
      monitorv2 = [
        {
          output = "desc:LG Electronics 27GN950 207NTQDFW364";
          mode = "3840x2160@144";
          position = "0x0";
          scale = 1.33;
          bitdepth = 10;
          cm = "hdr";
          supports_hdr = 1;
          supports_wide_color = true;
          sdr_max_luminance = 250;
          max_luminance = 600;
          vrr = 1;
        }
        {
          output = "desc:LG Electronics 27GN950 207NTZNFW341";
          mode = "3840x2160@144";
          position = "auto";
          scale = 1.33;
          bitdepth = 10;
          cm = "hdr";
          supports_hdr = 1;
          supports_wide_color = true;
          sdr_max_luminance = 250;
          max_luminance = 600;
          vrr = 1;
        }
      ];

      workspace = [
        "1, monitor:desc:LG Electronics 27GN950 207NTQDFW364, persistent:true, default:true"
        "2, monitor:desc:LG Electronics 27GN950 207NTQDFW364, persistent:true"
        "3, monitor:desc:LG Electronics 27GN950 207NTQDFW364, persistent:true"
        "4, monitor:desc:LG Electronics 27GN950 207NTQDFW364, persistent:true"
        "5, monitor:desc:LG Electronics 27GN950 207NTZNFW341, persistent:true"
        "6, monitor:desc:LG Electronics 27GN950 207NTZNFW341, persistent:true"
        "7, monitor:desc:LG Electronics 27GN950 207NTZNFW341, persistent:true"
        "8, monitor:desc:LG Electronics 27GN950 207NTZNFW341, persistent:true"
      ];
    };
  };

  home.stateVersion = "25.11";
}
