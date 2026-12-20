# Runbook — Réinstallation de nixosmac avec disko

- **Machine** : MacBook Pro 12,1 (2015), Intel, sans puce T2.
- **Effet** : ⚠️ **efface entièrement le disque interne** (macOS compris), puis installe NixOS sur LUKS + LVM + btrfs (`hosts/nixosmac/disko.nix`).
- **Statut** : rédigé, pas encore exécuté. Les points marqués **« À vérifier »** doivent être contrôlés avant le jour J.
- **Règle** : chaque commande est relue et validée avant d'être lancée. Rien n'est lancé « en bloc ».

## Prérequis (tous cochés avant de commencer)

- [ ] **Sauvegarde terminée et relue** depuis une autre machine : [runbook de sauvegarde](sauvegarde-avant-reinstallation.md), check-list complète.
- [ ] **Branche à jour sur GitHub** : tous les commits poussés (`git status -sb` sans `ahead`).
- [ ] **`just vm-disko` validé** sur la dernière version de la configuration.
- [ ] **Phrase de passe LUKS choisie** et notée dans le gestionnaire de mots de passe. Elle sera demandée **à chaque démarrage**, en disposition **française** (l'initrd systemd applique `console.keyMap = "fr"`). Elle doit donc être tapée **en français aussi lors du formatage** : passer l'installeur en français à l'étape 2, avant disko.
- [ ] **Clé USB** d'au moins 4 Go, dont le contenu peut être effacé.
- [ ] **Accès réseau pour l'installeur** : Wi-Fi (à vérifier, voir étape 2) ou, plus sûr, **partage de connexion USB d'un téléphone**.
- [ ] Mac **sur secteur**. Prévoir environ 2 heures.
- [ ] Ce runbook consultable sur un **autre appareil** (téléphone), ou dans le navigateur de l'installeur graphique.

## Étape 1 — Préparer la clé USB (depuis le Mac actuel ou une autre machine)

1. Télécharger l'**ISO graphique** de NixOS (GNOME) depuis <https://nixos.org/download/>, ainsi que son fichier de somme de contrôle `.sha256`. L'ISO graphique facilite le Wi-Fi (interface graphique) et permet de lire ce runbook dans un navigateur. Sa version importe peu : le système installé utilise le nixpkgs verrouillé par `flake.lock`.
2. Vérifier l'intégrité :
   ```sh
   sha256sum -c nixos-*.iso.sha256
   ```
3. Écrire l'ISO sur la clé. **Identifier la clé avec certitude** (`lsblk` avant et après branchement), puis le plus simple est GNOME Disks (« Restaurer l'image disque »). En ligne de commande, ⚠️ destructif pour la clé :
   ```sh
   sudo dd if=nixos-*.iso of=/dev/sdX bs=4M status=progress conv=fsync
   ```

## Étape 2 — Démarrer l'installeur et se connecter au réseau

1. Mac éteint, clé branchée : allumer en maintenant **⌥ (Option)**, choisir **« EFI Boot »**.
2. Dans la session de l'installeur : réseau.
   - **À vérifier** : le Wi-Fi Broadcom de ce Mac (pilote `brcmfmac`) fonctionne-t-il dans l'installeur ? Si non, utiliser le **partage de connexion USB** d'un téléphone : il apparaît comme une interface filaire, sans configuration.
3. **Clavier en français** (indispensable pour la phrase LUKS de l'étape 5) : Paramètres GNOME de l'installeur → Clavier → ajouter « Français (Macintosh) » et le placer en premier. En console texte : `sudo loadkeys fr`. Vérifier en tapant `azertyuiop` dans un terminal.
4. Ouvrir un terminal, puis :
   ```sh
   export NIX_CONFIG="experimental-features = nix-command flakes"
   ping -c 2 github.com
   ```
   - `NIX_CONFIG` active les flakes pour cette session.

## Étape 3 — Récupérer le dépôt

Le dépôt est public : clonage en HTTPS, sans clé SSH (elle n'est pas encore restaurée).

```sh
nix shell nixpkgs#git                      # git pour cette session, si absent de l'installeur
git clone https://github.com/jerome-lerouge/nixos-config.git ~/nixos-config
cd ~/nixos-config
git switch iter-001-macbook                # ou main, si l'itération est déjà fusionnée
```

## Étape 4 — Vérifier le disque cible (lecture seule)

```sh
lsblk -o NAME,SIZE,TYPE,MODEL,TRAN
```

- Le disque interne doit être **`nvme0n1`**, environ **1,9 To**, transport `nvme`.
- La clé USB apparaît en `sdX` (transport `usb`).
- **Si `nvme0n1` n'est pas le disque interne attendu : s'arrêter.** `hosts/nixosmac/disko.nix` vise `/dev/nvme0n1`.

## Étape 5 — Partitionner avec disko (⚠️ IRRÉVERSIBLE : efface le disque interne)

```sh
sudo nix run --inputs-from . disko -- --mode destroy,format,mount --flake .#nixosmac-disko
```

- `--inputs-from .` : utilise **la version de disko verrouillée par le dépôt**, celle testée en VM.
- `destroy,format,mount` : efface le disque, crée les partitions (ESP, LUKS → LVM → swap + btrfs), puis monte le tout sous `/mnt`.
- disko **demande la phrase LUKS deux fois**. C'est la vraie phrase, celle qui sera demandée à chaque démarrage. **Vérifier que le clavier est en français** (étape 2) avant de la taper.
- **À vérifier** avant le jour J : la syntaxe exacte (`--flake` accepté par la version verrouillée, demande de confirmation avant destruction) avec `nix run --inputs-from . disko -- --help`.

Contrôle :

```sh
lsblk                                  # nvme0n1p1 (2G) + nvme0n1p2 → cryptroot → pool-swap / pool-root
findmnt -R /mnt                        # /mnt, /mnt/boot, /mnt/home, /mnt/nix
swapon --show                          # swap de 20G
```

## Étape 6 — Régénérer la détection matérielle depuis l'installeur

L'installeur voit le matériel réel : c'est lui qui fait foi (`CLAUDE.md`, fichiers générés).

```sh
nixos-generate-config --no-filesystems --root /mnt --show-hardware-config \
  > hosts/nixosmac/hardware-configuration-disko.nix
git diff hosts/nixosmac/hardware-configuration-disko.nix   # relire les différences
nix run nixpkgs#nixfmt -- hosts/nixosmac/hardware-configuration-disko.nix
git add hosts/nixosmac/hardware-configuration-disko.nix    # une flake ne voit que les fichiers suivis
```

- `--no-filesystems` : les partitions sont décrites par disko.
- Les différences attendues sont des modules du noyau (ex. `usb_storage`, parce que l'installeur démarre sur USB).

## Étape 7 — Installer

```sh
sudo nixos-install --flake .#nixosmac-disko --no-root-passwd
```

- `--no-root-passwd` : pas de mot de passe root (compte root verrouillé) ; l'administration passe par `sudo` depuis `jerome`, membre du groupe `wheel`.
- L'installation télécharge les paquets depuis le cache : plusieurs dizaines de minutes.

**Mot de passe de `jerome`** : il n'est pas dans la configuration (`users.mutableUsers`), il faut le définir maintenant, **sinon impossible de se connecter** :

```sh
sudo nixos-enter --root /mnt -c 'passwd jerome'
```

**Copier le dépôt** dans le futur répertoire personnel, avec la modification de l'étape 6 :

```sh
sudo cp -a ~/nixos-config /mnt/home/jerome/.nixos-config
sudo chown -R 1000:100 /mnt/home/jerome/.nixos-config    # jerome:users
```

- **À vérifier** : l'UID de `jerome` (1000) et le GID de `users` (100) dans `/mnt/etc/passwd`, avant le `chown`.

## Étape 8 — Premier démarrage

```sh
sudo reboot        # retirer la clé USB à l'extinction
```

- Saisir la **phrase LUKS**, en disposition française (appliquée dans l'initrd par `systemd-vconsole-setup`).
- **Si la phrase est refusée** alors qu'elle est correcte, c'est probablement un décalage de disposition : la retaper comme sur un clavier QWERTY. Si elle est acceptée ainsi, corriger ensuite avec `sudo cryptsetup luksChangeKey /dev/nvme0n1p2`, dans la bonne disposition.
- Se connecter en `jerome`.

## Étape 9 — ⚠️ Bascule de la configuration, AVANT tout `just switch`

Après la réinstallation, la sortie `nixosmac` décrit encore l'**ancien** disque. `just switch` la choisit par défaut (nom d'hôte) : l'activer rendrait la machine **non démarrable**. Faire immédiatement la bascule :

1. `hosts/default.nix` : `nixosmac` reprend la définition de `nixosmac-disko` ; supprimer la sortie `nixosmac-disko`.
2. `git rm hosts/nixosmac/hardware-configuration.nix`, puis `git mv hosts/nixosmac/hardware-configuration-disko.nix hosts/nixosmac/hardware-configuration.nix`.
3. `justfile` : la recette `vm-disko` vise désormais `{{host}}` (et non `{{host}}-disko`).
4. `CLAUDE.md`, README : retirer les mentions des deux sorties.
5. Vérifier : `just build`, puis **comparer avec le système en marche** : le chemin doit être identique (`readlink -f /run/current-system` et `readlink -f result`).
6. Commit, puis seulement ensuite `just switch` redevient sûr.

## Étape 10 — Restauration et vérifications

1. **Données** : restaurer depuis la sauvegarde (`~/.ssh`, `~/.gnupg`, documents…). Profils réseau : copier dans `/etc/NetworkManager/system-connections/` (propriétaire root, droits `600`), puis `sudo systemctl restart NetworkManager`.
2. **Clé SSH** : `ssh -T git@github.com`, puis `git push` du commit de bascule.
3. **Hibernation** (impossible à tester en VM) :
   ```sh
   systemctl hibernate
   ```
   Au redémarrage : phrase LUKS, puis la session doit reprendre là où elle était. Vérifier que le **Wi-Fi** fonctionne après la reprise (contournement `brcmfmac` de nixos-hardware).
4. **Mise en veille** simple (fermer le capot) et reprise.
5. **`just diff`** : aucun changement attendu.

## En cas de problème

- **Avant l'étape 5** : rien n'est perdu, redémarrer sur le disque interne.
- **Après l'étape 5** : le disque est effacé. Recommencer à l'étape 3 (la configuration est sur GitHub), puis restaurer les données depuis la sauvegarde.
- **Le système installé ne démarre pas** : redémarrer sur la clé, déverrouiller et monter le disque pour inspecter :
  ```sh
  sudo cryptsetup open /dev/nvme0n1p2 cryptroot
  sudo vgchange -ay pool
  sudo mount -o subvol=/root /dev/pool/root /mnt
  ```
- **Mauvaise génération après un `switch`** : choisir la génération précédente dans le menu de démarrage (systemd-boot).
