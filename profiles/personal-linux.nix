{ lib, ... }:
{
  imports = [ ./development.nix ];
  my = {
    system.locale.enable = lib.mkDefault true;
    system.bubblewrap.enable = lib.mkDefault true;
    home.xdg.enable = lib.mkDefault true;
    development.nixLd.enable = lib.mkDefault true;
    development.nil.enable = lib.mkDefault true;
    editors.emacs.enable = lib.mkDefault true;
    apps = {
      ssh.enable = lib.mkDefault true;
      proxychains.enable = lib.mkDefault true;
      googleChrome.enable = lib.mkDefault true;
      firefox.enable = lib.mkDefault true;
      koodoReader.enable = lib.mkDefault true;
      translateShell.enable = lib.mkDefault true;
      obsidian.enable = lib.mkDefault true;
      # claudeCode.enable = lib.mkDefault true;
      codex.enable = lib.mkDefault true;
      dsh.enable = lib.mkDefault true;
      pi.enable = lib.mkDefault true;
      tomat.enable = lib.mkDefault true;
      media.enable = lib.mkDefault true;
    };
    desktop = {
      sessions.hyprland = {
        enable = lib.mkDefault true;
        profile = lib.mkDefault "classic";
      };
      profiles.classic = {
        preset = "standalone";
        providers.screenshot = "grim";
        panels = [
          "waybar"
          "wayle"
        ];
        componentSettings.waybar.autostart = false;
      };
      profiles.noctalia.preset = "noctalia";
      sddm.enable = lib.mkDefault true;
      fcitx.enable = lib.mkDefault true;
      theme.enable = lib.mkDefault true;
      cursor.enable = lib.mkDefault true;
      thunar.enable = lib.mkDefault true;
    };
    hardware = {
      bluetooth.enable = lib.mkDefault true;
      audio.enable = lib.mkDefault true;
      powerManagement.enable = lib.mkDefault true;
      keyd.enable = lib.mkDefault true;
    };
    fonts.cjk.enable = lib.mkDefault true;
    network = {
      networkmanager.enable = lib.mkDefault true;
      avahi.enable = lib.mkDefault true;
      openssh.enable = lib.mkDefault true;
    };
  };
}
