{
  config,
  osConfig,
  lib,
  pkgs,
  ...
}:
let
  spawn = command: { spawn = command; };
  action = name: { ${name} = { }; };
  workspaceBinds = lib.mergeAttrsList (
    map (n: {
      "Mod+${toString n}".focus-workspace = toString n;
      "Mod+Shift+${toString n}".move-window-to-workspace = toString n;
    }) (lib.range 1 5)
  );
in
{
  home.packages = with pkgs; [
    fuzzel
    brightnessctl
    playerctl
    wl-clipboard
  ];
  wayland.windowManager.niri = {
    enable = true;
    # NixOS owns the session units and portals; HM validates the KDL at build time.
    systemd.enable = false;
    portalPackage = null;
    settings = {
      input = {
        keyboard = {
          xkb.layout = "us";
          numlock = { };
        };
        touchpad = {
          tap = { };
          natural-scroll = { };
          dwt = { };
        };
      };
      cursor = lib.mkIf config.home.pointerCursor.enable {
        xcursor-theme = config.home.pointerCursor.name;
        xcursor-size = config.home.pointerCursor.size;
      };
      layout = {
        gaps = 0;
        center-focused-column = "on-overflow";
        default-column-width.proportion = 0.5;
        preset-column-widths._children = map (p: { proportion = p; }) [
          0.33333
          0.5
          0.66667
        ];
        focus-ring = {
          width = 2;
          active-color = "#7aa2f7";
          inactive-color = "#414868";
        };
        border.off = { };
      };
      prefer-no-csd = { };
      screenshot-path = "${config.xdg.userDirs.pictures}/Screenshots/Screenshot-%Y-%m-%d-%H-%M-%S.png";
      _children = map (n: { workspace._args = [ (toString n) ]; }) (lib.range 1 9);
      binds =
        workspaceBinds
        // {
          "Mod+R" = lib.mkDefault (spawn [ "${pkgs.fuzzel}/bin/fuzzel" ]);
          "Mod+C" = action "close-window";
          "Mod+H" = action "focus-column-left";
          "Mod+L" = action "focus-column-right";
          "Mod+J" = action "focus-window-down";
          "Mod+K" = action "focus-window-up";
          "Mod+Ctrl+H" = action "move-column-left";
          "Mod+Ctrl+L" = action "move-column-right";
          "Mod+Ctrl+J" = action "move-window-down";
          "Mod+Ctrl+K" = action "move-window-up";
          "Mod+Shift+H".set-column-width = "-5%";
          "Mod+Shift+L".set-column-width = "+5%";
          "Mod+Page_Up" = action "focus-workspace-up";
          "Mod+Page_Down" = action "focus-workspace-down";
          "Mod+Tab" = action "focus-workspace-previous";
          "Mod+F" = action "fullscreen-window";
          "Mod+M" = action "maximize-column";
          "Mod+V" = action "toggle-window-floating";
          "Mod+O" = action "toggle-overview";
          "Mod+BracketLeft" = action "consume-or-expel-window-left";
          "Mod+BracketRight" = action "consume-or-expel-window-right";
          "Mod+Shift+E" = action "quit";
          "Mod+Shift+Slash" = action "show-hotkey-overlay";
          "Mod+Ctrl+Escape" = (action "toggle-keyboard-shortcuts-inhibit") // {
            _props.allow-inhibiting = false;
          };
          "Print" = action "screenshot";
          "Alt+Print" = action "screenshot-window";
          "Ctrl+Print" = action "screenshot-screen";
          "XF86AudioRaiseVolume" = spawn [
            "${pkgs.wireplumber}/bin/wpctl"
            "set-volume"
            "-l"
            "1"
            "@DEFAULT_AUDIO_SINK@"
            "5%+"
          ];
          "XF86AudioLowerVolume" = spawn [
            "${pkgs.wireplumber}/bin/wpctl"
            "set-volume"
            "@DEFAULT_AUDIO_SINK@"
            "5%-"
          ];
          "XF86AudioMute" = spawn [
            "${pkgs.wireplumber}/bin/wpctl"
            "set-mute"
            "@DEFAULT_AUDIO_SINK@"
            "toggle"
          ];
          "XF86AudioMicMute" = spawn [
            "${pkgs.wireplumber}/bin/wpctl"
            "set-mute"
            "@DEFAULT_AUDIO_SOURCE@"
            "toggle"
          ];
          "XF86AudioPlay" = spawn [
            "${pkgs.playerctl}/bin/playerctl"
            "play-pause"
          ];
          "XF86AudioPause" = spawn [
            "${pkgs.playerctl}/bin/playerctl"
            "play-pause"
          ];
          "XF86AudioNext" = spawn [
            "${pkgs.playerctl}/bin/playerctl"
            "next"
          ];
          "XF86AudioPrev" = spawn [
            "${pkgs.playerctl}/bin/playerctl"
            "previous"
          ];
          "XF86MonBrightnessUp" = spawn [
            "${pkgs.brightnessctl}/bin/brightnessctl"
            "set"
            "+5%"
          ];
          "XF86MonBrightnessDown" = spawn [
            "${pkgs.brightnessctl}/bin/brightnessctl"
            "--min-value=1"
            "set"
            "5%-"
          ];
        }
        // lib.optionalAttrs osConfig.my.desktop.thunar.enable {
          "Mod+E" = spawn [ "${pkgs.thunar}/bin/thunar" ];
        }
        // lib.optionalAttrs config.programs.kitty.enable {
          "Mod+Q" = spawn [ "${pkgs.kitty}/bin/kitty" ];
        };
    };
  };
}
