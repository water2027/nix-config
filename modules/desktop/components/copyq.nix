{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf (builtins.elem "copyq" config.my.desktopRuntime.usedComponents) {
    home.packages = [ pkgs.copyq ];
    my.desktopRuntime.components.copyq = _: {
      actions."clipboard.toggle" = [
        (lib.getExe pkgs.copyq)
        "toggle"
      ];
      services.daemon.serviceConfig = {
        ExecStart = lib.getExe pkgs.copyq;
        Restart = "on-failure";
      };
    };
  };
}
