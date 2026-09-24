{ config, lib, ... }:
{
  imports =
    map
      (
        path:
        (
          {
            config,
            lib,
            pkgs,
            osConfig,
            ...
          }@args:
          {
            config = lib.mkIf config.wayland.windowManager.hyprland.enable (
              let
                module = import path;
              in
              if builtins.isFunction module then module args else module
            );
          }
        )
      )
      [
        ./conf/autostart.nix
        ./conf/animations.nix
        ./conf/environment.nix
        ./conf/input.nix
        ./conf/monitor.nix
        ./conf/workspace.nix
        ./conf/window.nix
        ./conf/windowrule.nix
        ./conf/layout.nix
        ./conf/misc.nix

      ];
  config = lib.mkIf (config.my.desktopRuntime.sessions ? hyprland) {
    wayland.windowManager.hyprland = {
      enable = true;
      systemd.enable = true;
      configType = "lua";
      settings = {
        env = [
          {
            _args = [
              "XDG_CURRENT_DESKTOP"
              "Hyprland"
            ];
          }
          {
            _args = [
              "XDG_SESSION_TYPE"
              "wayland"
            ];
          }
          {
            _args = [
              "XDG_SESSION_DESKTOP"
              "Hyprland"
            ];
          }
          {
            _args = [
              "QT_QPA_PLATFORM"
              "wayland;xcb"
            ];
          }
          {
            _args = [
              "GDK_BACKEND"
              "wayland,x11,*"
            ];
          }
        ];
      };
    };
  };
}
