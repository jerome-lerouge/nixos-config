# Module flake-parts : déclare les machines du parc.
# `inputs` est fourni par flake-parts (mkFlake { inherit inputs; }).
{ inputs, ... }:
let
  # Construit une configuration NixOS à partir d'une liste explicite de modules.
  # Ajoute à chaque machine les réglages de la VM de test (sans effet sur le système réel).
  mkHost =
    modules:
    inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      # Rend les inputs de la flake accessibles aux modules NixOS (argument `inputs`).
      specialArgs = { inherit inputs; };
      modules = modules ++ [ ../profiles/vm.nix ];
    };
in
{
  # `flake.*` = sorties qui ne dépendent pas de l'architecture (contrairement à `perSystem`).
  flake.nixosConfigurations = {
    # MacBook Pro, disque ACTUEL (ext4, sans chiffrement) : utilisé par `just switch`.
    nixosmac = mkHost [
      ./nixosmac
      ./nixosmac/hardware-configuration.nix # généré, avec les partitions actuelles
    ];

    # MacBook Pro, FUTUR disque (disko : LUKS + LVM + btrfs) : VM de test
    # (`just vm-disko`) et réinstallation uniquement. Ne jamais l'activer sur le Mac
    # avant le repartitionnement. Deviendra `nixosmac` après la réinstallation.
    nixosmac-disko = mkHost [
      ./nixosmac
      ./nixosmac/hardware-configuration-disko.nix # généré avec --no-filesystems
      inputs.disko.nixosModules.disko
      ./nixosmac/disko.nix
      ../profiles/vm-disko.nix
    ];
  };
}
