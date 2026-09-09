{ lib, ... }:
{
  wayland.windowManager.hyprland.settings = {
    config = {
      # XWayland specific settings.
      xwayland = {
        force_zero_scaling = true;
      };
    };

    monitor = {
      output = "";
      mode = "preferred";
      position = "auto";
      scale = lib.mkDefault 1;
    };
  };
}
