{ config, lib, pkgs, ... }:
let
  used = builtins.elem "waybar" config.my.desktopRuntime.usedComponents;
  workspaces = { hyprland = import ./hyprland.nix { inherit pkgs; }; niri = import ./niri.nix; };
in {
  config = lib.mkIf used {
    programs.waybar = { enable = true; systemd.enable = false; };
    xdg.configFile."waybar/style.css".source = ./style.css;
    my.desktopRuntime.components.waybar = { session, actions, settings, ... }:
      let
        base = import ./settings.nix { inherit lib pkgs actions; workspace = workspaces.${session}; };
        barConfig = pkgs.writeText "waybar-${session}.json" (builtins.toJSON
          (lib.recursiveUpdate base config.programs.waybar.settings));
        command = [ (lib.getExe config.programs.waybar.package) "--config" (toString barConfig) "--style" (toString ./style.css) ];
      in {
        actions."panel.waybar" = command;
        services = lib.optionalAttrs (settings.autostart or false) {
          daemon.serviceConfig = { ExecStart = lib.escapeShellArgs command; Restart = "on-failure"; };
        };
      };
  };
}
