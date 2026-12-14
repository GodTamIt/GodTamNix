{
  lib,
  pkgs,
  config,
  ...
}: let
  inherit (lib.godtamnix) enabled;

  herdr = config.godtamnix.programs.terminal.ai.herdr;

  umbriel = import ../../users/godtamit/umbriel.nix {inherit lib pkgs;} ./umbriel-host.toml;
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

    inherit (umbriel) hyprlock;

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
    packages =
      umbriel.packages
      ++ (with pkgs; [
        audacity
        # CUDA-enabled build (Cycles GPU rendering + OptiX), cached on cache.nixos-cuda.org
        pkgsCuda.blender
        onlyoffice-desktopeditors
        thunar
        zoom-us
      ]);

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
        # Leave terminal editing shortcuts to apps like Pi.
        "herdr-app/keys.json" = lib.mkIf (herdr.enable && herdr.app.enable) {
          # Herdr seeds its own keys.json on first run, which blocks activation.
          force = true;
          source = pkgs.runCommand "herdr-app-keys.json" {nativeBuildInputs = [pkgs.jq];} ''
            jq '
              del(.global["alt-up", "alt-down"])
              | .global += {"alt-shift-up": "agent.prev", "alt-shift-down": "agent.next"}
              | .terminal += {"ctrl-backspace": "terminal", "ctrl-left": "terminal", "ctrl-right": "terminal"}
            ' "${pkgs.herdr-app.src}/defaults/keys.json" > "$out"
          '';
        };
      }
      // umbriel.configFiles
      # niri host-specific config (outputs, workspace pinning, mouse, autostart).
      # The generic config.kdl in the shared user config pulls this in via
      # `include "host.kdl"`. Gated so it only deploys when niri is enabled here.
      // lib.optionalAttrs config.godtamnix.programs.graphical.desktop.niri.enable {
        "niri/host.kdl".source = ./niri-host.kdl;
      };
  };

  home.stateVersion = "25.11";
}
