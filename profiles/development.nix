{ lib, ... }:
{
  my = {
    nix.settings.enable = lib.mkDefault true;
    system.tools.enable = lib.mkDefault true;
    home.tools.enable = lib.mkDefault true;
    home.manager.enable = lib.mkDefault true;
    security.pki.enable = lib.mkDefault true;
    shell = {
      zsh.enable = lib.mkDefault true;
      fzf.enable = lib.mkDefault true;
      starship.enable = lib.mkDefault true;
      zoxide.enable = lib.mkDefault true;
    };
    development = {
      node.enable = lib.mkDefault true;
      python.enable = lib.mkDefault true;
      direnv.enable = lib.mkDefault true;
    };
    apps.git.enable = lib.mkDefault true;
    apps.gh.enable = lib.mkDefault true;
    apps.kitty.enable = lib.mkDefault true;
    apps.yazi.enable = lib.mkDefault true;
    editors.nixvim.enable = lib.mkDefault true;
    fonts.maple.enable = lib.mkDefault true;
  };
}
