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
  programs.dank-material-shell = {
    enable = true;
    # Session-specific services are managed by common/shell/home.nix.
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
}
