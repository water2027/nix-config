{
  lib,
  pkgs,
  commands ? { },
}:
let
  action = name: { ${name} = { }; };
  nativeActions =
    lib.mapAttrs (_: action) {
      "window.close" = "close-window";
      "window.left" = "focus-column-left";
      "window.right" = "focus-column-right";
      "window.up" = "focus-window-up";
      "window.down" = "focus-window-down";
      "window.float" = "toggle-window-floating";
      "window.fullscreen" = "fullscreen-window";
      "niri.moveLeft" = "move-column-left";
      "niri.moveRight" = "move-column-right";
      "niri.moveUp" = "move-window-up";
      "niri.moveDown" = "move-window-down";
      "niri.workspaceUp" = "focus-workspace-up";
      "niri.workspaceDown" = "focus-workspace-down";
      "niri.previousWorkspace" = "focus-workspace-previous";
      "niri.maximize" = "maximize-column";
      "niri.overview" = "toggle-overview";
      "niri.consumeLeft" = "consume-or-expel-window-left";
      "niri.consumeRight" = "consume-or-expel-window-right";
      "niri.quit" = "quit";
      "niri.hotkeys" = "show-hotkey-overlay";
      "niri.inhibit" = "toggle-keyboard-shortcuts-inhibit";
      "niri.screenshot" = "screenshot";
      "niri.screenshotWindow" = "screenshot-window";
      "niri.screenshotScreen" = "screenshot-screen";
    }
    // {
      "niri.narrow".set-column-width = "-5%";
      "niri.widen".set-column-width = "+5%";
    }
    // lib.mergeAttrsList (
      map (n: {
        "workspace.${toString n}".focus-workspace = toString n;
        "workspace.move.${toString n}".move-window-to-workspace = toString n;
      }) (lib.range 1 5)
    );
in
{
  inherit nativeActions;
  applyBindings = bindings: { wayland.windowManager.niri.settings.binds = bindings; };
  anchor = "niri.service";
  anchorKind = "service";
  sessionActions =
    lib.mapAttrs
      (_: a: [
        (commands.niri or "${pkgs.niri}/bin/niri")
        "msg"
        "action"
        a
      ])
      {
        "screenshot.region" = "screenshot";
        "screenshot.window" = "screenshot-window";
        "screenshot.fullscreen" = "screenshot-screen";
        "session.logout" = "quit";
        "session.displayOff" = "power-off-monitors";
        "session.displayOn" = "power-on-monitors";
      };
  bindingErrors =
    bindings:
    lib.concatLists (
      lib.mapAttrsToList (
        id: b:
        lib.optional (b.trigger != "press") "${id}: this Niri version does not support release bindings"
        ++ lib.optional (
          b.allowWhenLocked && builtins.hasAttr b.action nativeActions
        ) "${id}: Niri permits allowWhenLocked only for spawn actions"
        ++ lib.optional b.mouse "${id}: mouse bindings are unsupported by this Niri adapter"
      ) bindings
    );
  renderBindings =
    {
      bindings,
      actions,
      nativeActions,
    }:
    lib.mapAttrs' (
      _: b:
      lib.nameValuePair (lib.concatStringsSep "+" (b.modifiers ++ [ b.key ])) (
        (
          if builtins.hasAttr b.action actions then
            { spawn = actions.${b.action}; }
          else
            nativeActions.${b.action}
        )
        // {
          _props = {
            repeat = b.repeat;
            allow-inhibiting = b.allowInhibiting;
          }
          // lib.optionalAttrs b.allowWhenLocked { allow-when-locked = true; };
        }
      )
    ) bindings;
}
