{ config, lib, pkgs, ... }:

let
  randomWallpaper = pkgs.writeShellApplication {
    name = "random-wallpaper";
    runtimeInputs = [
      pkgs.awww
      pkgs.findutils
      pkgs.libnotify
    ];
    text = builtins.readFile ./random-wallpaper.sh;
  };
  initialWallpaper = pkgs.writeShellApplication {
    name = "initial-wallpaper";
    runtimeInputs = [
      pkgs.awww
      pkgs.coreutils
      pkgs.libnotify
      randomWallpaper
    ];
    text = builtins.readFile ./initial-wallpaper.sh;
  };
  wallpaperPicker = pkgs.writeShellApplication {
    name = "wallpaper-picker";
    runtimeInputs = [
      pkgs.awww
      pkgs.coreutils
      pkgs.findutils
      pkgs.libnotify
      pkgs.rofi
    ];
    text = builtins.readFile ./wallpaper-picker.sh;
  };
in
{
  config = lib.mkIf (builtins.elem "awww" config.my.desktopRuntime.usedComponents) {
  home.packages = [
    pkgs.awww
    randomWallpaper
    wallpaperPicker
  ];

  xdg.configFile."rofi/wallpaper-picker.rasi".text = ''
    configuration {
      show-icons: true;
    }

    window {
      width: 72%;
      height: 72%;
      padding: 16px;
    }

    listview {
      columns: 4;
      lines: 3;
      flow: horizontal;
      spacing: 12px;
    }

    element {
      orientation: vertical;
      padding: 10px;
      spacing: 8px;
      border: 3px;
      border-color: transparent;
      border-radius: 10px;
      background-color: transparent;
    }

    element selected.normal {
      border-color: #7aa2f7;
      background-color: #7aa2f744;
    }

    element-icon {
      size: 12em;
      horizontal-align: 0.5;
      border: 3px;
      border-color: transparent;
      border-radius: 8px;
    }

    element-icon selected.normal {
      border-color: #7aa2f7;
    }

    element-text {
      horizontal-align: 0.5;
      padding: 6px;
      border-radius: 6px;
    }

    element-text selected.normal {
      background-color: #7aa2f7;
      text-color: #1a1b26;
    }
  '';

  my.desktopRuntime.components.awww = _: {
    actions = {
      "wallpaper.pick" = [ (lib.getExe wallpaperPicker) ];
      "wallpaper.random" = [ (lib.getExe randomWallpaper) ];
    };
    services = {
      daemon.serviceConfig = { ExecStart = lib.getExe' pkgs.awww "awww-daemon"; Restart = "on-failure"; };
      wallpaper = {
        after = [ "daemon" ]; requires = [ "daemon" ];
        serviceConfig = { Type = "oneshot"; ExecStart = lib.getExe initialWallpaper; };
      };
    };
  };
  };
}
