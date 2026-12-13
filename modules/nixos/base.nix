# Socle commun à tous les postes : Nix, démarrage, réseau, langue, outils de base.
{ pkgs, ... }:
{
  # Nix : flakes et nettoyage automatique du store
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 5d";
  };

  # Paquets non libres autorisés (Steam, Claude Code…)
  nixpkgs.config.allowUnfree = true;

  # Démarrage UEFI avec systemd-boot
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Réseau
  networking.networkmanager.enable = true;

  # Fuseau horaire et langue : interface en anglais, formats français
  time.timeZone = "Europe/Paris";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "fr_FR.UTF-8";
    LC_IDENTIFICATION = "fr_FR.UTF-8";
    LC_MEASUREMENT = "fr_FR.UTF-8";
    LC_MONETARY = "fr_FR.UTF-8";
    LC_NAME = "fr_FR.UTF-8";
    LC_NUMERIC = "fr_FR.UTF-8";
    LC_PAPER = "fr_FR.UTF-8";
    LC_TELEPHONE = "fr_FR.UTF-8";
    LC_TIME = "fr_FR.UTF-8";
  };

  # Clavier de la console texte (celui de la session graphique est dans gnome.nix)
  console.keyMap = "fr";

  # Impression (CUPS) désactivée
  services.printing.enable = false;

  # Outils système de base
  environment.systemPackages = with pkgs; [
    wget
    git
  ];
}
