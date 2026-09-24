{ lib }:
let
  b = modifiers: key: action: {
    inherit modifiers key action;
    repeat = true;
  };
in
{
  close = b [ "Mod" ] "C" "window.close";
  left = b [ "Mod" ] "H" "window.left";
  right = b [ "Mod" ] "L" "window.right";
  up = b [ "Mod" ] "K" "window.up";
  down = b [ "Mod" ] "J" "window.down";
  float = b [ "Mod" ] "V" "window.float";
  fullscreen = b [ "Mod" ] "F" "window.fullscreen";
  narrow = b [ "Mod" "Shift" ] "H" "niri.narrow";
  widen = b [ "Mod" "Shift" ] "L" "niri.widen";
  moveLeft = b [ "Mod" "Ctrl" ] "H" "niri.moveLeft";
  moveRight = b [ "Mod" "Ctrl" ] "L" "niri.moveRight";
  moveUp = b [ "Mod" "Ctrl" ] "K" "niri.moveUp";
  moveDown = b [ "Mod" "Ctrl" ] "J" "niri.moveDown";
  workspaceUp = b [ "Mod" ] "Page_Up" "niri.workspaceUp";
  workspaceDown = b [ "Mod" ] "Page_Down" "niri.workspaceDown";
  previousWorkspace = b [ "Mod" ] "Tab" "niri.previousWorkspace";
  maximize = b [ "Mod" ] "M" "niri.maximize";
  overview = b [ "Mod" ] "O" "niri.overview";
  consumeLeft = b [ "Mod" ] "BracketLeft" "niri.consumeLeft";
  consumeRight = b [ "Mod" ] "BracketRight" "niri.consumeRight";
  quit = b [ "Mod" "Shift" ] "E" "niri.quit";
  hotkeys = b [ "Mod" "Shift" ] "Slash" "niri.hotkeys";
  inhibit = b [ "Mod" "Ctrl" ] "Escape" "niri.inhibit" // {
    allowInhibiting = false;
  };
  screenshot = b [ ] "Print" "niri.screenshot";
  screenshotWindow = b [ "Alt" ] "Print" "niri.screenshotWindow";
  screenshotScreen = b [ "Ctrl" ] "Print" "niri.screenshotScreen";
}
// lib.mergeAttrsList (
  map (n: {
    "workspace${toString n}" = b [ "Mod" ] (toString n) "workspace.${toString n}";
    "moveWorkspace${toString n}" = b [ "Mod" "Shift" ] (toString n) "workspace.move.${toString n}";
  }) (lib.range 1 5)
)
