# Surcharges propres à la VM disko (`just vm-disko`), qui démarre sur un disque
# virtuel partitionné par disko (LUKS + LVM + btrfs).
#
# Importé seulement par les sorties qui utilisent disko : l'option
# `virtualisation.vmVariantWithDisko` n'existe qu'avec le module disko.
# Phrase LUKS de la VM : « disko » (factice, imposée par disko pour ses images).
{ lib, ... }:
{
  virtualisation.vmVariantWithDisko = {
    virtualisation = {
      memorySize = 4096; # Mio
      cores = 2;

      # La VM disko régénère ses montages à partir de la SEULE description disko et
      # ignore `fileSystems."/home".neededForBoot` défini dans hosts/<machine>/disko.nix.
      # Sans cette répétition, /home n'est pas monté dans l'initrd et le répertoire
      # personnel est créé sous le /home du sous-volume racine, puis masqué.
      # (Même mécanisme que l'exemple `vmVariantWithDisko` de la documentation disko.)
      fileSystems."/home".neededForBoot = true;
    };

    # Mot de passe FACTICE, VM uniquement (voir profiles/vm.nix).
    users.users.jerome.initialPassword = "vm";

    # Contrôle des ventilateurs du MacBook (nixos-hardware) : sans matériel Apple
    # dans la VM, le service échoue et masque les vraies erreurs.
    services.mbpfan.enable = lib.mkForce false;
  };
}
