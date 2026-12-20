# Swarm PCs — commandes du dépôt.
# `just` affiche la liste ; `just <recette>` la lance.
# Outils fournis par le devShell : entrer d'abord avec `nix develop`.

# Machine visée : par défaut celle sur laquelle on tape la commande.
# Autre machine : `just build host=<nom>`.
host := `hostname`

# Liste les recettes disponibles
default:
    @just --list

# Construit le système sans l'activer (lien ./result, rien ne change sur la machine)
build:
    nix build .#nixosConfigurations.{{host}}.config.system.build.toplevel

# Affiche les paquets qui changeraient par rapport au système en marche
diff: build
    nvd diff /run/current-system ./result

# Applique la configuration : diff d'abord, puis activation (sudo seulement pour l'activation)
switch: diff
    nixos-rebuild switch --flake .#{{host}} --sudo

# Construit et démarre la VM de test de la machine (profiles/vm.nix ; disque ./<host>.qcow2)
vm:
    nix build .#nixosConfigurations.{{host}}.config.system.build.vm --out-link result-vm
    ./result-vm/bin/run-{{host}}-vm

# Construit et démarre la VM sur un disque virtuel partitionné par disko (sortie <host>-disko).
# Phrase LUKS au démarrage : « disko » (factice). Disque virtuel temporaire, recréé à chaque lancement.
vm-disko:
    nix build .#nixosConfigurations.{{host}}-disko.config.system.build.vmWithDisko --out-link result-vm-disko
    ./result-vm-disko/bin/disko-vm

# Vérifie la flake (évaluation de toutes les sorties, puis formatage et tests à venir)
check:
    nix flake check
