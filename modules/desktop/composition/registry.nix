let
  component = capabilities: {
    inherit capabilities;
    supportedWms = [ "hyprland" "niri" ];
    exclusiveResources = [];
  };
  shell = component [ "launcher" "clipboard" "powerMenu" "wallpaper" "lock" "idle" "panel" ] // {
    requiredCapabilities = [ "clipboard" "wallpaper" "lock" "idle" ];
    exclusiveResources = [ "clipboard" "wallpaper" "lock" "idle" "notifications" ];
  };
in {
  fuzzel = component [ "launcher" ];
  kitty = component [ "terminal" ];
  thunar = component [ "fileManager" ];
  wpctl = component [ "audio" ];
  brightnessctl = component [ "brightness" ];
  playerctl = component [ "media" ];
  copyq = component [ "clipboard" ] // { exclusiveResources = [ "clipboard" ]; };
  awww = component [ "wallpaper" ] // { exclusiveResources = [ "wallpaper" ]; };
  hyprlock = component [ "lock" ] // { exclusiveResources = [ "lock" ]; };
  hypridle = component [ "idle" ] // { exclusiveResources = [ "idle" ]; requires = [ "lock" ]; };
  grim = component [ "screenshot" ];
  wlogout = component [ "powerMenu" ];
  waybar = component [ "panel" ] // { configurable = true; perSessionSettings = true; };
  wayle = component [ "panel" ] // { supportedWms = [ "hyprland" ]; exclusiveResources = [ "notifications" ]; };
  dms = shell;
  noctalia = shell;
}
