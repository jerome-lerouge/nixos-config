# Module flake-parts : déclare les machines du parc.
# `inputs` est fourni par flake-parts (mkFlake { inherit inputs; }).
{ inputs, ... }:
{
  # `flake.*` = sorties qui ne dépendent pas de l'architecture
  # (contrairement à `perSystem`). Le système est fixé dans chaque machine.
  flake.nixosConfigurations.nixosmac = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";

    modules = [
      # Configuration existante (sera découpée à l'itération 1)
      ../configuration.nix

      # Surcharges pour la VM de test (sans effet sur le système réel)
      ../profiles/vm.nix

      # MacBook Pro 12,1 (2015) : https://github.com/NixOS/nixos-hardware/blob/master/flake.nix
      inputs.nixos-hardware.nixosModules.apple-macbook-pro-12-1

      # home-manager comme module NixOS : appliqué par `nixos-rebuild switch`
      inputs.home-manager.nixosModules.home-manager
      {
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.backupFileExtension = "backup";

        home-manager.users.jerome = {
          imports = [
            ../home.nix
            inputs.nvf.homeManagerModules.default
          ];
        };
      }
    ];
  };
}
