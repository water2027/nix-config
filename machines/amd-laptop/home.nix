{ osConfig, lib, ... }:
{
  wayland.windowManager.niri.settings._children = lib.mkIf osConfig.my.desktop.niri.enable [
    {
      output = {
        _args = [ "eDP-1" ];
        scale = 1.6;
      };
    }
  ];
  # Device-specific values only. Select features in configuration.nix.
  wayland.windowManager.hyprland.settings.monitor.scale =
    lib.mkIf osConfig.my.desktop.hyprland.enable 1.6;
  programs.waybar.settings.mainBar.output = lib.mkIf osConfig.my.desktop.waybar.enable [
    "eDP-1"
    "Virtual-1"
  ];
  xdg.mimeApps.defaultApplications = lib.mkIf osConfig.my.apps.firefox.enable {
    "x-scheme-handler/clash" = "clash-verge.desktop";
    "x-scheme-handler/clash-verge" = "clash-verge.desktop";
  };
}
