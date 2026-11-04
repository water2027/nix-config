{ username, ... }:
{
  imports = [
    ../../modules/home/apps
    ../../modules/home/editors.nix
  ];

  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    stateVersion = "25.11";
  };

  targets.genericLinux.enable = true;
  programs.home-manager.enable = true;

  my.editors.nixvim.enable = true;

  my.apps = {
    gh.enable = true;
    yazi.enable = true;
  };
}
