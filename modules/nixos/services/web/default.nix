{
  config,
  lib,
  ...
}: let
  inherit (lib) mkIf mkMerge;

  cfg = config.godtamnix.services.web;
  vhostsCfg = cfg.vhosts;

  # Per-vhost server-level directives from DDoS protection. Concatenated
  # onto each vhost's `extraConfig`. Empty when protection is disabled
  # so we don't reference undefined zones.
  ddosServerDirectives = lib.optionalString cfg.ddosProtection ''
    limit_req zone=godtamnix_req burst=200 nodelay;
    limit_conn godtamnix_conn 75;
  '';

  # NoFlex routes a client fetches in bulk: the web bundle (a cold load
  # preloads 100+ JS/CSS chunks at once), artwork, photo thumbnails and map
  # tiles, trickplay, and HLS segments. Each is behind NoFlex's own auth, and
  # NoFlex throttles logins itself. Under HTTP/2, limit_conn counts every
  # concurrent stream, so the shared per-IP limits refuse a single page load.
  noflexBulkPaths = lib.concatStringsSep "|" [
    "_app"
    "images"
    "avatars"
    "title-art"
    "discover/images"
    "attributions"
    "live-tv/channels"
    "artwork-candidates"
    "photos/(?:assets|shared|map)"
    "trickplay"
    "stream"
    "optimized"
  ];
in {
  options.godtamnix.services.web = {
    nginx.enable = lib.mkEnableOption "nginx web server";

    ddosProtection = lib.mkEnableOption ''
      Per-IP request rate and connection limits. Cheap, nginx-native
      brute-force protection. Note: limits apply per client IP, so
      multiple users behind the same NAT will share a single bucket.
    '';

    vhosts = {
      nextcloud = {
        enable = lib.mkEnableOption "Nextcloud reverse-proxy vhost";

        domain = lib.mkOption {
          type = lib.types.str;
          default = "";
          description = ''
            Public hostname for Nextcloud.
            Required when `enable = true`.
          '';
        };

        upstream = lib.mkOption {
          type = lib.types.str;
          default = "http://127.0.0.1:8087";
          description = "Nextcloud backend URL (no trailing slash).";
        };
      };

      noflex = {
        enable = lib.mkEnableOption "NoFlex reverse-proxy vhost";

        domain = lib.mkOption {
          type = lib.types.str;
          default = "";
          description = ''
            Public hostname for NoFlex.
            Required when `enable = true`.
          '';
        };

        upstream = lib.mkOption {
          type = lib.types.str;
          default = "http://127.0.0.1:28793";
          description = "NoFlex backend URL (no trailing slash).";
        };
      };

      immich = {
        enable = lib.mkEnableOption "Immich reverse-proxy vhost";

        domain = lib.mkOption {
          type = lib.types.str;
          default = "";
          description = ''
            Public hostname for Immich.
            Required when `enable = true`.
          '';
        };

        upstream = lib.mkOption {
          type = lib.types.str;
          default = "http://127.0.0.1:2283";
          description = "Immich backend URL (no trailing slash).";
        };
      };
    };
  };

  config = mkIf cfg.nginx.enable (mkMerge [
    # --- Global nginx + firewall --------------------------------------
    {
      networking.firewall.allowedTCPPorts = [80 443];

      services.nginx = {
        enable = true;
        recommendedTlsSettings = true;
        recommendedOptimisation = true;
        recommendedGzipSettings = true;
        recommendedProxySettings = true;

        appendHttpConfig = lib.optionalString cfg.ddosProtection ''
          # limit_req/limit_conn zones — referenced by per-server
          # `limit_req zone=...` / `limit_conn zone=...` directives.
          limit_req_zone   $binary_remote_addr zone=godtamnix_req:10m  rate=10r/s;
          limit_conn_zone  $binary_remote_addr zone=godtamnix_conn:10m;
        '';
      };
    }

    # --- Nextcloud vhost ----------------------------------------------
    (mkIf vhostsCfg.nextcloud.enable {
      services.nginx.virtualHosts.${vhostsCfg.nextcloud.domain} = {
        http2 = true;
        enableACME = true;
        forceSSL = true;

        extraConfig =
          ddosServerDirectives
          + ''

            client_max_body_size 0;
            add_header Strict-Transport-Security "max-age=15768000; includeSubDomains" always;
          '';

        locations = {
          "/" = {
            proxyPass = vhostsCfg.nextcloud.upstream;
            proxyWebsockets = true;
            extraConfig = ''
              proxy_redirect off;
              proxy_set_header Host              $host;
              proxy_set_header X-Real-IP         $remote_addr;
              proxy_set_header X-Forwarded-For   $proxy_add_x_forwarded_for;
              proxy_set_header X-Forwarded-Proto $scheme;
              proxy_read_timeout    1800;
              proxy_connect_timeout 1800;
            '';
          };

          "/.well-known/carddav" = {
            extraConfig = ''
              return 301 $scheme://$host/remote.php/dav;
            '';
          };

          "/.well-known/caldav" = {
            extraConfig = ''
              return 301 $scheme://$host/remote.php/dav;
            '';
          };
        };
      };
    })

    # --- NoFlex vhost -------------------------------------------------
    (mkIf vhostsCfg.noflex.enable {
      services.nginx.virtualHosts.${vhostsCfg.noflex.domain} = {
        http2 = true;
        enableACME = true;
        forceSSL = true;

        # Streaming means large, long-lived responses: don't buffer or cap them.
        # The DDoS limits sit on the locations, not here, so the bulk-asset
        # location below can opt out (nginx has no `limit_req off`).
        extraConfig = ''
          client_max_body_size 0;
          add_header Strict-Transport-Security "max-age=31536000" always;
          add_header X-Content-Type-Options   "nosniff" always;
        '';

        locations = {
          # GraphQL, auth callbacks, plugin APIs, the SPA shell and anything
          # unknown (scanners probing /config, /secrets, ...) stay rate-limited.
          "/" = {
            proxyPass = vhostsCfg.noflex.upstream;
            extraConfig =
              ddosServerDirectives
              + ''
                proxy_buffering off;
                proxy_read_timeout 1h;
              '';
          };

          # See `noflexBulkPaths`.
          "~ ^/(?:${noflexBulkPaths})/" = {
            proxyPass = vhostsCfg.noflex.upstream;
            extraConfig = ''
              proxy_buffering off;
              proxy_read_timeout 1h;
            '';
          };

          # GraphQL subscriptions (watch rooms, live admin gauges).
          "/graphql/ws" = {
            proxyPass = vhostsCfg.noflex.upstream;
            proxyWebsockets = true;
            extraConfig =
              ddosServerDirectives
              + ''
                proxy_read_timeout 1h;
              '';
          };
        };
      };
    })

    # --- Immich vhost -------------------------------------------------
    (mkIf vhostsCfg.immich.enable {
      services.nginx.virtualHosts.${vhostsCfg.immich.domain} = {
        http2 = true;
        enableACME = true;
        forceSSL = true;

        extraConfig =
          ddosServerDirectives
          + ''

            client_max_body_size 50000M;
            add_header Strict-Transport-Security "max-age=31536000; includeSubDomains; preload" always;
            add_header X-Frame-Options            "DENY" always;
            add_header X-Content-Type-Options     "nosniff" always;
            add_header X-XSS-Protection           "1; mode=block" always;
            add_header Referrer-Policy            "origin" always;
          '';

        locations."/" = {
          proxyPass = vhostsCfg.immich.upstream;
          proxyWebsockets = true;
          extraConfig = ''
            proxy_redirect off;
            proxy_set_header Host              $host;
            proxy_set_header X-Real-IP         $remote_addr;
            proxy_set_header X-Forwarded-For   $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
          '';
        };
      };
    })
  ]);
}
