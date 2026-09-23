{
  config,
  osConfig,
  lib,
  ...
}:

{
  wayland.windowManager.hyprland.settings = {
    on = {
      _args = [
        "hyprland.start"
        (lib.generators.mkLuaInline ''
          function()
            ${lib.optionalString (config.home.pointerCursor.enable) ''
              hl.exec_cmd(${
                lib.generators.toLua { }
                  "hyprctl setcursor ${lib.escapeShellArg config.home.pointerCursor.name} ${toString config.home.pointerCursor.size}"
              })
            ''}
            ${lib.optionalString (osConfig.my.desktop.hyprland.shell == "none") ''
              hl.exec_cmd("copyq --start-server")
            ''}
            ${lib.optionalString osConfig.my.hardware.audio.enable ''
              hl.exec_cmd("systemctl --user start pipewire pipewire-pulse wireplumber")
            ''}
            hl.exec_cmd("systemctl --user start hyprpolkitagent")
          end
        '')
        # hl.exec_cmd("waybar")
        # hl.exec_cmd("blueman-applet")
      ];
    };
  };
}
