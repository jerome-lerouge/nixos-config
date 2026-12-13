# ADR 0001 — Flake unique assemblée avec flake-parts, architecture classique

- **Statut** : accepté
- **Date** : 2026-12-13
- **Itération** : 000 — fondations

## Contexte

**Swarm PCs** a pour objet de gérer un parc de postes NixOS depuis un seul dépôt. La configuration actuelle tient dans une flake minimale : un seul `nixosConfigurations`, un `configuration.nix` et un `home.nix` à la racine. home-manager y est déjà intégré comme module NixOS. Cette structure ne passera pas à l'échelle du parc visé.

**Parc visé** : 5 postes NixOS, sans serveur :

- 2 portables : un MacBook Pro Intel (2015) et un portable Intel + Nvidia (graphique hybride) ;
- 3 fixes : un SFF full AMD, un PC de jeu Intel + GPU AMD, un PC de travail full AMD en dual boot avec Windows (sur des disques séparés).

Le parc est **hétérogène** : 3 familles de GPU, des usages différents (mobilité, jeu, travail) et un dual boot. Beaucoup de fonctionnalités (« GPU AMD », « portable », « jeu ») concernent des sous-ensembles de machines qui se recoupent.

**Contrainte du propriétaire** : il veut comprendre et apprendre chaque mécanisme de sa configuration. La lisibilité passe avant la concision.

## Options étudiées

### A. Flake brute, sans framework

`outputs` est un ensemble d'attributs écrit à la main, comme aujourd'hui.

- ➕ Aucune dépendance, et la mécanique est entièrement visible.
- ➖ Tout s'accumule dans `flake.nix`, faute de système d'imports à ce niveau.
- ➖ Les sorties qui dépendent de l'architecture (`devShells`, `checks`, `formatter`) se répètent ou exigent une fonction utilitaire maison.
- ➖ Les outils de l'écosystème (git-hooks.nix, treefmt-nix) se branchent moins simplement.

### B. Architecture classique + flake-parts ✅

flake-parts applique au `flake.nix` le système de modules de Nixpkgs (`imports`, options, fusion). Le dépôt est découpé par machine (`hosts/<machine>/`) et par type de module (`modules/nixos/`, `modules/nixos/hardware/`, `modules/home/`).

- ➕ On retrouve à la racine du dépôt la mécanique déjà connue de `configuration.nix`.
- ➕ `perSystem` déclare une seule fois devShell, checks et formatter.
- ➕ Les outils de l'écosystème qui fournissent un module flake-parts s'ajoutent en une ligne.
- ➕ **Les imports restent explicites** : chaque `hosts/<machine>/default.nix` liste ce qu'il contient.
- ➖ Un input supplémentaire, et une couche (`mkFlake`, `perSystem`) qui peut apparaître dans les messages d'erreur.

### C. Pattern dendritique (flake-parts + import-tree)

Convention communautaire (<https://github.com/mightyiam/dendritic>), et non fonctionnalité de NixOS. Chaque fichier est un module de premier niveau qui implémente **une fonctionnalité** pour toutes les configurations concernées (NixOS et home-manager dans le même fichier). Les fichiers sont importés automatiquement.

- ➕ Très adapté à un parc hétérogène : une fonctionnalité tient dans un seul fichier.
- ➕ Les fichiers se renomment et se déplacent librement.
- ➖ Prérequis plus lourds : le type `deferredModule` et la déclaration de ses propres options de premier niveau.
- ➖ L'import automatique rend moins visible le contenu de chaque machine.
- ➖ Il existe moins d'exemples de référence.

### D. clan.lol

Framework complet de gestion de parc. Il avait été écarté au départ parce qu'il était jugé trop lourd pour 2 machines.

- ➖ Avec 5 postes, il reste centré sur un parc en réseau maillé (VPN, inventaire, services partagés), sans besoin correspondant ici.
- ➖ Il cache beaucoup de mécanique, ce qui va contre l'objectif d'apprentissage.

## Décision

**Option B** : une flake unique, assemblée avec **flake-parts**, avec une **architecture classique** et des **imports explicites**.

- Un seul `flake.lock` pour tout le parc : à commit égal, toutes les machines sont construites à partir des mêmes sources.
- home-manager reste intégré comme module NixOS et est appliqué par `nixos-rebuild switch`.
- Les modules matériel partagés vont dans `modules/nixos/hardware/` (`gpu-amd`, `gpu-nvidia`, `laptop`…), et chaque machine les importe explicitement.
- Le contenu des machines (`nixpkgs.lib.nixosSystem`, modules NixOS, nixos-hardware) n'est pas affecté par flake-parts, qui n'organise que l'enveloppe de la flake.

## Conséquences

- Nouvel input : `flake-parts`. Les inputs tiers sans besoin propre suivent le nixpkgs principal (`inputs.nixpkgs.follows`). Une entrée nixpkgs séparée, apportée par nixos-hardware, est à examiner à l'itération 1.
- Chaque nouvelle machine demande d'écrire sa liste d'imports à la main. C'est le prix accepté pour la lisibilité.
- Le passage au pattern dendritique reste possible plus tard sans tout réécrire, puisque flake-parts sera déjà en place. Il fera l'objet d'un nouvel ADR si le besoin apparaît.
- **Sans serveur dans le parc**, les rôles de nixos-anywhere (première installation à distance) et de deploy-rs (mises à jour poussées) prévus initialement sont à redéfinir. **Question ouverte** : installation locale avec disko + `nixos-install`, ou installation à distance depuis le portable principal. Puis, pour les mises à jour, `nixos-rebuild` local sur chaque machine ou déploiement poussé.
- Sur la machine en dual boot, disko ne gère que le disque NixOS.
- **Évolution prévue, hors MVP** : la synchronisation des données du home (Documents, Images…) entre les postes, et l'utilisation d'un NAS existant comme pair toujours allumé, voire comme serveur. Si ce NAS devient un serveur, un nouvel ADR révisera le point « sans serveur » ci-dessus.

## Références

- flake-parts : <https://flake.parts>
- Pattern dendritique : <https://github.com/mightyiam/dendritic>
- import-tree : <https://github.com/denful/import-tree>
- clan : <https://clan.lol>
