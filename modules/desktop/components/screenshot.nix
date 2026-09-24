{
  config,
  lib,
  pkgs,
  ...
}:
let
  pictures =
    lib.replaceStrings [ "$HOME" ] [ config.home.homeDirectory ]
      config.xdg.userDirs.pictures;
  screenshot = pkgs.writeShellApplication {
    name = "desktop-screenshot";
    runtimeInputs = [
      pkgs.grim
      pkgs.slurp
      pkgs.wl-clipboard
      pkgs.coreutils
    ];
    text = ''
      directory=${lib.escapeShellArg "${pictures}/Screenshots"}
      mkdir -p "$directory"
      geometry=$(slurp -w 0) || exit 0
      file="$directory/$(date +%Y-%m-%d_%H-%M-%S).png"
      grim -g "$geometry" "$file"
      wl-copy < "$file"
    '';
  };
in
{
  config = lib.mkIf (builtins.elem "grim" config.my.desktopRuntime.usedComponents) {
    home.packages = [
      pkgs.wl-clipboard
      screenshot
    ];
    my.desktopRuntime.components.grim = _: {
      actions."screenshot.region" = [ (lib.getExe screenshot) ];
    };
  };
}
