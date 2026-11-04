{
  pkgs,
  hyprctl ? "${pkgs.hyprland}/bin/hyprctl",
}:
{
  name = "hyprland/workspaces";
  settings = {
    format = "{icon}";
    persistent-workspaces."*" = 5;
    on-click = "activate";
    on-scroll-up = "${hyprctl} dispatch workspace e+1";
    on-scroll-down = "${hyprctl} dispatch workspace e-1";
    format-icons = { };
  };
}
