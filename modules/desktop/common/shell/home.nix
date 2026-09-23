{
  config,
  osConfig,
  lib,
  ...
}:
let
  desktops = [
    "niri"
    "hyprland"
  ];
  selected =
    desktop:
    if osConfig.my.desktop.${desktop}.enable then osConfig.my.desktop.${desktop}.shell else "none";
  active = lib.filter (desktop: selected desktop != "none") desktops;
  executable =
    shell:
    lib.getExe (
      if shell == "dms" then
        config.programs.dank-material-shell.package
      else
        config.programs.noctalia.package
    );
  commands =
    shell:
    let
      exe = executable shell;
      ipc = target: [
        exe
        "ipc"
        "call"
        target
        "toggle"
      ];
      panel = name: [
        exe
        "msg"
        "panel-toggle"
        name
      ];
    in
    if shell == "dms" then
      {
        R = ipc "spotlight";
        D = ipc "clipboard";
        Escape = ipc "powermenu";
      }
    else
      {
        R = panel "launcher";
        D = panel "clipboard";
        Escape = panel "session";
      };
in
{
  programs.noctalia = lib.mkIf (lib.any (desktop: selected desktop == "noctalia") desktops) {
    enable = true;
    # Bind startup to the selected compositor, not graphical-session.target.
    systemd.enable = false;
    settings.theme = {
      mode = "dark";
      source = "builtin";
      builtin = "Catppuccin";
    };
  };

  systemd.user.services = lib.listToAttrs (
    map (
      desktop:
      let
        shell = selected desktop;
        target = if desktop == "niri" then "niri.service" else "hyprland-session.target";
      in
      lib.nameValuePair "${shell}-${desktop}" {
        Unit = {
          Description = "${shell} shell for ${desktop}";
          PartOf = [ target ];
          After = [ target ];
        };
        Service = {
          ExecStart = executable shell + lib.optionalString (shell == "dms") " run --session";
          Restart = "on-failure";
        }
        // lib.optionalAttrs (shell == "dms") {
          RestartForceExitStatus = "TEMPFAIL";
          SuccessExitStatus = "TEMPFAIL";
        };
        Install.WantedBy = [ target ];
      }
    ) active
  );

  wayland.windowManager.niri.settings.binds = lib.mkIf (selected "niri" != "none") (
    lib.mapAttrs' (key: command: lib.nameValuePair "Mod+${key}" { spawn = command; }) (
      commands (selected "niri")
    )
  );
  wayland.windowManager.hyprland.settings.bind = lib.mkIf (selected "hyprland" != "none") (
    lib.mapAttrsToList (key: command: {
      _args = [
        "SUPER + ${key}"
        (lib.generators.mkLuaInline "hl.dsp.exec_cmd(${
          lib.generators.toLua { } (lib.escapeShellArgs command)
        })")
      ];
    }) (commands (selected "hyprland"))
  );
}
