# A system-level switch owns its system settings and its Home Manager imports.
# System imports must remain static; home imports may use the outer OS switch.
{
  name,
  description,
  platforms ? [
    "linux"
    "darwin"
  ],
  home ? (_: [ ]),
  shared ? (_: { }),
  nixos ? (_: { }),
  darwin ? (_: { }),
}:
{
  config,
  lib,
  pkgs,
  username,
  system,
  ...
}@args:
let
  path = lib.splitString "." name;
  enabled = (lib.getAttrFromPath ([ "my" ] ++ path) config).enable;
  platform = if lib.hasSuffix "-darwin" system then "darwin" else "linux";
  supported = builtins.elem platform platforms;
in
{
  options.my = lib.setAttrByPath (path ++ [ "enable" ]) (lib.mkEnableOption description);
  config = lib.mkMerge [
    {
      assertions = [
        {
          assertion = !enabled || supported;
          message = "my.${name}.enable is not supported on ${platform}; supported platforms: ${lib.concatStringsSep ", " platforms}.";
        }
      ];
    }
    (lib.mkIf (enabled && supported) (
      lib.mkMerge [
        (shared args)
        ((if platform == "linux" then nixos else darwin) args)
        { home-manager.users.${username}.imports = home args; }
      ]
    ))
  ];
}
