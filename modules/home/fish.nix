# fish : configuration personnelle (alias…).
# L'activation au niveau système est dans modules/nixos/fish.nix.
{
  programs.fish = {
    enable = true;
    shellAliases = {
      "lla" = "eza -lah --no-quotes --time-style long-iso"; # eza : modules/home/cli.nix
      "gc" = "bunx @google/gemini-cli"; # bun : modules/home/dev-elixir.nix
    };
  };
}
