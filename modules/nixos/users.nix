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
    shell = pkgs.fish;
    # Temporaire : fish n'est pas encore activé au niveau système
    # (prévu dans modules/nixos/fish.nix, commit suivant).
    ignoreShellProgramCheck = true;
  };
}
