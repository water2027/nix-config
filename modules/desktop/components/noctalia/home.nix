{ config, lib, pkgs, ... }:
let
  trayPicker = pkgs.writeShellApplication {
    name = "noctalia-tray-picker";
    runtimeInputs = [
      config.programs.noctalia.package
      pkgs.coreutils
      pkgs.gnugrep
      pkgs.systemd
    ];
    text = builtins.readFile ./tray-picker.sh;
  };
in
{
  config = lib.mkIf (builtins.elem "noctalia" config.my.desktopRuntime.usedComponents) {
    programs.noctalia = {
      enable = true;
      systemd.enable = false;
      settings.theme = {
        mode = "dark";
        source = "builtin";
        builtin = "Catppuccin";
      };
    };
    my.desktopRuntime.components.noctalia =
      _:
      let
        exe = lib.getExe config.programs.noctalia.package;
        panel = name: [
          exe
          "msg"
          "panel-toggle"
          name
        ];
      in
      {
        actions = {
          "screenshot.region" = [
            exe
            "msg"
            "screenshot-region"
          ];
          "screenshot.fullscreen" = [
            exe
            "msg"
            "screenshot-fullscreen"
          ];
          "screenshot.annotate" = [
            exe
            "msg"
            "screenshot-annotate"
          ];
          "launcher.toggle" = panel "launcher";
          "launcher.tray" = [ (lib.getExe trayPicker) ];
          "clipboard.toggle" = panel "clipboard";
          "powerMenu.toggle" = panel "session";
          lock = [
            exe
            "msg"
            "session"
            "lock"
          ];
        };
        services.daemon.serviceConfig = {
          ExecStart = exe;
          Restart = "on-failure";
        };
      };
  };
}
