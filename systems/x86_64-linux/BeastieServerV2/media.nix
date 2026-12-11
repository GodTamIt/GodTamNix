{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  inherit (config.nixarr) stateDir;

  plexDir = "/mnt/array/@media/Plex";

  # Transmission + OpenVPN stays a manually managed rootless podman container
  # (the VPN region changes too often to rebuild for). It publishes its RPC on
  # :9091 and sees this directory as /data. Keep it on the same mount as
  # plexDir, or imports fall back from hardlinks to full copies.
  torrentDir = "/mnt/array/@media/docker/data";

  flaresolverrUrl = "http://127.0.0.1:${toString config.services.flaresolverr.port}/";

  # Sonarr/Radarr default categories (tv-sonarr, radarr) become subfolders of
  # the container's /data/completed.
  transmissionClient = {
    name = "Transmission";
    implementation = "Transmission";
    fields = {
      host = "localhost";
      port = 9091;
      useSsl = false;
      username.secret = config.sops.secrets.transmission_rpc_username.path;
      password.secret = config.sops.secrets.transmission_rpc_password.path;
    };
  };

  # --- Quality ----------------------------------------------------------
  # 4K first, falling back to 1080p and upgrading once 4K shows up. Within a
  # resolution, Bluray and WEB share a group so custom formats decide the
  # order: favourite AV1 groups > AV1 > HEVC, with a Bluray bonus and small
  # HDR bonuses (HDR10+ > DV > HDR10) that never outweigh codec. Remux and
  # BR-DISK qualities are left out entirely to keep sizes down.
  profileName = "4K AV1/HEVC";

  qualityProfile = {
    name = profileName;
    reset_unmatched_scores.enabled = true;
    upgrade = {
      allowed = true;
      until_quality = "2160p";
      until_score = 10000;
    };
    min_format_score = 0;
    quality_sort = "top";
    qualities = [
      {
        name = "2160p";
        qualities = ["Bluray-2160p" "WEBDL-2160p" "WEBRip-2160p"];
      }
      {
        name = "1080p";
        qualities = ["Bluray-1080p" "WEBDL-1080p" "WEBRip-1080p"];
      }
    ];
  };

  # Scores keyed by TRaSH trash_id; `null` keeps the guide's default.
  customFormatScores = {
    radarr = {
      "godtamnix-preferred-groups" = 3000;
      "cae4ca30163749b891686f95532519bd" = 2000; # AV1 (guide: -10000)
      "9170d55c319f4fe40da8711ba9d8050d" = 1000; # x265
      "godtamnix-bluray" = 300;
      "493b6d1dbec3c3364c59d7607f7e3405" = 50; # HDR (any HDR10/HDR10+/DV w/ fallback)
      "caa37d0df9c348912df1fb1d88f9273a" = 30; # HDR10+ Boost
      "b337d6812e06c200ec9a2d3cfa9d20a7" = 20; # DV Boost
      "923b6abef9b17f937fab56cfcf89e1f1" = null; # DV (w/o HDR fallback)
      "ed38b889b31be83fda192888e2286d83" = null; # BR-DISK
      "90a6f9a284dff5103f6346090e6280c8" = null; # LQ
      "e204b80c87be9497a8a6eaff48f72905" = null; # LQ (Release Title)
      "bfd8eb01832d646a0a89c4deb46f8564" = null; # Upscaled
      "b8cd450cbfa689c0259a01d9e29ba3d6" = null; # 3D
      "0a3f082873eb454bde444150b70253cc" = null; # Extras
      "e7718d7a3ce595f289bfee26adc178f5" = null; # Repack/Proper
      "ae43b294509409a6a13919dedd4764c4" = null; # Repack2
      "5caaaa1c08c1742aa4342d8c4cc463f2" = null; # Repack3
    };
    sonarr = {
      "godtamnix-preferred-groups" = 3000;
      "15a05bc7c1a36e2b57fd628f8977e2fc" = 2000; # AV1 (guide: -10000)
      "c9eafd50846d299b862ca9bb6ea91950" = 1000; # x265
      "godtamnix-bluray" = 300;
      "505d871304820ba7106b693be6fe4a9e" = 50; # HDR (any HDR10/HDR10+/DV w/ fallback)
      "0c4b99df9206d2cfac3c05ab897dd62a" = 30; # HDR10+ Boost
      "7c3a61a9c6cb04f52f1544be6d44a026" = 20; # DV Boost
      "9b27ab6498ec0f31a3353992e19434ca" = null; # DV (w/o HDR fallback)
      "85c61753df5da1fb2aab6f2a47426b09" = null; # BR-DISK
      "9c11cd3f07101cdba90a2d81cf0e56b4" = null; # LQ
      "e2315f990da2e2cbfc9fa5b7a6fcfe48" = null; # LQ (Release Title)
      "23297a736ca77c0fc8e70f8edd7ee56c" = null; # Upscaled
      "fbcb31d8dabd2a319072b84fc0b7249c" = null; # Extras
      "ec8fa7296b64e8cd390a1600981f3923" = null; # Repack/Proper
      "eb3d5cc0a2be0db205fb823640db6a3c" = null; # Repack2
      "44e7c4de10ae50265753082e5dc76047" = null; # Repack3
    };
  };

  customFormats = service:
    lib.mapAttrsToList (id: score: {
      trash_ids = [id];
      assign_scores_to = [({name = profileName;} // lib.optionalAttrs (score != null) {inherit score;})];
    })
    customFormatScores.${service};

  # Custom formats TRaSH doesn't ship, served to Recyclarr as a local
  # resource provider. The source enum differs: Bluray is 9 in Radarr, 6 in
  # Sonarr.
  localCustomFormats = service:
    pkgs.linkFarm "recyclarr-${service}-custom-formats" {
      "preferred-groups.json" = pkgs.writers.writeJSON "preferred-groups.json" {
        trash_id = "godtamnix-preferred-groups";
        name = "Preferred AV1 Groups";
        includeCustomFormatWhenRenaming = false;
        specifications = [
          {
            name = "BluBit, Rosy, Dust";
            implementation = "ReleaseGroupSpecification";
            negate = false;
            required = false;
            fields.value = "^(BluBit|Rosy|Dust)$";
          }
        ];
      };
      "bluray.json" = pkgs.writers.writeJSON "bluray.json" {
        trash_id = "godtamnix-bluray";
        name = "Bluray";
        includeCustomFormatWhenRenaming = false;
        specifications = [
          {
            name = "Bluray";
            implementation = "SourceSpecification";
            negate = false;
            required = true;
            fields.value =
              {
                radarr = 9;
                sonarr = 6;
              }.${
                service
              };
          }
        ];
      };
    };

  recyclarrSettings = (pkgs.formats.yaml {}).generate "recyclarr-settings.yml" {
    resource_providers = map (service: {
      name = "godtamnix-${service}";
      type = "custom-formats";
      inherit service;
      path = "${localCustomFormats service}";
    }) ["radarr" "sonarr"];
  };

  # --- Settings nixarr doesn't sync -------------------------------------
  # nixarr syncs download clients, indexers and app links, but not root
  # folders, remote path mappings, naming, or Prowlarr indexer proxies.
  mkApiConfigService = service: apiVersion: script: {
    description = "Configure ${service} settings not covered by nixarr";
    after = ["${service}-api.service"];
    requires = ["${service}-api.service"];
    wantedBy = ["${service}.service"];
    path = [pkgs.curl pkgs.jq];
    environment = {
      URL = "http://127.0.0.1:${toString config.nixarr.${service}.port}/api/${apiVersion}";
      API_KEY_FILE = "${stateDir}/secrets/${service}.api-key";
    };
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      DynamicUser = true;
      SupplementaryGroups = ["${service}-api"];
    };
    script = ''
      # Read the key through a process substitution so it never shows up in argv.
      api() {
        curl -fsS -H @<(printf 'X-Api-Key: %s\n' "$(<"$API_KEY_FILE")") \
          -H 'Content-Type: application/json' "$@"
      }

      ensure_root_folder() {
        api "$URL/rootfolder" | jq -e --arg p "$1" 'any(.[]; (.path | rtrimstr("/")) == $p)' >/dev/null ||
          jq -n --arg p "$1" '{path: $p}' | api -X POST "$URL/rootfolder" -d @-
      }

      ensure_remote_path_mapping() {
        api "$URL/remotepathmapping" | jq -e --arg h "$1" --arg r "$2" 'any(.[]; .host == $h and .remotePath == $r)' >/dev/null ||
          jq -n --arg h "$1" --arg r "$2" --arg l "$3" '{host: $h, remotePath: $r, localPath: $l}' |
          api -X POST "$URL/remotepathmapping" -d @-
      }

      set_naming() {
        naming=$(api "$URL/config/naming" | jq --argjson o "$1" '. + $o')
        api -X PUT "$URL/config/naming/$(jq .id <<<"$naming")" -d "$naming" >/dev/null
      }

      ${script}
    '';
  };
in {
  imports = [inputs.nixarr.nixosModules.default];

  nixarr = {
    enable = true;
    stateDir = "/var/lib/nixarr";
    # nixarr takes ownership of mediaDir (root:media 2775) and creates
    # library/ subfolders in it. /mnt/array/@media belongs to godtamit and
    # already has its own layout, so park this elsewhere; root folders below
    # point the arrs at the existing Plex library.
    mediaDir = "/var/lib/nixarr-media";

    sonarr = {
      enable = true;
      openFirewall = true;
      settings-sync.downloadClients = [transmissionClient];
    };

    radarr = {
      enable = true;
      openFirewall = true;
      settings-sync.downloadClients = [transmissionClient];
    };

    prowlarr = {
      enable = true;
      openFirewall = true;
      settings-sync = {
        enable-nixarr-apps = true;
        tags = ["flaresolverr"];
        # sort_name is Prowlarr's normalized definition name; list them with
        # `sudo nixarr show-prowlarr-schemas indexer | jq '.[].sort_name'`.
        indexers = [
          {
            sort_name = "1337x";
            tags = ["flaresolverr"];
          }
          {
            sort_name = "eztv";
            tags = ["flaresolverr"];
          }
          {
            sort_name = "uindex";
            tags = ["flaresolverr"];
          }
          {sort_name = "limetorrents";}
          {sort_name = "nyaa si";}
        ];
      };
    };

    recyclarr = {
      enable = true;
      configuration = {
        radarr.movies = {
          base_url = "http://127.0.0.1:${toString config.nixarr.radarr.port}";
          api_key = "!env_var RADARR_API_KEY";
          quality_definition.type = "movie";
          delete_old_custom_formats = true;
          quality_profiles = [qualityProfile];
          custom_formats = customFormats "radarr";
        };
        sonarr.series = {
          base_url = "http://127.0.0.1:${toString config.nixarr.sonarr.port}";
          api_key = "!env_var SONARR_API_KEY";
          quality_definition.type = "series";
          delete_old_custom_formats = true;
          quality_profiles = [qualityProfile];
          custom_formats = customFormats "sonarr";
        };
      };
    };
  };

  # nixarr pins media to GID 169; this host's media group predates it.
  users.groups.media.gid = lib.mkForce 985;

  # Required for nixarr to sync Sonarr/Radarr into Prowlarr over the API.
  services = {
    sonarr.settings.auth.required = "DisabledForLocalAddresses";
    radarr.settings.auth.required = "DisabledForLocalAddresses";
    prowlarr.settings.auth.required = "DisabledForLocalAddresses";

    # 1337x, EZTV and uindex sit behind Cloudflare.
    flaresolverr.enable = true;
  };

  sops.secrets = {
    transmission_rpc_username = {
      group = "media";
      mode = "0440";
    };
    transmission_rpc_password = {
      group = "media";
      mode = "0440";
    };
  };

  systemd = {
    services = {
      sonarr-extra-config = mkApiConfigService "sonarr" "v3" ''
        ensure_root_folder '${plexDir}/TV'
        ensure_root_folder '${plexDir}/Anime'
        ensure_remote_path_mapping localhost /data/ '${torrentDir}/'
        set_naming '${builtins.toJSON {
          renameEpisodes = true;
          standardEpisodeFormat = "{Series Title} - s{season:00}e{episode:00} - {Episode Title}";
          seriesFolderFormat = "{Series TitleYear}";
          seasonFolderFormat = "Season {season:00}";
        }}'
      '';

      radarr-extra-config = mkApiConfigService "radarr" "v3" ''
        ensure_root_folder '${plexDir}/Movies'
        ensure_remote_path_mapping localhost /data/ '${torrentDir}/'
        set_naming '${builtins.toJSON {
          renameMovies = true;
          standardMovieFormat = "{Movie CleanTitle} ({Release Year}) - {Quality Title} {MediaInfo VideoCodec} {MediaInfo VideoDynamicRangeType}";
          movieFolderFormat = "{Movie CleanTitle} ({Release Year})";
        }}'
      '';

      # Prowlarr tests indexers when adding them, so the Cloudflare-fronted
      # ones need this proxy before nixarr syncs them.
      prowlarr-flaresolverr = lib.mkMerge [
        (mkApiConfigService "prowlarr" "v1" ''
          tag=$(api "$URL/tag" | jq -e '.[] | select(.label == "flaresolverr") | .id') ||
            tag=$(jq -n '{label: "flaresolverr"}' | api -X POST "$URL/tag" -d @- | jq .id)

          api "$URL/indexerproxy" | jq -e 'any(.[]; .implementation == "FlareSolverr")' >/dev/null ||
            api "$URL/indexerproxy/schema" |
            jq --argjson tag "$tag" --arg host '${flaresolverrUrl}' '
              .[] | select(.implementation == "FlareSolverr")
              | .name = "FlareSolverr" | .tags = [$tag]
              | (.fields[] | select(.name == "host")).value = $host' |
            api -X POST "$URL/indexerproxy" -d @-
        '')
        {
          after = ["flaresolverr.service"];
          requires = ["flaresolverr.service"];
          before = ["prowlarr-sync-config.service"];
          wantedBy = ["prowlarr-sync-config.service"];
        }
      ];
    };

    tmpfiles.rules = [
      "L+ ${config.nixarr.recyclarr.stateDir}/settings.yml - - - - ${recyclarrSettings}"
    ];
  };
}
