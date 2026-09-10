{
  config,
  lib,
  pkgs,
  ...
}:
let
  dms = lib.getExe config.programs.dank-material-shell.package;
  ipc = target: method: {
    spawn = [
      dms
      "ipc"
      "call"
      target
      method
    ];
  };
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
  programs.dank-material-shell = {
    enable = true;
    systemd = {
      enable = true;
      target = "niri.service";
    };
    enableCalendarEvents = false;
  };
  # Seed once: DMS can subsequently save changes made in its settings UI.
  home.activation.seedDmsSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -e "${config.xdg.configHome}/DankMaterialShell/settings.json" ]; then
      run mkdir -p "${config.xdg.configHome}/DankMaterialShell"
      run install -m 600 ${initialSettings} "${config.xdg.configHome}/DankMaterialShell/settings.json"
    fi
  '';
  wayland.windowManager.niri.settings.binds = {
    "Mod+R" = ipc "spotlight" "toggle";
    "Mod+D" = ipc "clipboard" "toggle";
    "Mod+Alt+L" = ipc "lock" "lock";
    "Mod+X" = ipc "powermenu" "toggle";
  };
}
