{
  lib,
  pkgs,
  commands ? { },
}:
let
  hyprctl = commands.hyprctl or "${pkgs.hyprland}/bin/hyprctl";
  nativeActions = {
    "window.close" = "hl.dsp.window.close()";
    "window.left" = ''hl.dsp.focus({ direction = "l" })'';
    "window.right" = ''hl.dsp.focus({ direction = "r" })'';
    "window.up" = ''hl.dsp.focus({ direction = "u" })'';
    "window.down" = ''hl.dsp.focus({ direction = "d" })'';
    "window.float" = ''hl.dsp.window.float({ action = "toggle" })'';
    "window.fullscreen" =
      ''hl.dsp.window.fullscreen_state({ internal = 2, client = 0, action = "toggle" })'';
    "hyprland.narrow" = ''hl.dsp.layout("colresize -0.05")'';
    "hyprland.widen" = ''hl.dsp.layout("colresize +0.05")'';
    "hyprland.drag" = "hl.dsp.window.drag()";
    "hyprland.resize" = "hl.dsp.window.resize()";
  }
  // lib.mergeAttrsList (
    map (n: {
      "workspace.${toString n}" = ''hl.dsp.focus({ workspace = "${toString n}" })'';
      "workspace.move.${toString n}" =
        ''hl.dsp.window.move({ workspace = "${toString n}", follow = false })'';
    }) (lib.range 1 5)
  )
  // {
    "workspace.special" = ''hl.dsp.workspace.toggle_special("magic")'';
    "workspace.move.special" = ''hl.dsp.window.move({ workspace = "special:magic", follow = false })'';
  };
in
{
  inherit nativeActions;
  applyBindings = bindings: { wayland.windowManager.hyprland.settings.bind = bindings; };
  anchor = "hyprland-session.target";
  anchorKind = "target";
  sessionActions = {
    # Preserve the existing workaround for the interactive exit dispatcher.
    "session.logout" =
      if commands ? hyprctl then
        [
          "${pkgs.procps}/bin/pkill"
          "-x"
          "Hyprland"
        ]
      else
        [
          "${pkgs.procps}/bin/pkill"
          "-TERM"
          "-f"
          "${pkgs.hyprland}/bin/Hyprland"
        ];
    "session.displayOff" = [
      hyprctl
      "dispatch"
      "dpms"
      "off"
    ];
    "session.displayOn" = [
      hyprctl
      "dispatch"
      "dpms"
      "on"
    ];
  };
  bindingErrors =
    bindings:
    lib.concatLists (
      lib.mapAttrsToList (
        id: b: lib.optional (!b.allowInhibiting) "${id}: Hyprland does not support allowInhibiting=false"
      ) bindings
    );
  renderBindings =
    {
      bindings,
      actions,
      nativeActions,
    }:
    lib.mapAttrsToList (_: b: {
      _args = [
        (lib.concatStringsSep " + " (
          (map (m: if m == "Mod" then "SUPER" else lib.toUpper m) b.modifiers) ++ [ b.key ]
        ))
        (lib.generators.mkLuaInline (
          if builtins.hasAttr b.action actions then
            "hl.dsp.exec_cmd(${lib.generators.toLua { } (lib.escapeShellArgs actions.${b.action})})"
          else
            nativeActions.${b.action}
        ))
        {
          locked = b.allowWhenLocked;
          repeating = b.repeat;
          release = b.trigger == "release";
          mouse = b.mouse;
        }
      ];
    }) bindings;
}
