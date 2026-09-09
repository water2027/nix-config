{
  config,
  lib,
  pkgs,
  ...
}:

let
  hyprlandBin = "${pkgs.hyprland}/bin";
  pkill = "${pkgs.procps}/bin/pkill";
in
{
  services.wayle = {
    enable = true;
    settings = import ./settings.nix {
      inherit hyprlandBin pkill;
      tomatEnabled = config.services.tomat.enable;
    };
  };

  xdg.configFile."wayle/styles/index.scss".source = ./styles/index.scss;
}
