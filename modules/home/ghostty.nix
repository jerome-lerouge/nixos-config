# Terminal Ghostty.
{
  programs.ghostty = {
    enable = true;
    enableFishIntegration = true;
    installVimSyntax = true;
    settings = {
      window-decoration = true;
      font-size = 11;
    };
  };
}
