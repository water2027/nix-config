{ lib }:
let
  b = modifiers: key: action: { inherit modifiers key action; };
in
{
  close = b [ "Mod" ] "C" "window.close";
  left = b [ "Mod" ] "H" "window.left";
  right = b [ "Mod" ] "L" "window.right";
  up = b [ "Mod" ] "K" "window.up";
  down = b [ "Mod" ] "J" "window.down";
  float = b [ "Mod" ] "V" "window.float";
  fullscreen = b [ "Mod" ] "F" "window.fullscreen";
  narrow = b [ "Mod" "Shift" ] "H" "hyprland.narrow";
  widen = b [ "Mod" "Shift" ] "L" "hyprland.widen";
  drag = b [ "Mod" ] "mouse:272" "hyprland.drag" // {
    mouse = true;
  };
  resize = b [ "Mod" ] "mouse:273" "hyprland.resize" // {
    mouse = true;
  };
  panel = b [ "Mod" ] "O" "panel.toggle";
  # Scratchpad: SUPER+0 toggles the special workspace, SUPER+SHIFT+0 sends the
  # focused window there without following it.
  specialWorkspace = b [ "Mod" ] "0" "workspace.special";
  moveToSpecialWorkspace = b [ "Mod" "Shift" ] "0" "workspace.move.special";
}
// lib.mergeAttrsList (
  map (n: {
    "workspace${toString n}" = b [ "Mod" ] (toString n) "workspace.${toString n}";
    "moveWorkspace${toString n}" = b [ "Mod" "Shift" ] (toString n) "workspace.move.${toString n}";
  }) (lib.range 1 5)
)
