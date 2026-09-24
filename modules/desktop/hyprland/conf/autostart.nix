{
  config,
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
          end
        '')
      ];
    };
  };
}
