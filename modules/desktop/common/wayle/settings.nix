{
  hyprlandBin,
  pkill,
  tomatEnabled,
}:

{
  bar = {
    background-opacity = 90;
    layout = [
      {
        center = [
        ];
        left = [
          "hyprland-workspaces"
          "systray"
        ];
        monitor = "*";
        right = (if tomatEnabled then [ "custom-tomat" ] else [ ]) ++ [
          "battery"
          "bluetooth"
          "network"
          "clock"
          "volume"
          "notifications"
          "dashboard"
        ];
        show = true;
      }
    ];
  };
  general = {
    font-mono = "Maple Mono NF CN";
  };
  modules = {
    custom =
      if tomatEnabled then
        [
          {
            id = "tomat";
            command = "tomat status -o plain";
            mode = "poll";
            "interval-ms" = 1000;
            "restart-policy" = "never";
            "restart-interval-ms" = 1000;
            format = "{{ output }}";
            "hide-if-empty" = false;
            "icon-name" = "";
            "icon-show" = false;
            "icon-color" = "auto";
            "icon-bg-color" = "auto";
            "label-show" = true;
            "label-color" = "auto";
            "label-max-length" = 0;
            "button-bg-color" = "bg-surface-elevated";
            "border-show" = false;
            "border-color" = "auto";
            "left-click" = "tomat toggle";
            "right-click" = "tomat skip";
            "middle-click" = "tomat stop";
            "scroll-up" = "";
            "scroll-down" = "";
          }
        ]
      else
        [ ];
    dashboard = {
      dropdown-logout-command = "${pkill} -TERM -f '${hyprlandBin}/Hyprland'";
    };
    hyprland-workspaces = {
      min-workspace-count = 5;
    };
    volume = {
      "scroll-up" = "wayle audio output-volume +5";
      "scroll-down" = "wayle audio output-volume -5";
    };
    weather = {
      time-format = "24h";
    };
    window-title = {
      label-max-length = 25;
    };
  };
  styling = {
    palette = {
      bg = "#16161e";
      blue = "#7dcfff";
      elevated = "#292e42";
      fg = "#c0caf5";
      fg-muted = "#a9b1d6";
      green = "#9ece6a";
      primary = "#7aa2f7";
      red = "#f7768e";
      surface = "#1a1b26";
      yellow = "#e0af68";
    };
  };
  wallpaper = {
    engine-enabled = false;
  };
}
