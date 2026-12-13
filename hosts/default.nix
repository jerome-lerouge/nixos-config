# Module flake-parts : déclare les machines du parc.
# `inputs` est fourni par flake-parts (mkFlake { inherit inputs; }).
{ inputs, ... }:
{
  # `flake.*` = sorties qui ne dépendent pas de l'architecture
  # (contrairement à `perSystem`). Le système est fixé dans chaque machine.
  flake.nixosConfigurations.nixosmac = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";

    # Rend les inputs de la flake accessibles aux modules NixOS (argument `inputs`),
    # par ex. pour importer nixos-hardware depuis hosts/nixosmac/default.nix.
    specialArgs = { inherit inputs; };

    modules = [
      # Machine : spécificités et liste de ses modules
      ./nixosmac

      # Surcharges pour la VM de test (sans effet sur le système réel)
      ../profiles/vm.nix

      # home-manager comme module NixOS : appliqué par `nixos-rebuild switch`
      inputs.home-manager.nixosModules.home-manager
      {
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.backupFileExtension = "backup";

        home-manager.users.jerome = {
          imports = [
            ../home.nix
            inputs.nvf.homeModules.default
          ];
        };
      }
    ];
  };
}
