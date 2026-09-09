{ config, ... }:
{
  wayland.windowManager.hyprland.settings = {
    env =
      (
        if config.gtk.enable && config.gtk.theme != null then
          [
            {
              _args = [
                "GTK_THEME"
                config.gtk.theme.name
              ];
            }
          ]
        else
          [ ]
      )
      ++ (
        if config.home.pointerCursor.enable then
          [
            {
              _args = [
                "XCURSOR_THEME"
                config.home.pointerCursor.name
              ];
            }
            {
              _args = [
                "XCURSOR_SIZE"
                (toString config.home.pointerCursor.size)
              ];
            }
            {
              _args = [
                "HYPRCURSOR_SIZE"
                (toString config.home.pointerCursor.size)
              ];
            }
          ]
        else
          [ ]
      )
      ++ [
        {
          _args = [
            "HYPRLAND_INTERACTIVE_SCREENSHOT_SAVEDIR"
            "${config.home.homeDirectory}/Pictures/Screenshots/"
          ];
        }
      ];
  };
}
