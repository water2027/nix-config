{
  config,
  lib,
  pkgs,
  ...
}:
let
  initialSettings = pkgs.writeText "dms-initial-settings.json" (
    builtins.toJSON {
      acLockTimeout = 600;
      batteryLockTimeout = 600;
      acMonitorTimeout = 900;
      batteryMonitorTimeout = 900;
      lockBeforeSuspend = true;
      loginctlLockIntegration = true;
      # Keep the existing GTK/terminal/compositor configurations managed by Nix.
      runDmsMatugenTemplates = false;
    }
  );
in
{
  config = lib.mkIf (builtins.elem "dms" config.my.desktopRuntime.usedComponents) {
  programs.dank-material-shell = {
    enable = true;
    # Services belong to the selected desktop session.
    systemd.enable = false;
    enableCalendarEvents = false;
  };
  # Seed once: DMS can subsequently save changes made in its settings UI.
  home.activation.seedDmsSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -e "${config.xdg.configHome}/DankMaterialShell/settings.json" ]; then
      run mkdir -p "${config.xdg.configHome}/DankMaterialShell"
      run install -m 600 ${initialSettings} "${config.xdg.configHome}/DankMaterialShell/settings.json"
    fi
  '';
  my.desktopRuntime.components.dms = _:
    let exe = lib.getExe config.programs.dank-material-shell.package;
        toggle = target: [ exe "ipc" "call" target "toggle" ];
    in {
      actions = {
        "launcher.toggle" = toggle "spotlight";
        "clipboard.toggle" = toggle "clipboard";
        "powerMenu.toggle" = toggle "powermenu";
        lock = [ exe "ipc" "call" "lock" "lock" ];
      };
      services.daemon.serviceConfig = {
        ExecStart = "${exe} run --session";
        Restart = "on-failure";
        RestartForceExitStatus = "TEMPFAIL";
        SuccessExitStatus = "TEMPFAIL";
      };
    };
  };
}
