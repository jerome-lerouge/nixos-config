# Module flake-parts : hooks pre-commit déclarés en Nix (git-hooks.nix).
#
# - Lancés automatiquement à chaque `git commit` (installés par `nix develop`).
# - Ajoutés aussi à `nix flake check` (vérification seule, sans correction).
# - Pour corriger tous les fichiers d'un coup : `nix develop -c pre-commit run -a`.
{
  perSystem = {
    pre-commit.settings.hooks = {
      nixfmt.enable = true; # formatage officiel du code Nix
      statix = {
        enable = true; # mauvaises pratiques Nix
        # Fichiers générés par nixos-generate-config : non édités à la main,
        # ils doivent pouvoir être régénérés tels quels sans bloquer le commit.
        excludes = [ "hardware-configuration[^/]*\\.nix$" ];
      };
      deadnix = {
        enable = true; # code Nix inutilisé
        excludes = [ "hardware-configuration[^/]*\\.nix$" ]; # idem statix
        # Ignore les arguments positionnels inutilisés (ex. `final: prev:` des overlays,
        # signature imposée par convention) ; les noms d'arguments de module
        # (`{ config, lib, ... }`) restent vérifiés.
        settings.noLambdaArg = true;
      };
    };
  };
}
