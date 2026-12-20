# Swarm PCs

Un parc de postes **NixOS** décrit par **une seule flake**, versionné sur GitHub et **testé en VM avant chaque déploiement**.

> Projet personnel, mené par itérations courtes. Chaque itération est documentée dans [`docs/iterations/`](docs/iterations/) et marquée d'un tag `iter-NNN`.

## Objectif

Gérer de façon déclarative et reproductible un parc de **5 postes** : portables et fixes, GPU Intel, AMD et Nvidia, dont un en dual boot avec Windows. Le parc ne comporte pas de serveur.

- **Une seule source de vérité** : toute la configuration (système et utilisateur) est dans ce dépôt.
- **Rien n'atteint une machine réelle sans être passé par la VM.**
- **Chaque changement est vérifié** : on voit ce qui change (`nvd`) avant d'appliquer.
- **Aucun secret en clair** : le dépôt est public, les secrets passeront par sops-nix (itération 2).
- **Une documentation par itération**, et un ADR par décision d'architecture.

## État d'avancement

| Itération | Contenu | État |
|---|---|---|
| 000 — Fondations | flake-parts, devShell, `justfile`, hooks pre-commit, conventions, ADR | ✅ tag `iter-000` |
| 001 — MacBook Pro | config découpée en modules, VM de test, agent SSH unique, réinstallation avec disko | 🚧 en cours (branche `iter-001-macbook`) |
| 002 — Secrets | sops-nix, clés age, secrets factices pour la VM | ⏳ |
| 003+ — Autres postes | les 4 autres machines, modules matériel partagés | ⏳ |
| — CI | GitHub Actions : build, tests, diff commenté dans les PR | ⏳ |

**Détail de l'itération 001** : agent SSH unique ✅ · VM de test ✅ · avertissements ✅ · code mort ✅ · découpage en modules ✅ · `disko.nix` testé en VM ✅ · sauvegarde ⏳ · réinstallation ⏳

Machines configurées : **`nixosmac`** (MacBook Pro 12,1 de 2015, Intel). Jusqu'à sa réinstallation, il a deux sorties :

| Sortie | Disque décrit | Usage |
|---|---|---|
| `nixosmac` | disque **actuel** (ext4) | `just switch` au quotidien |
| `nixosmac-disko` | **futur** disque : LUKS + LVM (swap 20 Go pour l'hibernation) + btrfs | `just vm-disko` et installation uniquement. ⚠️ Ne jamais l'activer sur le Mac avant le repartitionnement |

## Démarrage rapide

Prérequis : NixOS avec les flakes activées.

```sh
git clone git@github.com:jerome-lerouge/nixos-config.git ~/.nixos-config
cd ~/.nixos-config
nix develop        # environnement de travail : outils + installation du hook pre-commit
just               # liste des commandes
```

## Commandes (`just`)

Toutes les commandes se lancent **dans le devShell** (`nix develop`). Par défaut, elles visent la machine sur laquelle on les tape ; pour une autre machine : `just build host=<nom>`.

| Commande | Effet | Modifie la machine ? |
|---|---|---|
| `just build` | Construit le système, sans l'activer (lien `./result`) | Non |
| `just diff` | Construit, puis affiche les paquets qui changeraient (`nvd`) | Non |
| `just vm` | Construit et démarre la **VM de test** de la machine (utilisateur `jerome`, mot de passe factice `vm`) | Non |
| `just vm-disko` | Démarre la VM sur un disque virtuel **partitionné par disko** (phrase LUKS factice `disko`, puis `jerome` / `vm`). Disque temporaire, recréé à chaque lancement | Non |
| `just check` | `nix flake check` : évaluation de toutes les sorties et hooks (nixfmt, statix, deadnix) | Non |
| `just switch` | Affiche le diff, **puis active** la configuration (`nixos-rebuild switch --sudo`) | **Oui** |

### Appliquer une modification

```sh
just diff     # 1. qu'est-ce qui change ?
just vm       # 2. tester dans la VM (session, raccourcis, applications…)
just switch   # 3. appliquer sur la machine réelle
```

En cas de problème : `sudo nixos-rebuild switch --rollback`, ou choisir la génération précédente au démarrage.

> ⚠️ Ne jamais lancer `sudo nixos-rebuild` depuis le dépôt : Nix et git tourneraient en root et créeraient dans `.git` des fichiers appartenant à root. Passer par `just switch`.

### Installer une nouvelle machine

Procédure pas à pas : [runbook de réinstallation](docs/runbooks/reinstallation-nixosmac.md) (rédigé pour le MacBook Pro, pas encore exécuté). Elle repose sur **disko** pour partitionner le disque (LUKS + LVM + btrfs, voir `hosts/nixosmac/disko.nix`, testé avec `just vm-disko`), après une sauvegarde selon le [runbook de sauvegarde](docs/runbooks/sauvegarde-avant-reinstallation.md).

## Organisation du dépôt

```
flake.nix / flake.lock   point d'entrée (flake-parts)
parts/                   modules flake-parts : devShell, hooks pre-commit
hosts/
  default.nix            déclare les machines (nixosConfigurations)
  nixosmac/              une machine : default.nix (spécificités + liste des modules),
                         home.nix (modules Home Manager), hardware-configuration*.nix (générés),
                         disko.nix (partitionnement du futur disque)
modules/
  nixos/                 modules système : base, users, fish, gnome, audio, gaming, home-manager
  home/                  modules Home Manager : base, cli, fish, ghostty, git, ssh, neovim,
                         dev-elixir, gnome, claude-code, apps
profiles/vm.nix          réglages propres à la VM de test (sans effet sur les vraies machines)
profiles/vm-disko.nix    réglages propres à la VM disko
docs/
  iterations/            une page par itération (note de release)
  adr/                   décisions d'architecture
  runbooks/              procédures (sauvegarde avant réinstallation…)
justfile                 commandes du dépôt
CLAUDE.md                conventions de travail (humains et agents)
```

Chaque machine **liste explicitement** ses modules, sans import automatique : on voit d'un coup d'œil ce qu'elle contient.

## Documentation

- **Itérations** : [`docs/iterations/`](docs/iterations/). Objectif, changements, vérifications, problèmes rencontrés et questions ouvertes.
- **Décisions d'architecture** :
  - [ADR 0001](docs/adr/0001-architecture-flake-parts.md) : flake unique avec flake-parts, architecture classique à imports explicites ;
  - [ADR 0002](docs/adr/0002-synchro-documents-syncthing.md) (proposé) : synchronisation de `~/Documents` avec Syncthing.
- **Procédures** : [`docs/runbooks/`](docs/runbooks/).
- **Conventions** : [`CLAUDE.md`](CLAUDE.md).

## Reprendre le projet après une pause

1. `git status` et `git log --oneline -15` : branche courante et derniers changements.
2. Lire la dernière page de [`docs/iterations/`](docs/iterations/), en particulier ses **questions ouvertes**, et le tableau d'avancement ci-dessus.
3. `nix develop`, puis `just diff` : la machine tourne-t-elle sur la configuration du dépôt ? Aucun changement attendu.
4. Avant toute mise à jour (`nix flake update`), relire les **avertissements d'évaluation** : l'un d'eux (`powerManagement.powerUpCommands`, venant de nixos-hardware) pourrait devenir une erreur.

## Licence

[MIT](LICENSE)
