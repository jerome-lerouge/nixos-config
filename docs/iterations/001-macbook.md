# Itération 001 — MacBook Pro

- **Tag** : `iter-001` (posé à la fin de l'itération)
- **Branche** : `iter-001-macbook`
- **Période** : 2026-12-13 → en cours
- **Statut** : 🚧 **en cours**. Étapes 1 à 5 terminées ; restent la sauvegarde et la réinstallation.
- **Machine** : `nixosmac`, MacBook Pro 12,1 (début 2015), Intel, sans puce T2

## Objectif

1. Assainir la configuration du Mac sur la machine actuelle (agent SSH, avertissements, code mort).
2. La découper en modules réutilisables pour les autres postes du parc.
3. Préparer, tester en VM puis réaliser la **réinstallation complète avec disko** : LUKS + LVM + btrfs, hibernation, `/boot` de 2 Go au lieu de 200 Mo.

## Avancement

| # | Étape | État |
|---|---|---|
| 1 | Un seul agent SSH (OpenSSH via Home Manager) | ✅ |
| — | VM de test (`just vm`) | ✅ |
| 2 | Avertissements d'évaluation | ✅ sauf `powerUpCommands` (amont, voir « Risques connus ») |
| 3 | Code mort, doublon MCP | ✅ |
| 4 | Découpage en modules (`hosts/`, `modules/nixos/`, `modules/home/`) | ✅ |
| 5 | Partitionnement disko, testé en VM (`just vm-disko`) | ✅ |
| — | Runbook de réinstallation | ✅ |
| 6 | Sauvegarde ([runbook](../runbooks/sauvegarde-avant-reinstallation.md)) | ⏳ tri du disque externe depuis macOS |
| 7 | Réinstallation ([runbook](../runbooks/reinstallation-nixosmac.md)) | ⏳ |

## Changements

| Commit | Type | Description | Effet sur le Mac |
|---|---|---|---|
| `11d6b1b` | fix | Un seul agent SSH : agent GNOME (gcr) désactivé, `~/.ssh/config` géré par Home Manager (`AddKeysToAgent`) | appliqué |
| `aee4acf` | feat | VM de test : `just vm`, `profiles/vm.nix` (mot de passe factice, 4 Gio) | aucun |
| `6f25dd1` | fix | Avertissements : nvf `homeModules`, `beamPackages.elixir` / `erlang` | aucun (identique au bit près) |
| `b761fab` | chore | Suppression de l'overlay claude-code et du contournement OpenLDAP (code mort) | aucun |
| `6cda8bb` | chore | Suppression de l'overlay patool, **sans effet** (n'atteignait pas le paquet utilisé) | aucun |
| `2bd67c6` | fix | Adresse e-mail git « noreply » de GitHub (dépôt public) | appliqué |
| `197d051` | refactor | `hosts/nixosmac/` : spécificités de la machine, `hardware-configuration.nix` déplacé tel quel | aucun |
| `76225c6` | refactor | `configuration.nix` découpé en `modules/nixos/` (base, users, gnome, audio, gaming) | aucun |
| `1946b6b` | feat | fish activé au niveau système (`modules/nixos/fish.nix`) | appliqué |
| `3699365` | refactor | `home.nix` découpé en 11 modules `modules/home/` | aucun (contenu identique) |
| `3a1acc7` | chore | Retrait de `AVANTE_GEMINI_API_KEY` (emplacement dangereux pour un secret) et de qutebrowser | appliqué |
| `07c0b81` | docs | README : objectif, avancement, commandes, organisation, reprise | — |
| `37546f7` | docs | Règle de mise à jour du README dans `CLAUDE.md` | — |
| `3c3b65d` | fix | Disposition du clavier GNOME déclarative (`fr+mac`, `fr`) | appliqué |
| `a44e6a9` | feat | Partitionnement disko, sorties `nixosmac` / `nixosmac-disko`, `just vm-disko` | aucun |
| `6b05eab` | docs | Runbook de réinstallation | — |

Les commits « aucun effet » ont tous été vérifiés par comparaison du chemin du système dans le store : **même chemin**, donc système identique au bit près. Seule exception, le découpage de `home.nix` change l'ordre des paquets dans le profil (empreinte différente), avec le **même contenu** : 2 680 entrées, mêmes cibles, mêmes dépendances.

## Ce qui a changé pour l'utilisateur (`nvd`)

Aucune version de paquet n'a changé pendant l'itération. Les changements visibles :

- **SSH** : `+ hm_.sshconfig`, `- unit-gcr-ssh-agent.{service,socket}`. Un seul agent (`/run/user/1000/ssh-agent`), la phrase de la clé est demandée une fois par session.
- **fish système** : complétions fish générées pour les paquets système, `foreign-env`, scripts d'initialisation, unité `mandb` (+2,0 Mio). fish figure désormais dans `/etc/shells`.
- **Clavier GNOME** et **adresse git** : fichiers de configuration régénérés, sans paquet ajouté ni retiré.

## Structure obtenue

```
hosts/
  default.nix                  mkHost : nixosmac et nixosmac-disko
  nixosmac/
    default.nix                nom d'hôte, stateVersion, nixos-hardware, modules NixOS
    home.nix                   modules Home Manager de la machine
    hardware-configuration.nix          généré (disque actuel)
    hardware-configuration-disko.nix    généré avec --no-filesystems
    disko.nix                  futur disque
modules/nixos/   base · users · fish · gnome · audio · gaming · home-manager
modules/home/    base · cli · fish · ghostty · git · ssh · neovim · dev-elixir · gnome · claude-code · apps
profiles/        vm.nix · vm-disko.nix
```

## Partitionnement cible (`hosts/nixosmac/disko.nix`)

```
nvme0n1
├── ESP  2 Go  vfat → /boot
└── LUKS « cryptroot »
    └── LVM « pool »
        ├── swap  20 Go  → swap + reprise après hibernation (RAM : 16 Go)
        └── root  reste  btrfs : /, /home, /nix (zstd, noatime)
```

**Vérifié dans la VM disko** : LUKS → LVM → btrfs, swap de 20 Go actif, `resume=/dev/pool/swap` dans la ligne de commande du noyau, `/home/jerome` créé, aucun service en échec.

## Décisions

| Décision | Raison |
|---|---|
| Agent SSH OpenSSH (Home Manager) plutôt que GNOME (gcr) | portable sur tout le parc, explicite dans la config |
| Adresse git noreply ; auteurs des commits locaux réécrits avant le premier push | dépôt public : plus d'adresse personnelle dans les nouveaux commits |
| `hardware-configuration*.nix` gardés **générés**, non édités, exclus de statix et deadnix | pouvoir les régénérer tels quels |
| Deux sorties (`nixosmac` / `nixosmac-disko`) jusqu'à la réinstallation | le Mac actuel ne peut pas recevoir par erreur la config du futur disque |
| LVM dans LUKS, swap de 20 Go, hibernation | reprise directe, sans `resume_offset` à calculer après l'installation |
| `/dev/nvme0n1` plutôt que `/dev/disk/by-id/…` | disque unique, et pas de numéro de série dans le dépôt public |
| Phrase LUKS demandée au clavier (`askPassword`), jamais dans le dépôt | secret ; dans la VM, disko impose la phrase factice `disko` |
| Input disko sur sa branche principale | la version publiée (v1.13.0) ne construit pas `vmWithDisko` avec le nixpkgs actuel |

## Problèmes rencontrés

| Problème | Cause | Résolution |
|---|---|---|
| `git fetch` refusé, clé introuvable | deux agents SSH (Home Manager et GNOME), clé chargée dans celui de GNOME | agent GNOME désactivé (`11d6b1b`) |
| `switch` cru appliqué alors qu'il ne l'était pas (deux fois) | vérification faite dans la fenêtre de la VM au lieu du Mac | contrôle systématique : `readlink -f /run/current-system` comparé au système construit |
| Clavier US dans la session de la VM ; `sudo` refusé | disposition GNOME réglée à la main sur le Mac, absente de la config ; « vm » tapé en US donne « v, » | disposition déclarée dans `modules/home/gnome.nix` (`3c3b65d`) |
| `vmWithDisko` ne se construit pas (`vmTools: the kernel argument … has no target attribute`) | changement de `vmTools` dans nixpkgs (PR #530764), non suivi par disko v1.13.0 (issue disko #1298) | input disko sur la branche principale, qui contient la correction (PR #1301) |
| VM disko : pas de `/home/jerome`, Home Manager en échec | `/home` sous-volume séparé, monté après la création des comptes ; la VM disko ignore `neededForBoot` défini hors de la description disko | `neededForBoot = true` dans `disko.nix` **et** dans `profiles/vm-disko.nix` |
| `mbpfan.service` en échec dans les VM | contrôle des ventilateurs Apple (nixos-hardware), sans matériel dans une VM | désactivé dans les profils VM uniquement |
| Hooks en échec sur `hardware-configuration-disko.nix` | motif d'exclusion trop strict ; fichier généré non formaté | motif `hardware-configuration[^/]*\.nix$` ; nixfmt appliqué |
| Fichier `nixosmac-efi-vars.fd` ajouté par `git add -A` | mémoire UEFI de la VM, créée dans le dossier courant | exclu par `.gitignore` (`*-efi-vars.fd`) |
| Disposition du clavier à la demande LUKS : affirmation erronée (QWERTY) | raisonnement fondé sur l'ancien initrd, retiré de nixpkgs | vérifié dans le code : l'initrd systemd applique déjà `KEYMAP=fr` ; réglage `earlySetup` ajouté puis retiré |

## Tests

- `just check` (`nix flake check`, hooks nixfmt, statix, deadnix) avant chaque commit.
- `just vm` : session GNOME, raccourcis, agent SSH, fish (`$SHELL`, `/etc/shells`, alias, complétions), clavier, Neovim.
- `just vm-disko` : partitionnement, montages, swap, paramètre `resume=`, répertoire personnel, services.
- Sur le Mac après chaque `just switch` : comparaison du chemin du système en marche avec le système construit.

## Risques connus

- **`powerManagement.powerUpCommands`**, utilisé par le module nixos-hardware du MacBook Pro 12,1 (contournement du Wi-Fi au réveil), est déprécié et annoncé comme supprimé. Non corrigé en amont : issue nixos-hardware #1794, PR #1952 ouverte et bloquée faute de testeur disposant du matériel. Une mise à jour de nixpkgs pourrait faire échouer la construction : **relire les avertissements après chaque `nix flake update`**. Piste : tester la PR #1952 sur le Mac après la réinstallation et commenter la PR.
- **L'hibernation n'a pas pu être testée en VM** (le disque de la VM disko est supprimé à l'extinction) : test prévu sur le Mac après la réinstallation.

## Questions ouvertes

1. Wi-Fi du Mac dans l'installeur NixOS (repli : partage de connexion USB d'un téléphone).
2. Syntaxe exacte de la commande disko (`--flake`, confirmation avant destruction), à vérifier avec `--help` avant le jour J.
3. Méthode de mise à jour des 5 postes sans serveur : `nixos-rebuild` local sur chaque machine, ou déploiement poussé depuis le portable (ADR 0001).
4. Retour de l'input disko à `/latest` dès qu'une version postérieure au 2026-10-20 sera publiée.
5. Disposition du clavier de l'écran de connexion (GDM) : `fr` standard, alors que la session utilise `fr+mac` en premier.
