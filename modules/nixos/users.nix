# Comptes utilisateurs.
# Le mot de passe est défini hors configuration (`passwd`) ; la VM de test
# utilise un mot de passe factice (profiles/vm.nix).
{ pkgs, ... }:
{
  users.users.jerome = {
    isNormalUser = true;
    description = "jerome";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    # Shell de connexion : nécessite modules/nixos/fish.nix (vérifié par NixOS).
    shell = pkgs.fish;
  };
}
