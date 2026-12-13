# Développement Elixir/Erlang, et bun (pour bunx, utilisé par l'alias gc).
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    beamPackages.elixir # `elixir` seul est déprécié au profit de beamPackages
    elixir-ls
    beamPackages.erlang # idem pour `erlang`
  ];

  programs.bun.enable = true;
}
