{ pkgs }:
{
  name = "hyprland/workspaces";
  settings = {
    format = "{icon}";
    persistent-workspaces."*" = 5;
    on-click = "activate";
    on-scroll-up = "${pkgs.hyprland}/bin/hyprctl dispatch workspace e+1";
    on-scroll-down = "${pkgs.hyprland}/bin/hyprctl dispatch workspace e-1";
    format-icons = { };
  };
}
