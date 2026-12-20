# Machine nixosmac : MacBook Pro 12,1 (début 2015), Intel, sans puce T2.
#
# Ce fichier ne contient que ce qui est propre à cette machine
# et la liste explicite des modules qu'elle utilise.
{ inputs, ... }:
{
  # La description du matériel et du disque n'est PAS importée ici : elle dépend
  # de la sortie (disque actuel ou futur disque disko), voir hosts/default.nix.
  imports = [
    # Profil communautaire du modèle (gouverneur CPU, contournement Wi-Fi au réveil…)
    # https://github.com/NixOS/nixos-hardware/tree/master/apple/macbook-pro/12-1
    inputs.nixos-hardware.nixosModules.apple-macbook-pro-12-1

    # Modules système de cette machine
    ../../modules/nixos/base.nix
    ../../modules/nixos/users.nix
    ../../modules/nixos/fish.nix
    ../../modules/nixos/gnome.nix
    ../../modules/nixos/audio.nix
    ../../modules/nixos/gaming.nix
    ../../modules/nixos/home-manager.nix

    # Modules Home Manager de cette machine
    ./home.nix
  ];

  networking.hostName = "nixosmac";

  # Version de NixOS de la PREMIÈRE installation de cette machine : ne pas modifier
  # lors des mises à jour (elle fixe des choix de format de données persistantes).
  system.stateVersion = "24.11";
}
