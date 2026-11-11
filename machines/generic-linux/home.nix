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

  my.editors = {
    nixvim.enable = true;
    emacs.enable = false;
    vscode.enable = false;
  };

  my.shell = {
    # Manage configuration and plugins; install Zsh through the host distribution.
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
  my.home.baseTools.enable = false;
  my.home.xdg.enable = false;
  my.fonts.maple.enable = false;
  my.fonts.cjk.enable = false;
  my.desktop = {
    # Configure host-installed compositors; these switches do not install them.
    # Override hostCommands.hyprctl / hostCommands.niri if not under /usr/bin.
    sessions.hyprland = {
      enable = false;
      profile = "noctalia";
    };
    sessions.niri = {
      enable = false;
      profile = "noctalia";
    };
    profiles = {
      classic = {
        preset = "standalone";
        providers.screenshot = "grim";
        componentSettings.waybar.autostart = true;
      };
      noctalia.preset = "noctalia";
      dms.preset = "dms";
    };
    # Automatically selected when a desktop profile uses Thunar.
    # Set thunar.enable explicitly to install it without a desktop profile.
    fcitx.enable = false;
    theme.enable = false;
    cursor.enable = false;
    # User settings only; install the XFCE session through the host distribution.
    xfce.enable = false;
  };

  my.network.wireguardTools.enable = false;
  my.secrets.sshIdentity = {
    enable = false;
    # source = "/absolute/path/to/existing/ssh_key";
    # publicKey = "ssh-ed25519 ...";
  };

  my.apps = {
    gh.enable = true;
    yazi.enable = true;
    # GUI clients only; libvirt and Bluetooth services belong to the host.
    virtManager.enable = false;
    blueman.enable = false;
  };
}
