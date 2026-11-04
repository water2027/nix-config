# Leaf settings modules contain only Home Manager configuration attributes.
{
  name,
  description,
  linuxOnly ? false,
  settings ? (_: { }),
  modules ? [ ],
}:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  path = lib.splitString "." name;
  enabled = lib.getAttrFromPath ([ "my" ] ++ path ++ [ "enable" ]) config;
  supported = !linuxOnly || pkgs.stdenv.hostPlatform.isLinux;
in
{
  imports = map (
    path:
    {
      config,
      lib,
      pkgs,
      inputs,
      ...
    }@args:
    {
      config = lib.mkIf (enabled && supported) (import path args);
    }
  ) modules;

  options.my = lib.setAttrByPath (path ++ [ "enable" ]) (lib.mkEnableOption description);

  config = lib.mkMerge [
    {
      assertions = [
        {
          assertion = !enabled || supported;
          message = "my.${name}.enable requires Linux.";
        }
      ];
    }
    (lib.mkIf (enabled && supported) (settings {
      inherit config lib pkgs;
    }))
  ];
}
