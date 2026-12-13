# Bureau GNOME (session graphique, clavier, navigateur).
{
  # X11 et GNOME avec le gestionnaire de connexion GDM
  services.xserver.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Clavier de la session graphique
  services.xserver.xkb = {
    layout = "fr";
    variant = "";
  };

  # Implémentation D-Bus classique plutôt que dbus-broker, pour contourner ce problème :
  # https://discourse.nixos.org/t/would-it-be-feasible-to-make-dbus-broker-the-default-dbus-implementation-implemented/41760/20
  services.dbus.implementation = "dbus";

  # Un seul agent SSH : celui d'OpenSSH, géré par Home Manager (modules home).
  # L'agent GNOME (gcr), activé implicitement par GNOME, est désactivé.
  services.gnome.gcr-ssh-agent.enable = false;

  # Navigateur
  programs.firefox.enable = true;
}
