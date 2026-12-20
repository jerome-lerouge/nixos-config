{
  description = "Swarm PCs — parc de postes NixOS";

  inputs = {
    # NixOS official package source, unstable
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    # flake-parts : applique le système de modules de NixOS au flake.nix lui-même
    # (voir docs/adr/0001-architecture-flake-parts.md)
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    # disko : partitionnement déclaratif des disques (installation des machines)
    # Branche principale et non `/latest` : la dernière version publiée (v1.13.0) ne
    # construit pas vmWithDisko avec le nixpkgs actuel (issue disko #1298, corrigée par
    # la PR #1301 du 2026-10-20). Revenir à `/latest` dès qu'une version plus récente existe.
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # git-hooks.nix : hooks pre-commit (nixfmt, statix, deadnix) déclarés en Nix
    git-hooks-nix = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Home Manager, used for managing user configuration
    # Documentation for unstable https://nix-community.github.io/home-manager/index.xhtml#sec-flakes-nixos-module
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # NVF for Neovim
    nvf = {
      url = "github:notashelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      # Architectures pour lesquelles perSystem (devShell, checks, formatter) est décliné
      systems = [ "x86_64-linux" ];

      # Imports explicites : chaque fichier est un module flake-parts
      imports = [
        ./hosts # déclare flake.nixosConfigurations.*
        ./parts/devshell.nix # devShells.<système>.default (nix develop)
        inputs.git-hooks-nix.flakeModule # fournit les options perSystem.pre-commit.*
        ./parts/git-hooks.nix # active nixfmt, statix, deadnix
      ];
    };
}
