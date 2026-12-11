{
  description = "GodTamNix";

  inputs = {
    # Core Nix ecosystem
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nixpkgs-master.url = "github:NixOS/nixpkgs";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    # System management
    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        rust-overlay.follows = "rust-overlay";
        pre-commit.follows = "";
      };
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    # Applications & packages
    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Sliding/scrollable tiling WM for macOS (Niri/PaperWM-style strips, not
    # BSP like AeroSpace). darwinModules.paneru exposes services.paneru.* and
    # installs a per-user LaunchAgent via launchd.user.agents.paneru.
    paneru = {
      url = "github:karinushka/paneru/v0.5.3";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Self-hosted Rust media server (pre-alpha). nixosModules.default exposes
    # services.noflex.*; the package itself comes from packages.<system>.noflex.
    noflex = {
      url = "github:NoFlexMedia/noflex";
      # nixpkgs, rust-overlay and crane deliberately keep upstream's own pins:
      # following ours changes the server derivation, so it would miss
      # noflex.cachix.org and rebuild from source. nixpkgs-flutter only feeds
      # upstream's Flutter dev shells, so it's safe to dedupe.
      inputs.nixpkgs-flutter.follows = "nixpkgs";
    };
    # Sonarr/Radarr/Prowlarr/Recyclarr with declarative settings sync.
    # nixosModules.default exposes nixarr.*.
    nixarr = {
      url = "github:nix-media-server/nixarr";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };
    serpantinum = {
      url = "github:ilyamiro/serpantinum";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:danth/stylix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
    };
    # Prebuilt codex release binaries, bumped hourly. Faster than llm-agents,
    # which builds codex from Rust source. It only wraps a fetched binary, so
    # following our nixpkgs costs nothing in cache hits.
    claude-code-nix = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    pi-nix = {
      url = "github:sadjow/pi-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    codex-cli-nix = {
      url = "github:sadjow/codex-cli-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake {inherit inputs;} {
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      imports = [
        ./flake
      ];
    };
}
