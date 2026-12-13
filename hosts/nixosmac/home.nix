# Modules Home Manager utilisés sur cette machine (liste explicite).
{
  home-manager.users.jerome.imports = [
    ../../modules/home/base.nix
    ../../modules/home/cli.nix
    ../../modules/home/fish.nix
    ../../modules/home/ghostty.nix
    ../../modules/home/git.nix
    ../../modules/home/ssh.nix
    ../../modules/home/neovim.nix
    ../../modules/home/dev-elixir.nix
    ../../modules/home/gnome.nix
    ../../modules/home/claude-code.nix
    ../../modules/home/apps.nix
  ];
}
