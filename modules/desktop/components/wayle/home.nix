{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf (builtins.elem "wayle" config.my.desktopRuntime.usedComponents) {
    home.packages = [ pkgs.wayle ];
    xdg.configFile."wayle/styles/index.scss".source = ./styles/index.scss;
    xdg.configFile."wayle/config.toml".source = (pkgs.formats.toml { }).generate "wayle-config.toml" (
      import ./settings.nix {
        logoutCommand =
          lib.escapeShellArgs
            config.my.desktopRuntime.adapters.hyprland.sessionActions."session.logout";
        tomatEnabled = config.services.tomat.enable;
      }
    );
    my.desktopRuntime.components.wayle = _: {
      actions."panel.toggle" = [
        (lib.getExe pkgs.wayle)
        "panel"
        "toggle"
      ];
      services.daemon.serviceConfig = {
        ExecStart = "${lib.getExe pkgs.wayle} shell";
        Restart = "on-failure";
      };
    };
  };
}
