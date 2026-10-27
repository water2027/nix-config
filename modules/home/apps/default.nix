{
  config,
  lib,
  pkgs,
  ...
}@args:
let
  apps = import ./catalog.nix;
  platform = if pkgs.stdenv.hostPlatform.isDarwin then "darwin" else "linux";
in
{
  # Imports stay static. Each settings module guards its own configuration.
  imports = [
    ./options.nix
    ../program-settings/git.nix
    ../program-settings/kitty.nix
    ../program-settings/ssh.nix
    ../program-settings/proxychains.nix
    ../program-settings/obs.nix
  ];

  config = lib.mkMerge (
    map (
      app:
      let
        enabled = config.my.apps.${app.name}.enable;
        platforms =
          app.platforms or [
            "linux"
            "darwin"
          ];
        supported = builtins.elem platform platforms;
      in
      lib.mkMerge [
        {
          assertions = [
            {
              assertion = !enabled || supported;
              message = "my.apps.${app.name}.enable is not supported on ${platform}; supported platforms: ${lib.concatStringsSep ", " platforms}.";
            }
          ];
        }
        (lib.mkIf (enabled && supported) (lib.mkMerge ((app.home or (_: [ ])) args)))
      ]
    ) apps
  );
}
