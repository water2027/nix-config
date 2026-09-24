# The only registration point for compositor implementations.
{
  hyprland = {
    system = ../hyprland/system.nix;
    home = ../hyprland/home.nix;
    adapter = ../hyprland/adapter.nix;
    bindings = ../bindings/hyprland.nix;
  };
  niri = {
    system = ../niri/system.nix;
    home = ../niri/home.nix;
    adapter = ../niri/adapter.nix;
    bindings = ../bindings/niri.nix;
  };
}
