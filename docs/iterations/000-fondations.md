# Itération 000 — Fondations

- **Tag** : `iter-000`
- **Branche** : `iter-000-fondations`
- **Date** : 2026-12-13
- **Référence de départ** : tag `pre-iter-000` (commit `8dffdd8`)

## Objectif

Poser le socle du dépôt Swarm PCs **sans rien changer au système** :

- conventions de travail ;
- décisions d'architecture ;
- outillage (environnement de travail, commandes, vérifications automatiques).

## Résultat

**Le système produit est identique, au bit près, à celui d'avant l'itération.** Le chemin du toplevel est le même avant et après, et il correspond au système en marche :

```
/nix/store/4k1qll39…-nixos-system-nixosmac-27.05.20261129.e713fda
```

```
$ just diff
No version or selection state changes.
Closure size: 2339 -> 2339 (0 paths added, 0 paths removed, delta +0, disk usage +0B).
```

`nix flake check` passe : configuration `nixosmac`, devShell et hooks pre-commit.

## Changements

| Commit | Type | Description |
|---|---|---|
| `8dffdd8` | chore | Sauvegarde de l'état de départ ; `.gitignore` réparé |
| `3e2e0e7` | docs | `CLAUDE.md`, ADR 0001 et 0002, runbook de sauvegarde |
| `afe4b81` | refactor | Passage à flake-parts, `hosts/default.nix` |
| `c211356` | feat | devShell (just, nixfmt, statix, deadnix, nvd) et `justfile` |
| `eda73c0` | style | Formatage nixfmt, arguments inutilisés retirés |
| `d3404a3` | feat | Hooks pre-commit via git-hooks.nix, `statix.toml` |

### Nouveaux éléments

- **`CLAUDE.md`** : conventions (français, confirmation avant toute commande destructrice, dépôt public, workflow d'itération).
- **`docs/adr/0001`** : flake unique assemblée avec flake-parts, architecture classique à imports explicites ; parc de 5 postes sans serveur.
- **`docs/adr/0002`** (proposé) : synchronisation de `~/Documents` avec Syncthing, uniquement en réseau local.
- **`docs/runbooks/sauvegarde-avant-reinstallation.md`** : procédure de sauvegarde à suivre avant disko.
- **`parts/devshell.nix`** : `nix develop` fournit les outils et installe le hook.
- **`parts/git-hooks.nix`** et **`statix.toml`** : nixfmt, statix et deadnix à chaque commit et dans `nix flake check`.
- **`justfile`** : `just build`, `just diff`, `just switch` (diff obligatoire puis `--sudo`), `just check`.

## Utilisation

```sh
nix develop      # environnement de travail, installe le hook au premier passage
just             # liste des commandes
just diff        # ce que changerait la configuration
just switch      # applique (après le diff)
just check       # nix flake check
```

## Problèmes rencontrés

| Problème | Cause | Résolution |
|---|---|---|
| Fichiers `*.old` et `*.exemple` encore suivis par git | Les lignes du `.gitignore` étaient indentées. Pour git, l'espace fait partie du motif, donc aucune règle ne s'appliquait | Indentation supprimée |
| `nix flake lock` ne pouvait pas écrire dans `.git/objects` | Un dossier d'objets appartenait à root, sans doute à cause d'un ancien `sudo nixos-rebuild` lancé dans le dépôt | `chown` sur ce dossier ; règle dans `CLAUDE.md` : `nixos-rebuild --sudo`, jamais `sudo nixos-rebuild` |
| `git fetch` refusé (`Permission denied (publickey)`) | Deux agents SSH coexistent (Home Manager et GNOME), et la clé n'était chargée que dans celui de GNOME | Contournement : `SSH_AUTH_SOCK` pointé sur l'agent GNOME ; correction prévue à l'itération 1 |
| Hooks en échec sur le code existant | Code jamais formaté, arguments inutilisés, clés répétées | Reformatage ; `repeated_keys` désactivée (préférence de style) ; `noLambdaArg` pour les overlays |
| Disque de sauvegarde externe non détecté | Panne matérielle (aucune énumération USB) | Abandonné ; un autre disque sera trié puis reformaté |

## Avertissements relevés (non corrigés, pour ne changer qu'une chose à la fois)

- `nvf: homeManagerModules has been renamed to homeModules` : à renommer dans `hosts/default.nix`.
- `elixir` et `erlang` sont dépréciés au profit de `beamPackages.elixir` et `beamPackages.erlang`.
- `powerManagement.powerUpCommands` sera **supprimé dans NixOS 26.11** : le remplacer par un service systemd. Son origine (`configuration.nix` ou module nixos-hardware) reste à identifier.

## Questions ouvertes pour l'itération 1

1. **Réinstallation du MacBook Pro avec disko.** Il s'agit d'un modèle 12,1 de 2015, **sans puce T2**, donc pas de noyau patché nécessaire. Préalable : suivre le runbook de sauvegarde. La partition `/boot` actuelle (200 Mo) est remplie à 65 %.
2. **Agents SSH** : n'en garder qu'un, et ajouter `AddKeysToAgent yes`.
3. **Doublon nixpkgs** apporté par nixos-hardware : ajouter un `follows` ?
4. **Fichiers probablement inutilisés** : `overlays/claude-code.nix` et `packages/fish.nix`, à vérifier.
5. **Découpage** de `configuration.nix` et `home.nix` en modules (`modules/nixos/`, `modules/home/`, `hosts/<machine>/`).
6. **Serveur MCP nixos** : s'assurer qu'aucune ancienne entrée `claude mcp add --scope user` ne fait doublon avec la déclaration Home Manager.
7. **Installation et mises à jour sans serveur** : installation locale (disko et `nixos-install`) ou à distance ; mises à jour par `nixos-rebuild` local ou déploiement poussé (voir ADR 0001).
