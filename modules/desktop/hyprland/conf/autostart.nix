{
  config,
  lib,
  osConfig,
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
                  "${
                    lib.escapeShellArg (if osConfig == null then config.my.desktop.hostCommands.hyprctl else "hyprctl")
                  } setcursor ${lib.escapeShellArg config.home.pointerCursor.name} ${toString config.home.pointerCursor.size}"
              })
            ''}
          end
        '')
      ];
    };
  };
}
