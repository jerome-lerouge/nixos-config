# Home Manager intégré comme module NixOS : la configuration utilisateur
# est appliquée par `nixos-rebuild switch`, en même temps que le système.
# Les modules Home Manager de chaque machine sont listés dans hosts/<machine>/home.nix.
{ inputs, ... }:
{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  home-manager = {
    useGlobalPkgs = true; # même nixpkgs (et allowUnfree) que le système
    useUserPackages = true; # paquets utilisateur installés via users.users.<nom>.packages
    backupFileExtension = "backup"; # un fichier existant est renommé, pas écrasé

    # Modules Home Manager tiers disponibles pour tous les utilisateurs
    sharedModules = [ inputs.nvf.homeModules.default ];
  };
}
