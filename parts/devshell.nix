# Module flake-parts : environnement de travail du dépôt.
# Usage : `nix develop` à la racine du dépôt.
{
  # `perSystem` : écrit une fois, décliné par flake-parts pour chaque
  # architecture listée dans `systems` (flake.nix). Produit ici
  # devShells.x86_64-linux.default.
  perSystem =
    { config, pkgs, ... }:
    {
      devShells.default = pkgs.mkShell {
        packages = [
          pkgs.just # lanceur des recettes du justfile
          pkgs.nixfmt # formateur officiel du code Nix
          pkgs.statix # linter : mauvaises pratiques Nix
          pkgs.deadnix # détecte le code Nix inutilisé
          pkgs.nvd # diff lisible entre deux générations du système
        ];

        # installationScript (git-hooks.nix) : installe le hook dans .git/hooks
        # et génère .pre-commit-config.yaml (exclu par .gitignore).
        shellHook = ''
          ${config.pre-commit.installationScript}
          echo "Swarm PCs : tapez 'just' pour la liste des commandes."
        '';
      };
    };
}
