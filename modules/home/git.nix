# Git.
{
  programs.git = {
    enable = true;
    settings = {
      user.name = "Jérôme Lerouge";
      # Adresse « noreply » de GitHub : le dépôt est public, pas d'adresse personnelle.
      user.email = "3187253+jerome-lerouge@users.noreply.github.com";
      init.defaultBranch = "main";
    };
  };
}
