{ username, ... }:
{
  imports = [
    ../../modules/home
  ];

  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    stateVersion = "25.11";
  };

  targets.genericLinux.enable = true;
  my.home.manager.enable = true;

  my.editors.nixvim.enable = true;

  # Optional user features; enable the ones needed on the target machine.
  my.editors.emacs.enable = false;
  my.editors.vscode.enable = false;
  my.shell = {
    zsh.enable = false;
    fzf.enable = false;
    starship.enable = false;
    zoxide.enable = false;
  };
  my.development = {
    node.enable = false;
    python.enable = false;
    nil.enable = false;
    direnv.enable = false;
  };
  my.home.tools.enable = false;
  my.home.xdg.enable = false;
  my.fonts.maple.enable = false;
  my.fonts.cjk.enable = false;
  my.desktop = {
    fcitx.enable = false;
    theme.enable = false;
    cursor.enable = false;
    # User settings only; install the XFCE session through the host distribution.
    xfce.enable = false;
  };

  my.apps = {
    gh.enable = true;
    yazi.enable = true;
  };
}
