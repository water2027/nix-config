{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf (builtins.elem "hypridle" config.my.desktopRuntime.usedComponents) {
    my.desktopRuntime.components.hypridle =
      {
        actions,
        sessionActions,
        session,
        ...
      }:
      let
        command = lib.escapeShellArgs;
        settings = pkgs.writeText "hypridle-${session}.conf" ''
          general {
            lock_cmd = ${command actions.lock}
            before_sleep_cmd = ${pkgs.systemd}/bin/loginctl lock-session
            after_sleep_cmd = ${command sessionActions."session.displayOn"}
          }
          listener {
            timeout = 600
            on-timeout = ${pkgs.systemd}/bin/loginctl lock-session
          }
          listener {
            timeout = 900
            on-timeout = ${command sessionActions."session.displayOff"}
            on-resume = ${command sessionActions."session.displayOn"}
          }
        '';
      in
      {
        services.daemon.serviceConfig = {
          ExecStart = "${lib.getExe pkgs.hypridle} -c ${settings}";
          Restart = "on-failure";
        };
      };
  };
}
