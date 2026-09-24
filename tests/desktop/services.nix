{ lib }:
let
  mk = import ../../modules/desktop/composition/services.nix { inherit lib; };
  components.awww.services = {
    daemon.serviceConfig = {
      ExecStart = "/bin/true";
    };
    wallpaper = {
      serviceConfig = {
        ExecStart = "/bin/true";
        Type = "oneshot";
      };
      after = [ "daemon" ];
      requires = [ "daemon" ];
    };
  };
  units = mk {
    session = "niri";
    adapter = {
      anchor = "niri.service";
      anchorKind = "service";
    };
    inherit components;
  };
  hypr = mk {
    session = "hyprland";
    adapter = {
      anchor = "hyprland-session.target";
      anchorKind = "target";
    };
    inherit components;
  };
in
lib.runTests {
  testScopedDependency = {
    expr = units.desktop-niri-awww-wallpaper.Unit.Requires;
    expected = [ "desktop-niri-awww-daemon.service" ];
  };
  testStop = {
    expr = units.desktop-niri-awww-daemon.Unit.PartOf;
    expected = [ "niri.service" ];
  };
  testReadiness = {
    expr = units.desktop-niri-awww-daemon.Unit.After;
    expected = [ "niri.service" ];
  };
  testTargetNoAfterCycle = {
    expr = hypr.desktop-hyprland-awww-daemon.Unit.After;
    expected = [ ];
  };
  testNoGlobalActivation = {
    expr = units.desktop-niri-awww-daemon.Install.WantedBy;
    expected = [ "niri.service" ];
  };
  testNamespaced = {
    expr = builtins.attrNames (units // hypr);
    expected = [
      "desktop-hyprland-awww-daemon"
      "desktop-hyprland-awww-wallpaper"
      "desktop-niri-awww-daemon"
      "desktop-niri-awww-wallpaper"
    ];
  };
}
