# Module flake-parts : déclare les machines du parc.
# `inputs` est fourni par flake-parts (mkFlake { inherit inputs; }).
{ inputs, ... }:
{
  # `flake.*` = sorties qui ne dépendent pas de l'architecture
  # (contrairement à `perSystem`). Le système est fixé dans chaque machine.
  flake.nixosConfigurations.nixosmac = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";

    # Rend les inputs de la flake accessibles aux modules NixOS (argument `inputs`),
    # par ex. pour importer nixos-hardware ou home-manager depuis les modules.
    specialArgs = { inherit inputs; };

    modules = [
      # Machine : spécificités et liste de ses modules (système et Home Manager)
      ./nixosmac

      # Surcharges pour la VM de test (sans effet sur le système réel)
      ../profiles/vm.nix
    ];
  };
}
