{ config, lib, ... }:
{
  config = lib.mkIf (config.my.desktopRuntime.sessions ? niri) {
    wayland.windowManager.niri = {
      enable = true;
      # NixOS owns the session units and portals; HM validates the KDL at build time.
      systemd.enable = false;
      portalPackage = null;
      settings = {
        input = {
          keyboard = {
            xkb.layout = "us";
            numlock = { };
          };
          touchpad = {
            tap = { };
            natural-scroll = { };
            dwt = { };
          };
        };
        cursor = lib.mkIf config.home.pointerCursor.enable {
          xcursor-theme = config.home.pointerCursor.name;
          xcursor-size = config.home.pointerCursor.size;
        };
        layout = {
          gaps = 0;
          center-focused-column = "on-overflow";
          default-column-width.proportion = 0.5;
          preset-column-widths._children = map (p: { proportion = p; }) [
            0.33333
            0.5
            0.66667
          ];
          focus-ring = {
            width = 2;
            active-color = "#7aa2f7";
            inactive-color = "#414868";
          };
          border.off = { };
        };
        prefer-no-csd = { };
        screenshot-path = "${config.xdg.userDirs.pictures}/Screenshots/Screenshot-%Y-%m-%d-%H-%M-%S.png";
        _children = map (n: { workspace._args = [ (toString n) ]; }) (lib.range 1 9);
      };
    };
  };
}
