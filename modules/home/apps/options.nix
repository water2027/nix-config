{ lib, ... }:
{
  options.my.apps = builtins.listToAttrs (
    map (app: {
      name = app.name;
      value.enable = lib.mkEnableOption app.description;
    }) (import ./catalog.nix)
  );
}
