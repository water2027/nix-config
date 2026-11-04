{
  config,
  lib,
  pkgs,
  osConfig,
  ...
}:
let
  used = builtins.elem "waybar" config.my.desktopRuntime.usedComponents;
  panelSessions = lib.filter (
    name: config.my.desktopRuntime.sessions.${name}.actions ? "panel.waybar"
  ) (builtins.attrNames config.my.desktopRuntime.sessions);
  workspaces = {
    hyprland = import ./hyprland.nix (
      {
        inherit pkgs;
      }
      // lib.optionalAttrs (osConfig == null) { inherit (config.my.desktop.hostCommands) hyprctl; }
    );
    niri = import ./niri.nix;
  };
in
{
  config = lib.mkIf used {
    programs.waybar = {
      enable = true;
      systemd.enable = false;
      # The shared renderer merges named bars; HM's default is an empty list.
      settings = lib.mkDefault { };
    };
    # Preserve bare `waybar` for the first configured panel session. Other
    # sessions use their explicit panel.waybar command/configuration.
    xdg.configFile."waybar/config".source = lib.mkForce (
      builtins.elemAt
        config.my.desktopRuntime.sessions.${builtins.head panelSessions}.actions."panel.waybar"
        2
    );
    xdg.configFile."waybar/style.css".source = ./style.css;
    my.desktopRuntime.components.waybar =
      {
        session,
        actions,
        settings,
        ...
      }:
      let
        base = import ./settings.nix {
          inherit lib pkgs actions;
          workspace = workspaces.${session};
        };
        barConfig = pkgs.writeText "waybar-${session}.json" (
          builtins.toJSON (
            lib.mapAttrsToList (name: value: value // { inherit name; }) (
              lib.recursiveUpdate base (
                lib.filterAttrsRecursive (_: value: value != null) config.programs.waybar.settings
              )
            )
          )
        );
        command = [
          (lib.getExe config.programs.waybar.package)
          "--config"
          (toString barConfig)
          "--style"
          (toString ./style.css)
        ];
      in
      {
        actions."panel.waybar" = command;
        services = lib.optionalAttrs (settings.autostart or false) {
          daemon.serviceConfig = {
            ExecStart = lib.escapeShellArgs command;
            Restart = "on-failure";
          };
        };
      };
  };
}
