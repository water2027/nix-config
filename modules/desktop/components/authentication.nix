{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf (builtins.elem "hyprpolkitagent" config.my.desktopRuntime.usedComponents) {
    my.desktopRuntime.components.hyprpolkitagent = _: {
      services.daemon.serviceConfig = {
        ExecStart = "${pkgs.hyprpolkitagent}/libexec/hyprpolkitagent";
        Restart = "on-failure";
      };
    };
  };
}
