{
  config,
  osConfig,
  lib,
  pkgs,
  ...
}:
let
  used = id: builtins.elem id config.my.desktopRuntime.usedComponents;
in
{
  config = lib.mkMerge [
    (lib.mkIf (used "fuzzel") {
      home.packages = [ pkgs.fuzzel ];
      my.desktopRuntime.components.fuzzel = _: {
        actions."launcher.toggle" = [ (lib.getExe pkgs.fuzzel) ];
      };
    })
    (lib.mkIf (used "kitty") {
      my.desktopRuntime.components.kitty = _: {
        actions."terminal.open" = [ (lib.getExe config.programs.kitty.package) ];
      };
    })
    (lib.mkIf (used "thunar") {
      my.desktopRuntime.components.thunar = _: {
        actions."fileManager.open" = [
          (lib.getExe' (
            if osConfig != null then osConfig.programs.thunar.finalPackage else config.my.desktop.thunar.package
          ) "thunar")
        ];
      };
    })
  ];
}
