{ username, ... }:
{
  imports = [ ../../modules/home/apps ];

  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    stateVersion = "25.11";
  };

  targets.genericLinux.enable = true;
  programs.home-manager.enable = true;

  my.apps = {
    gh.enable = true;
    yazi.enable = true;
  };
}
