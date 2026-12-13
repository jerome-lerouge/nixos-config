# Socle Home Manager : identité de l'utilisateur et version de référence.
{
  home.username = "jerome";
  home.homeDirectory = "/home/jerome";

  # Version de Home Manager de la PREMIÈRE installation : ne pas modifier lors des
  # mises à jour (fixe des choix de format de données persistantes).
  home.stateVersion = "24.11";

  # Home Manager se gère lui-même
  programs.home-manager.enable = true;
}
