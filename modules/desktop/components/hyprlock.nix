{
  config,
  lib,
  pkgs,
  ...
}:
let
  lock = pkgs.writeShellApplication {
    name = "desktop-lock";
    text = ''
      ${pkgs.procps}/bin/pgrep -x hyprlock >/dev/null && exit 0
      exec ${pkgs.hyprlock}/bin/hyprlock
    '';
  };
in
{
  config = lib.mkIf (builtins.elem "hyprlock" config.my.desktopRuntime.usedComponents) {
    home.packages = [ pkgs.hyprlock ];
    my.desktopRuntime.components.hyprlock = _: { actions.lock = [ (lib.getExe lock) ]; };
    xdg.configFile."hypr/hyprlock.conf".text = ''
      general {
        hide_cursor = true
      }

      background {
        monitor =
        color = rgba(12, 12, 12, 0.95)
      }

      input-field {
        monitor =
        size = 280, 54
        outline_thickness = 2
        dots_size = 0.22
        dots_spacing = 0.35
        dots_center = true
        outer_color = rgb(7aa2f7)
        inner_color = rgb(1a1b26)
        font_color = rgb(c0caf5)
        fade_on_empty = false
        placeholder_text = Password
        hide_input = false
        position = 0, -30
        halign = center
        valign = center
      }

      label {
        monitor =
        text = cmd[update:1000] date +"%H:%M"
        color = rgb(c0caf5)
        font_size = 64
        position = 0, 80
        halign = center
        valign = center
      }
    '';

  };
}
