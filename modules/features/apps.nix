{
  config,
  lib,
  pkgs,
  system,
  username,
  ...
}@args:
let
  apps = import ../home/apps/catalog.nix;
  platform = if lib.hasSuffix "-darwin" system then "darwin" else "linux";
in
{
  imports = [ ../home/apps/options.nix ];

  config = lib.mkMerge (
    [
      {
        home-manager.users.${username} = {
          imports = [ ../home/apps ];
          my.apps = lib.genAttrs (map (app: app.name) apps) (name: {
            enable = config.my.apps.${name}.enable;
          });
        };
      }
    ]
    ++ map (
      app:
      lib.mkIf
        (
          config.my.apps.${app.name}.enable
          && builtins.elem platform (
            app.platforms or [
              "linux"
              "darwin"
            ]
          )
        )
        (
          lib.mkMerge [
            ((app.shared or (_: { })) args)
            ((app.${if platform == "linux" then "nixos" else "darwin"} or (_: { })) args)
          ]
        )
    ) apps
  );
}
