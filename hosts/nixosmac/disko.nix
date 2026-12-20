# Partitionnement de nixosmac avec disko : LVM dans LUKS, btrfs, hibernation.
#
#   nvme0n1
#   ├── ESP  2 Go  vfat → /boot          (non chiffrée : nécessaire au démarrage UEFI)
#   └── LUKS « cryptroot »               (phrase demandée au démarrage)
#       └── LVM, groupe « pool »
#           ├── swap  20 Go  → swap + reprise après hibernation (RAM : 16 Go)
#           └── root  reste  btrfs : /, /home, /nix (compression zstd)
#
# ⚠️ Utilisé UNIQUEMENT par la sortie `nixosmac-disko` (VM de test et installation).
# Ne jamais l'ajouter à `nixosmac` tant que le disque réel n'a pas été repartitionné.
#
# La phrase LUKS n'est jamais dans le dépôt : disko la demande au clavier lors du
# formatage (askPassword, par défaut sans passwordFile). Dans la VM de test, disko
# utilise automatiquement la phrase factice « disko ».
{
  # /home est un sous-volume séparé : le monter dès l'initrd (comme / et /nix, que
  # disko marque x-initrd.mount). Sinon le script d'activation, qui crée les
  # répertoires personnels AVANT que systemd monte /home, les crée dans le
  # sous-volume racine, où le montage de /home les masque ensuite.
  fileSystems."/home".neededForBoot = true;

  # Clavier à la demande de la phrase LUKS : l'initrd systemd applique déjà
  # console.keyMap ("fr", modules/nixos/base.nix) via systemd-vconsole-setup.
  # La phrase doit donc être saisie EN FRANÇAIS aussi lors du formatage
  # (installeur passé en français : voir docs/runbooks/reinstallation-nixosmac.md).

  disko.devices = {
    disk.main = {
      type = "disk";
      # Disque interne unique du Mac : nom sans ambiguïté, et contrairement à
      # /dev/disk/by-id/…, il n'expose pas le numéro de série dans le dépôt public.
      device = "/dev/nvme0n1";
      # Taille du disque virtuel de la VM de test uniquement (fichier creux) :
      # sans effet sur le vrai disque.
      imageSize = "32G";
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            size = "2G"; # assez de place pour de nombreuses générations (200 Mo avant)
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [ "umask=0077" ];
            };
          };
          luks = {
            size = "100%";
            content = {
              type = "luks";
              name = "cryptroot";
              settings.allowDiscards = true; # TRIM sur SSD
              content = {
                type = "lvm_pv";
                vg = "pool";
              };
            };
          };
        };
      };
    };

    lvm_vg.pool = {
      type = "lvm_vg";
      lvs = {
        swap = {
          size = "20G";
          content = {
            type = "swap";
            resumeDevice = true; # règle boot.resumeDevice : reprise après hibernation
          };
        };
        root = {
          size = "100%"; # tout l'espace restant (alloué en dernier par disko)
          content = {
            type = "btrfs";
            extraArgs = [ "-f" ];
            subvolumes = {
              "/root" = {
                mountpoint = "/";
                mountOptions = [
                  "compress=zstd"
                  "noatime"
                ];
              };
              "/home" = {
                mountpoint = "/home";
                mountOptions = [
                  "compress=zstd"
                  "noatime"
                ];
              };
              "/nix" = {
                mountpoint = "/nix";
                mountOptions = [
                  "compress=zstd"
                  "noatime"
                ];
              };
            };
          };
        };
      };
    };
  };
}
