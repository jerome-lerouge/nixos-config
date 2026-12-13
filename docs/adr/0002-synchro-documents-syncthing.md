# ADR 0002 — Synchronisation de `~/Documents` avec Syncthing, en réseau local

- **Statut** : proposé. Il passera à « accepté » quand l'itération correspondante sera validée en VM.
- **Date** : 2026-12-13
- **Itération visée** : après l'itération 2 (secrets), car elle demande sops-nix et au moins deux postes.

## Contexte

Swarm PCs vise 5 postes NixOS. L'utilisateur veut retrouver ses documents sur chacun d'eux. Contraintes du MVP :

- **pas de serveur** : un NAS existe, mais son intégration est reportée à une évolution ultérieure (voir ADR 0001) ;
- deux postes sont **portables** et doivent rester utilisables hors ligne ;
- le dépôt est **public** : aucun secret ni aucune topologie réseau ne doivent y figurer ;
- la solution doit rester **simple à comprendre**.

On distingue :

- **les données** (`~/Documents`), à synchroniser ;
- **la configuration** (`~/.config`, dotfiles), gérée par home-manager, à **ne pas** synchroniser ;
- **les gros volumes et les fichiers éphémères** (Téléchargements, caches, jeux), hors périmètre.

## Options étudiées

| Option | Pour | Contre |
|---|---|---|
| **Syncthing, de pair à pair** ✅ | Sans serveur, fonctionne hors ligne, versionnage, léger, déclaratif dans Home Manager | Copie complète sur chaque poste, fichiers de conflit, au moins deux postes allumés en même temps |
| Nextcloud | Référence unique, accès web, partage | Demande un serveur (exclu du MVP), lourd à maintenir |
| Montage réseau NFS/SMB | Une seule copie | Demande un serveur, inutilisable hors ligne |
| Unison/rsync périodique | Très simple | Pas de temps réel, fastidieux avec 5 postes |
| Cloud commercial | Rien à maintenir | Données chez un tiers, clients Linux limités |

## Décision

**Syncthing**, configuré par **Home Manager**, pour synchroniser `~/Documents` entre tous les postes, **uniquement en réseau local**.

- Un module partagé `modules/home/syncthing.nix` déclare tous les postes (`settings.devices`) et le dossier `documents` (`settings.folders`). Chaque poste partage le dossier avec les autres.
- `overrideDevices` et `overrideFolders` sont activés : **le dépôt fait foi**, et ce qui est ajouté par l'interface web est écrasé au redémarrage.
- `globalAnnounceEnabled = false` et `relaysEnabled = false` : pas de découverte via Internet ni de relais publics. Les postes se trouvent sur le réseau local, et un portable se resynchronise à son retour.
- `urAccepted = -1` : pas de statistiques d'usage envoyées.
- Versionnage `trashcan` de 30 jours : un fichier supprimé ou écrasé depuis un autre poste est conservé dans `.stversions`.
- Motifs ignorés : fichiers temporaires et de verrouillage (`.~lock.*`, `~$*`, `*.tmp`, `.DS_Store`).
- Un module NixOS `modules/nixos/syncthing.nix` ouvre le pare-feu (TCP/UDP 22000, UDP 21027), ce que Home Manager ne sait pas faire.

**Identité des postes** :

- La **clé privée et le certificat** de chaque poste sont générés par `syncthing generate`, stockés **chiffrés** dans sops, puis fournis par `services.syncthing.cert` et `services.syncthing.key`.
- L'**identifiant de poste** (Device ID) est dérivé de la clé publique et figure en clair dans le dépôt. D'après la FAQ Syncthing (**à revérifier au moment de l'implémentation**), il n'est pas sensible. Sa seule fuite possible, l'adresse IP via la découverte globale, est désactivée.

## Vérification

Un test `runNixOSTest` à deux nœuds : un fichier créé dans `~/Documents` sur le premier doit apparaître sur le second. Ce test doit passer en VM avant tout déploiement réel.

## Conséquences et limites assumées

- **Ce n'est pas une sauvegarde** : une suppression se propage, et seule la corbeille de 30 jours protège. Une vraie sauvegarde est prévue avec l'intégration du NAS.
- Un changement ne circule que si **deux postes sont allumés en même temps** sur le réseau local. Un poste rarement démarré peut prendre du retard.
- Un fichier modifié sur deux postes avant synchronisation produit un `*.sync-conflict-*`, à résoudre à la main.
- Le côté Windows du poste en dual boot n'est pas concerné.
- **Évolutions prévues** :
  - le NAS comme pair toujours allumé, avec un versionnage `staggered` plus long ;
  - d'autres dossiers (Images…) sur le même modèle ;
  - la synchronisation hors du réseau local (découverte globale, relais ou VPN), qui demandera de réviser cet ADR.

## Références

- Options Home Manager `services.syncthing.*` : vérifiées dans l'index Home Manager le 2026-12-13.
- Documentation Syncthing : <https://docs.syncthing.net>
- Versionnage : <https://docs.syncthing.net/users/versioning.html>
