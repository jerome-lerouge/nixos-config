# Surcharges propres à la VM de test (`just vm`).
#
# Tout ce qui est sous `virtualisation.vmVariant` ne s'applique QU'À la VM
# produite par `nixos-rebuild build-vm` / `system.build.vm`, jamais au système
# réel : `just diff` ne doit montrer aucun changement quand on modifie ce fichier.
#
# Limites : la VM valide la logique de la configuration, pas le matériel
# (Wi-Fi, GPU, capteurs… ne sont pas émulés).
{
  virtualisation.vmVariant = {
    virtualisation = {
      memorySize = 4096; # Mio : GNOME a besoin de plusieurs Go
      cores = 2;
    };

    # Le mot de passe réel est défini hors config (passwd) : sans ceci, impossible
    # de se connecter dans la VM. Mot de passe FACTICE, VM uniquement (visible
    # dans le Nix store, ne jamais réutiliser ce mécanisme pour un vrai mot de passe).
    users.users.jerome.initialPassword = "vm";
  };
}
