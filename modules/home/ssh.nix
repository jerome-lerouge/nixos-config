# SSH : agent et configuration du client.
{
  # Agent OpenSSH en session utilisateur. Seul agent du poste :
  # l'agent GNOME (gcr) est désactivé dans modules/nixos/gnome.nix.
  services.ssh-agent.enable = true;

  # Configuration du client SSH (~/.ssh/config), générée par Home Manager.
  programs.ssh = {
    enable = true;
    # Pas de valeurs par défaut implicites : le fichier ne contient que ce qui suit.
    enableDefaultConfig = false;
    settings."github.com" = {
      HostName = "github.com";
      User = "git";
      IdentityFile = "~/.ssh/github_ed25519";
      # Charge la clé dans l'agent à la première utilisation (phrase demandée une fois par session).
      AddKeysToAgent = "yes";
    };
  };
}
