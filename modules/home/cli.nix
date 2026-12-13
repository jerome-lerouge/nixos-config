# Outils en ligne de commande, de supervision et de diagnostic système.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # Outils de base
    fastfetch
    fzf
    which
    tree
    gnused
    gnutar
    gawk
    zstd
    gnupg
    killall
    wl-clipboard # presse-papiers Wayland (copier-coller depuis Neovim)

    # Productivité
    glow # rendu Markdown dans le terminal

    # Supervision
    btop
    iotop
    iftop

    # Diagnostic système
    sysstat
    ethtool
    pciutils
    usbutils
  ];

  # eza : remplaçant de ls (utilisé par l'alias lla, modules/home/fish.nix)
  programs.eza = {
    enable = true;
    icons = "always";
    git = true;
    enableFishIntegration = true;
  };
}
