# CLAUDE.md — Conventions du dépôt Swarm PCs

**Swarm PCs** : un parc de postes NixOS, décrit par une seule flake, testé en VM avant chaque déploiement.

Ce fichier guide Claude Code (et tout autre agent) qui travaille sur ce dépôt.

## Langue

- Réponses, commentaires de code, messages de commit et documentation : **en français**.
- Noms d'options, d'attributs Nix et de commandes : tels quels (en anglais).

## Façon de travailler

- **Expliquer chaque commande avant de la lancer** : ce qu'elle fait, ce qu'elle modifie, si elle est réversible.
- **Attendre une confirmation explicite** avant toute commande qui :
  - modifie le système : `nixos-rebuild switch|boot|test`, `home-manager switch` ;
  - touche un disque : `disko`, `nixos-anywhere`, `nixos-install`, `mkfs`, `cryptsetup` ;
  - déploie sur une autre machine : `deploy`, `nixos-rebuild --target-host` ;
  - publie ou réécrit l'historique : `git push`, `git push --force`, `git rebase`, `git reset --hard`, suppression de tag ou de branche ;
  - supprime : `rm -rf`, `nix-collect-garbage -d`, `nix store gc`.
- Les commandes de lecture (`git status`, `git diff`, `nix eval`, `nix flake show`) et de construction sans activation (`nix build`, `nix flake check`, `nixos-rebuild build`, `build-vm`) peuvent être lancées après une simple explication.
- Signaler les incertitudes. Vérifier les options et les paquets avec le serveur MCP `nixos` plutôt que de mémoire, et dire ce qui n'a pas été vérifié.

## Dépôt public : ce qui ne doit jamais être commité

Ce dépôt est **public** sur GitHub. Avant chaque commit, relire le diff pour vérifier qu'il ne contient pas :

- de secret en clair : mot de passe, token, clé privée, phrase LUKS, clé age privée ;
- d'adresse IP, de nom d'hôte réel, de nom de domaine interne, de SSID Wi-Fi ou de topologie réseau ;
- d'information personnelle ou professionnelle sur le propriétaire ;
- de notes de passation privées (`docs/HANDOFF-*.md`, exclues par `.gitignore`).

Les secrets passent **uniquement** par sops-nix (à partir de l'itération 2) :

- fichiers `secrets/*.yaml` chiffrés avec age, jamais déchiffrés dans le dépôt ;
- dans la config Nix, référencer un **chemin** (`config.sops.secrets.<nom>.path`), jamais une valeur : tout ce qui est écrit dans un `.nix` finit dans le Nix store, lisible par tous ;
- la VM utilise sa propre clé et `secrets/vm.yaml` avec des valeurs factices ; elle ne doit jamais pouvoir lire les vrais secrets.

## Workflow d'une itération

```
branche iter-NNN-titre → nix flake check → test en VM → PR → merge + tag iter-NNN → déploiement → doc
```

- **Rien n'atteint une machine réelle sans être passé par la VM.**
- Toujours lancer `nix flake check` avant un commit, et ne pas commiter si la commande échoue.
- Passer par les recettes du `justfile` (`just build`, `just diff`, `just switch`, `just check`), disponibles dans le devShell (`nix develop`).
- **Ne jamais lancer `sudo nixos-rebuild`** depuis le dépôt : Nix et git tourneraient en root et créeraient dans `.git` des fichiers appartenant à root. Utiliser `nixos-rebuild … --sudo` (c'est ce que fait `just switch`).
- Une flake ne voit que les fichiers suivis par git : faire `git add` sur tout nouveau fichier avant `nix build` ou `nix flake check`.
- Formater avec `nixfmt`, puis vérifier avec `statix` et `deadnix` (hooks pre-commit via git-hooks.nix, en place à partir de l'itération 0).
- Avant un déploiement, montrer ce qui change avec `nvd diff` (paquets) et, si besoin, `nix-diff` (raison du changement).
- Pour les tests, utiliser `runNixOSTest`, car `nixosTest` est déprécié.
- Messages de commit : préfixe conventionnel (`feat:`, `fix:`, `chore:`, `docs:`, `refactor:`), puis une description en français.

## Documentation

- Une page par itération : `docs/iterations/NNN-titre.md`. Elle reprend l'objectif, les changements (git log), le `nvd diff`, les tests passés, les problèmes rencontrés et les questions ouvertes. Elle sert aussi de note de release du tag `iter-NNN`.
- Chaque décision d'architecture fait l'objet d'un ADR : `docs/adr/NNNN-titre.md` (contexte, décision, conséquences).
- Le `README.md` est la porte d'entrée du dépôt. À chaque fin d'étape ou d'itération, mettre à jour son **tableau d'avancement** ; le compléter aussi dès qu'une commande `just`, un dossier ou une procédure change.

## Architecture cible

```
flake.nix / flake.lock  point d'entrée, assemblé avec flake-parts
parts/                  modules flake-parts (devshell, checks…)
hosts/<machine>/        default.nix, hardware-configuration.nix (généré), disko.nix
modules/nixos/          modules système réutilisables (base, bureau, gaming…)
modules/nixos/hardware/ modules matériel partagés (gpu-amd, gpu-nvidia, laptop…)
modules/home/           modules home-manager réutilisables
profiles/vm.nix         surcharges propres à la VM (réseau, clés de test)
secrets/                fichiers sops chiffrés + .sops.yaml
tests/                  tests runNixOSTest
docs/iterations/        une page par itération
docs/adr/               décisions d'architecture
justfile                raccourcis : just vm / just test / just deploy
```

Choix structurants (voir `docs/adr/`) :

- une flake unique assemblée avec **flake-parts**, et une architecture classique (par machine et par type de module) plutôt que le pattern dendritique : on privilégie des imports **explicites**, plus faciles à lire et à comprendre ;
- chaque `hosts/<machine>/default.nix` liste explicitement les modules qu'il importe, sans import automatique ;
- `hosts/<machine>/hardware-configuration.nix` est **généré** par `nixos-generate-config` (avec `--no-filesystems` quand la machine utilise disko) : ne pas l'éditer à la main, mettre toute personnalisation dans `default.nix` ou un module. Il est exclu de statix et deadnix pour pouvoir être régénéré tel quel ;
- nixos-hardware est un input (profils matériels communautaires, en lecture seule) : on importe ses modules, on ne les modifie pas ;
- home-manager intégré comme module NixOS ;
- disko pour les disques. Sur une machine en dual boot, disko ne gère que le disque NixOS et ne touche jamais le disque Windows ;
- sops-nix pour les secrets.

Parc visé : 5 postes NixOS (portables et fixes, GPU Intel, AMD et Nvidia), sans serveur.

## Particularités de l'environnement (temporaires)

- Tag de référence de l'ancienne config : `pre-iter-000`.
- **Deux sorties pour le MacBook Pro jusqu'à sa réinstallation** : `nixosmac` décrit le disque ACTUEL (utilisée par `just switch`), `nixosmac-disko` le FUTUR disque (LUKS + LVM + btrfs). **Ne jamais activer `nixosmac-disko` sur le Mac** (`switch`, `boot`, `test`) avant le repartitionnement : la machine ne démarrerait plus. Elle sert uniquement à `just vm-disko` et à l'installation. Après la réinstallation, elle deviendra `nixosmac`.
- Toute option `fileSystems` qui doit aussi valoir dans la VM disko (ex. `neededForBoot`) se déclare aussi dans `profiles/vm-disko.nix` : la VM régénère ses montages à partir de la seule description disko.
- L'input disko suit sa branche principale (la version publiée v1.13.0 ne construit pas `vmWithDisko` avec le nixpkgs actuel) : revenir à `/latest` dès qu'une version postérieure au 2026-10-20 est publiée.
- Un seul agent SSH : celui d'OpenSSH, géré par Home Manager (`$XDG_RUNTIME_DIR/ssh-agent`). L'agent GNOME (gcr) est désactivé. La clé GitHub est chargée à la première utilisation (`AddKeysToAgent yes`) : si `ssh-add -l` est vide, l'utilisateur doit d'abord lancer une commande SSH dans son propre terminal pour saisir la phrase de passe.
