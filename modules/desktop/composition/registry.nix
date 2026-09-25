let
  component = capabilities: {
    inherit capabilities;
    supportedWms = null; # Protocol-independent components accept future adapters.
    exclusiveResources = [ ];
  };
  shell =
    component [
      "launcher"
      "clipboard"
      "powerMenu"
      "wallpaper"
      "lock"
      "idle"
      "panel"
    ]
    // {
      requiresPanel = true;
      requiredCapabilities = [
        "clipboard"
        "wallpaper"
        "lock"
        "idle"
      ];
      exclusiveResources = [
        "clipboard"
        "wallpaper"
        "lock"
        "idle"
        "notifications"
        "polkit"
      ];
    };
in
{
  fuzzel = component [ "launcher" ];
  kitty = component [ "terminal" ];
  thunar = component [ "fileManager" ];
  wpctl = component [ "audio" ];
  brightnessctl = component [ "brightness" ];
  playerctl = component [ "media" ];
  copyq = component [ "clipboard" ] // {
    exclusiveResources = [ "clipboard" ];
  };
  awww = component [ "wallpaper" ] // {
    exclusiveResources = [ "wallpaper" ];
  };
  hyprlock = component [ "lock" ] // {
    exclusiveResources = [ "lock" ];
  };
  hypridle = component [ "idle" ] // {
    exclusiveResources = [ "idle" ];
    requires = [ "lock" ];
  };
  hyprpolkitagent = component [ "authentication" ] // {
    exclusiveResources = [ "polkit" ];
  };
  niri = component [ "screenshot" ] // {
    supportedWms = [ "niri" ];
    defaultForWms = [ "niri" ];
  };
  grim = component [ "screenshot" ] // {
    supportedWms = [ "hyprland" ];
  };
  wlogout = component [ "powerMenu" ];
  waybar = component [ "panel" ] // {
    configurable = true;
    perSessionSettings = true;
    supportedWms = [
      "hyprland"
      "niri"
    ];
    validSettings =
      settings:
      builtins.removeAttrs settings [ "autostart" ] == { }
      && builtins.isBool (settings.autostart or false);
  };
  wayle = component [ "panel" ] // {
    supportedWms = [ "hyprland" ];
    exclusiveResources = [ "notifications" ];
  };
  dms = shell;
  noctalia = shell // {
    capabilities = shell.capabilities ++ [ "screenshot" ];
  };
}
