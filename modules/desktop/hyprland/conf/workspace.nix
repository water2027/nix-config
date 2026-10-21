{
  wayland.windowManager.hyprland.settings = {
    # Keep the first five workspaces alive even when empty, so Noctalia's
    # workspace widget always shows at least five entries instead of only the
    # workspaces that currently contain windows.
    workspace_rule = [
      {
        workspace = "1";
        monitor = "eDP-1";
        persistent = true;
      }
      {
        workspace = "2";
        monitor = "eDP-1";
        persistent = true;
      }
      {
        workspace = "3";
        monitor = "eDP-1";
        persistent = true;
      }
      {
        workspace = "4";
        monitor = "eDP-1";
        persistent = true;
      }
      {
        workspace = "5";
        monitor = "eDP-1";
        persistent = true;
      }
      {
        workspace = "6";
        monitor = "eDP-1";
      }
      {
        workspace = "7";
        monitor = "eDP-1";
      }
      {
        workspace = "8";
        monitor = "eDP-1";
      }
      {
        workspace = "9";
        monitor = "eDP-1";
      }
      {
        workspace = "10";
        monitor = "eDP-1";
      }
      {
        workspace = "11";
        monitor = "desc:HEADLESS*";
      }
    ];
  };
}
