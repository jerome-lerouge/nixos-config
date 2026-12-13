# Applications graphiques et multimédia.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    bottles # applications Windows (Wine)
    gimp
    cliamp # remplace qbz (Qobuz), qui n'est plus disponible
  ];
}
