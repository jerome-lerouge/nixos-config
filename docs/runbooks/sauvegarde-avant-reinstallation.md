# Runbook — Sauvegarde d'un poste avant réinstallation

- **Contexte** : itération 1, réinstallation du MacBook Pro avec disko (effacement complet du disque interne, macOS compris).
- **Statut** : rédigé, pas encore exécuté.
- **Règle** : **disko n'est lancé que si toutes les cases de la check-list finale sont cochées.**

## Principes

1. **Le disque interne n'est accédé qu'en lecture** pendant toute la procédure.
2. **La sauvegarde est chiffrée** (LUKS), car elle contient des clés SSH et GPG et des profils réseau et VPN.
3. **Une sauvegarde qu'on n'a jamais relue n'est pas une sauvegarde** : vérification obligatoire, y compris depuis une autre machine.
4. **Les secrets critiques existent en deux exemplaires**, sur deux supports différents.
5. **Pas de Time Machine** : une sauvegarde Time Machine ne se restaure que sous macOS, qui ne sera plus disponible. On ne garde que des fichiers ordinaires.
6. **Chaque commande `sudo` est expliquée et validée avant d'être lancée.**

## Prérequis

- Un disque externe **dédié** d'au moins 500 Go. **Vérifier qu'il ne contient pas de données** (`lsblk -f`, puis montage et `ls`) : l'étape 2 l'efface entièrement.
- Un second support pour les secrets (clé USB chiffrée ou gestionnaire de mots de passe).
- Une autre machine pour le test de relecture.
- La phrase de passe LUKS de la sauvegarde, choisie à l'avance et notée dans le gestionnaire de mots de passe.

## Étape 0 — Inventaire (lecture seule)

```sh
lsblk -o NAME,SIZE,FSTYPE,LABEL,MODEL,TRAN,MOUNTPOINTS   # disques et partitions
du -xh --max-depth=1 ~ | sort -h | tail -20               # gros dossiers du home
du -xh --max-depth=2 ~/.local | sort -h | tail -10        # détail de ~/.local
ls /var/lib                                               # données de services
```

Noter les partitions dont le contenu n'est pas connu. En cas de doute, les monter **en lecture seule** (`sudo mount -o ro …`) pour vérifier avant de conclure qu'elles ne contiennent rien d'utile.

## Étape 1 — Session macOS (dernière occasion)

Démarrer sous macOS en maintenant ⌥ (Option) au démarrage. Regrouper tous les exports dans **un seul dossier**, par exemple `~/Export-NixOS` :

| Donnée | Comment l'exporter | Attention |
|---|---|---|
| Mots de passe Safari / Trousseau | Safari → Fichier → Exporter → Mots de passe (Safari 15 ou plus récent, **à vérifier** selon la version installée) | CSV **en clair** : l'importer dans le gestionnaire de mots de passe, puis le supprimer |
| Photos | Photos → tout sélectionner → Fichier → Exporter → Exporter l'original non modifié | Volume potentiellement important |
| Mail | Boîte aux lettres → Exporter la boîte aux lettres (format mbox) | Inutile si les comptes sont en IMAP |
| Favoris Safari | Fichier → Exporter → Signets | — |
| Ancienne sauvegarde Time Machine sur un disque externe | La parcourir depuis le Finder et copier les fichiers utiles dans le dossier d'export | Ne se lit commodément que sous macOS |
| Dossiers utilisateur | Documents, Bureau, Téléchargements… | Ils seront de toute façon copiés à l'étape 4 |

Revenir ensuite sous NixOS.

## Étape 2 — Préparer le disque de sauvegarde (⚠️ destructif pour ce disque)

Identifier le disque **par son identifiant stable**, jamais par `/dev/sdX`, qui peut changer d'un branchement à l'autre :

```sh
ls -l /dev/disk/by-id/ | grep usb
```

```sh
D=/dev/disk/by-id/usb-<modèle>-<numéro>                 # à remplacer
sudo cryptsetup luksFormat --type luks2 "$D"            # EFFACE le disque, demande la phrase
sudo cryptsetup open "$D" sauvegarde                    # le déverrouille sous /dev/mapper/sauvegarde
sudo mkfs.ext4 -L sauvegarde /dev/mapper/sauvegarde     # crée le système de fichiers
sudo mkdir -p /mnt/sauvegarde
sudo mount /dev/mapper/sauvegarde /mnt/sauvegarde
sudo mkdir /mnt/sauvegarde/{nixos,macos,systeme}
sudo chown -R "$USER": /mnt/sauvegarde
```

## Étape 3 — Copier les données NixOS

`rsync -aHAX` conserve droits, liens physiques, ACL et attributs étendus. `--info=progress2` affiche la progression globale.

```sh
rsync -aHAX --info=progress2 \
  --exclude='.cache/' --exclude='.local/share/Steam/' \
  --exclude='.bun/install/cache/' --exclude='.local/share/Trash/' \
  ~/ /mnt/sauvegarde/nixos/home/
```

Données hors du home (lecture avec `sudo`, car elles appartiennent à root) :

```sh
sudo rsync -aHAX /etc/NetworkManager/system-connections/ /mnt/sauvegarde/systeme/nm-connections/
sudo rsync -aHAX /etc/ssh/ /mnt/sauvegarde/systeme/ssh-hote/    # clés d'hôte (identité SSH de la machine)
```

À vérifier en particulier : `~/.ssh`, `~/.gnupg`, `~/.local/share/keyrings`, `~/.mozilla`, `~/.claude`, ainsi que les fichiers du dépôt de config **ignorés par git** (notes privées, `*.old`, `*.exemple`).

## Étape 4 — Copier les données macOS depuis NixOS (lecture seule)

```sh
sudo mkdir -p /mnt/macos
nix shell nixpkgs#apfs-fuse -c sudo apfs-fuse -o allow_other /dev/<partition-apfs> /mnt/macos
ls /mnt/macos                         # repérer root/Users/<utilisateur>
rsync -aH --info=progress2 /mnt/macos/root/Users/<utilisateur>/ /mnt/sauvegarde/macos/home/
sudo umount /mnt/macos
```

- `apfs-fuse` ne monte qu'en **lecture**, il ne peut pas modifier la partition macOS.
- Si FileVault est activé, il demande le mot de passe. Le paquet n'a pas évolué depuis 2023 : **s'il échoue, plan B**, qui consiste à faire la copie depuis macOS vers un support temporaire en exFAT, puis à la transférer sur le disque chiffré depuis NixOS.

## Étape 5 — Vérifier

```sh
# Comparaison par somme de contrôle, sans rien copier : aucune ligne de fichier ne doit apparaître
rsync -aHAXn --checksum --itemize-changes \
  --exclude='.cache/' --exclude='.local/share/Steam/' \
  --exclude='.bun/install/cache/' --exclude='.local/share/Trash/' \
  ~/ /mnt/sauvegarde/nixos/home/
du -sh /mnt/sauvegarde/*
```

Démonter et refermer le disque, puis **le relire depuis une autre machine** : le déverrouiller, ouvrir quelques documents, une photo, et vérifier qu'on peut lire `~/.ssh` et `~/.gnupg`.

```sh
sudo umount /mnt/sauvegarde
sudo cryptsetup close sauvegarde
```

## Étape 6 — Seconde copie des secrets critiques

Sur un support différent : `~/.ssh`, `~/.gnupg` (`gpg --export-secret-keys --armor`), les profils VPN et Wi-Fi, et l'éventuelle clé age personnelle. Les mots de passe exportés à l'étape 1 vont dans le gestionnaire de mots de passe.

## Check-list avant disko

- [ ] Inventaire fait, et chaque partition au contenu inconnu vérifiée.
- [ ] Exports macOS faits (mots de passe, photos, mail, ancienne sauvegarde Time Machine).
- [ ] Copies NixOS et macOS terminées, sans erreur rsync.
- [ ] Vérification `--checksum` sans aucune différence.
- [ ] Disque de sauvegarde relu avec succès **depuis une autre machine**.
- [ ] Seconde copie des secrets faite et vérifiée.
- [ ] CSV de mots de passe en clair supprimés après import.
- [ ] Dépôt de config poussé sur GitHub (dernier commit et tag présents sur `origin`).
- [ ] Clé USB d'installation NixOS prête et testée au démarrage.
