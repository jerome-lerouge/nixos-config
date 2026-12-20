# Réglages GNOME de l'utilisateur (dconf) : clavier, raccourcis et applications favorites.
{ lib, ... }:
let
  inherit (lib.hm.gvariant) mkTuple;
in
{
  dconf.settings = {
    # Disposition du clavier de la session (distincte de celle du système,
    # services.xserver.xkb) : sans elle, un compte neuf retombe sur l'US.
    "org/gnome/desktop/input-sources" = {
      sources = [
        (mkTuple [
          "xkb"
          "fr+mac" # AZERTY variante Mac (disposition active par défaut)
        ])
        (mkTuple [
          "xkb"
          "fr" # AZERTY standard
        ])
      ];
      xkb-options = [
        "terminate:ctrl_alt_bksp" # Ctrl+Alt+Retour arrière : tue la session graphique
        "lv3:ralt_switch" # Alt droite : caractères spéciaux
      ];
    };

    "org/gnome/desktop/wm/keybindings" = {
      switch-to-workspace-1 = [ "<Super>1" ];
      switch-to-workspace-2 = [ "<Super>2" ];
      switch-to-workspace-3 = [ "<Super>3" ];
      switch-to-workspace-4 = [ "<Super>4" ];
      switch-to-workspace-left = [ "<Super>J" ];
      switch-to-workspace-right = [ "<Super>K" ];
      close = [ "<Super>Q" ];
      toggle-fullscreen = [ "<super>F" ];
    };
    "org/gnome/shell" = {
      favorite-apps = [
        "ghostty.desktop"
        "firefox.desktop"
      ];
    };
    "org/gnome/settings-daemon/plugins/media-keys" = {
      custom-keybindings = [
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/"
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom2/"
      ];
      search = [ "<super>S" ];
    };
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
      name = "Ghostty";
      command = "ghostty";
      binding = "<Super>Return";
    };
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1" = {
      name = "Firefox";
      command = "firefox";
      binding = "<Super>B";
    };
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom2" = {
      name = "File Browser";
      command = "nautilus";
      binding = "<Super>E";
    };
  };
}
