let
  app = key: action: {
    modifiers = [ "Mod" ];
    inherit key action;
  };
  media = key: action: {
    inherit key action;
    allowWhenLocked = true;
  };
  repeated = key: action: media key action // { repeat = true; };
in
{
  screenshot = {
    key = "Print";
    action = "screenshot.region";
  };
  screenshotWindow = app "Print" "screenshot.window" // {
    modifiers = [ "Alt" ];
  };
  screenshotScreen = app "Print" "screenshot.fullscreen" // {
    modifiers = [ "Ctrl" ];
  };
  launcher = app "R" "launcher.toggle";
  tray = app "T" "launcher.tray";
  clipboard = app "D" "clipboard.toggle";
  terminal = app "Q" "terminal.open";
  fileManager = app "E" "fileManager.open";
  powerMenu = app "Escape" "powerMenu.toggle";
  wallpaper = app "P" "wallpaper.pick";
  randomWallpaper = app "P" "wallpaper.random" // {
    modifiers = [
      "Mod"
      "Shift"
    ];
  };
  volumeUp = repeated "XF86AudioRaiseVolume" "audio.raise";
  volumeDown = repeated "XF86AudioLowerVolume" "audio.lower";
  mute = repeated "XF86AudioMute" "audio.mute";
  micMute = repeated "XF86AudioMicMute" "audio.micMute";
  brightnessUp = repeated "XF86MonBrightnessUp" "brightness.raise";
  brightnessDown = repeated "XF86MonBrightnessDown" "brightness.lower";
  play = media "XF86AudioPlay" "media.playPause";
  pause = media "XF86AudioPause" "media.playPause";
  next = media "XF86AudioNext" "media.next";
  previous = media "XF86AudioPrev" "media.previous";
}
