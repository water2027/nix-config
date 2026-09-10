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

  systemd.user.services.wayle = {
    Unit.PartOf = lib.mkForce [ "hyprland-session.target" ];
    Unit.After = lib.mkForce [ "hyprland-session.target" ];
    Install.WantedBy = lib.mkForce [ "hyprland-session.target" ];
  };

  xdg.configFile."wayle/styles/index.scss".source = ./styles/index.scss;
}
