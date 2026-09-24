{
  config,
  lib,
  pkgs,
  system,
  username,
  inputs,
  ...
}:
let
  linux = lib.hasSuffix "-linux" system;
  cfg = config.my.desktop;
  wms = import ./wms.nix;
  resolved = (import ./resolve.nix { inherit lib; }) {
    registry = import ./registry.nix;
    presets = import ../presets;
    inherit (cfg) profiles sessions;
  };
  uses = id: builtins.elem id resolved.usedComponents;
  enabled = wm: cfg.sessions.${wm}.enable or false;
in
{
  imports = [
    ./options.nix
  ]
  ++ lib.optionals linux (
    lib.mapAttrsToList (
      wm: descriptor:
      {
        config,
        lib,
        pkgs,
        ...
      }@args:
      {
        config = lib.mkIf (config.my.desktop.sessions.${wm}.enable or false) (
          import descriptor.system args
        );
      }
    ) wms
  );
  config = lib.mkMerge [
    {
      assertions =
        map (message: {
          assertion = false;
          inherit message;
        }) resolved.errors
        ++ lib.mapAttrsToList (wm: _: {
          assertion = linux && builtins.hasAttr wm wms;
          message = "Unsupported desktop session ${wm} on ${system}";
        }) resolved.sessions
        ++ [
          {
            assertion = cfg.defaultSession == null || builtins.hasAttr cfg.defaultSession resolved.sessions;
            message = "my.desktop.defaultSession must name an enabled session";
          }
        ];
    }
    (lib.optionalAttrs linux {
      home-manager.users.${username}.imports = [
        inputs.dms.homeModules.dank-material-shell
        ./home.nix
      ];
      programs.hyprlock.enable = lib.mkIf (uses "hyprlock") true;
      security.pam.services.dankshell = lib.mkIf (uses "dms") { };
      my.apps.kitty.enable = lib.mkIf (uses "kitty") (lib.mkDefault true);
      my.desktop.thunar.enable = lib.mkIf (uses "thunar") (lib.mkDefault true);
      services.displayManager.defaultSession = lib.mkIf (cfg.defaultSession != null) cfg.defaultSession;
    })
  ];
}
