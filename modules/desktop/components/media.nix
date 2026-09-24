{
  config,
  lib,
  pkgs,
  ...
}:
let
  used = id: builtins.elem id config.my.desktopRuntime.usedComponents;
in
{
  config = lib.mkMerge [
    (lib.mkIf (used "wpctl") {
      home.packages = [ pkgs.pavucontrol ];
      my.desktopRuntime.components.wpctl = _: {
        actions =
          let
            exe = "${pkgs.wireplumber}/bin/wpctl";
          in
          {
            "audio.raise" = [
              exe
              "set-volume"
              "-l"
              "1"
              "@DEFAULT_AUDIO_SINK@"
              "5%+"
            ];
            "audio.lower" = [
              exe
              "set-volume"
              "@DEFAULT_AUDIO_SINK@"
              "5%-"
            ];
            "audio.mute" = [
              exe
              "set-mute"
              "@DEFAULT_AUDIO_SINK@"
              "toggle"
            ];
            "audio.micMute" = [
              exe
              "set-mute"
              "@DEFAULT_AUDIO_SOURCE@"
              "toggle"
            ];
            "audio.mixer" = [ (lib.getExe pkgs.pavucontrol) ];
          };
      };
    })
    (lib.mkIf (used "brightnessctl") {
      home.packages = [ pkgs.brightnessctl ];
      my.desktopRuntime.components.brightnessctl = _: {
        actions = {
          "brightness.raise" = [
            (lib.getExe pkgs.brightnessctl)
            "set"
            "5%+"
          ];
          "brightness.lower" = [
            (lib.getExe pkgs.brightnessctl)
            "--min-value=1"
            "set"
            "5%-"
          ];
        };
      };
    })
    (lib.mkIf (used "playerctl") {
      home.packages = [ pkgs.playerctl ];
      my.desktopRuntime.components.playerctl = _: {
        actions =
          lib.mapAttrs'
            (
              name: command:
              lib.nameValuePair "media.${name}" [
                (lib.getExe pkgs.playerctl)
                command
              ]
            )
            {
              playPause = "play-pause";
              next = "next";
              previous = "previous";
            };
      };
    })
  ];
}
