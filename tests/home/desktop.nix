# nix eval --offline --impure --json --expr 'import ./tests/home/desktop.nix { flake = builtins.getFlake ("path:" + toString ./.); }'
{
  flake,
  scenario ? "hyprland",
}:
let
  inherit (flake.inputs.nixpkgs) lib;
  cases = {
    off = { };
    hyprland.hyprland = "classic";
    niri.niri = "noctalia";
    noctalia.hyprland = "noctalia";
    dms.hyprland = "dms";
    both = {
      hyprland = "noctalia";
      niri = "noctalia";
    };
  };
  selected = cases.${scenario};
  home = flake.inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = flake.homeConfigurations.generic-linux.pkgs;
    extraSpecialArgs = {
      inherit (flake) inputs;
      username = "home-test";
    };
    modules = [
      ../../machines/generic-linux/home.nix
      {
        my.desktop.hostCommands = {
          hyprctl = "/opt/host/bin/hyprctl";
          niri = "/opt/host/bin/niri";
        };
        my.editors.nixvim.enable = lib.mkForce false;
        my.desktop.sessions = lib.genAttrs [ "hyprland" "niri" ] (wm: {
          enable = lib.mkForce (selected ? ${wm});
          profile = lib.mkForce (selected.${wm} or "unused");
        });
      }
    ];
  };
  cfg = home.config;
  has = package: lib.any (p: toString p == toString package) cfg.home.packages;
  services = lib.filterAttrs (name: _: lib.hasPrefix "desktop-" name) cfg.systemd.user.services;
  sessions = cfg.my.desktopRuntime.sessions;
  failed = lib.filter (a: !a.assertion) cfg.assertions;
in
assert lib.assertMsg (failed == [ ]) (lib.concatMapStringsSep "\n" (a: a.message) failed);
assert builtins.attrNames sessions == builtins.attrNames selected;
assert cfg.wayland.windowManager.hyprland.enable == (selected ? hyprland);
assert cfg.wayland.windowManager.niri.enable == (selected ? niri);
assert selected == { } || (cfg.programs.kitty.enable && has cfg.programs.kitty.package);
assert selected == { } || (cfg.my.desktop.thunar.enable && has cfg.my.desktop.thunar.package);
assert
  selected == { } || cfg.xdg.mimeApps.defaultApplications."inode/directory" == [ "thunar.desktop" ];
assert
  selected == { }
  || lib.all (
    session:
    sessions.${session}.actions."fileManager.open"
    == [ (lib.getExe' cfg.my.desktop.thunar.package "thunar") ]
  ) (builtins.attrNames selected);
assert
  scenario != "off"
  || (services == { } && !cfg.my.desktop.thunar.enable && !cfg.programs.kitty.enable);
assert cfg.wayland.windowManager.hyprland.package == null;
assert cfg.wayland.windowManager.hyprland.portalPackage == null;
assert cfg.wayland.windowManager.niri.package == null;
assert cfg.wayland.windowManager.niri.xwaylandSatellitePackage == null;
assert !cfg.wayland.windowManager.niri.checkConfig;
assert !cfg.wayland.windowManager.niri.systemd.enable;
assert
  !lib.any (
    p:
    builtins.elem (lib.getName p) [
      "hyprland"
      "hyprland-wrapped"
      "niri"
      "xwayland"
      "xwayland-satellite"
    ]
  ) cfg.home.packages;
assert
  !(selected ? niri)
  ||
    cfg.my.desktopRuntime.adapters.niri.sessionActions."session.displayOff" == [
      "/opt/host/bin/niri"
      "msg"
      "action"
      "power-off-monitors"
    ];
assert
  !(selected ? hyprland)
  ||
    cfg.my.desktopRuntime.adapters.hyprland.sessionActions."session.displayOff" == [
      "/opt/host/bin/hyprctl"
      "dispatch"
      "dpms"
      "off"
    ];
assert lib.all (name: !(lib.hasPrefix "desktop-hyprland-" name) || selected ? hyprland) (
  builtins.attrNames services
);
assert lib.all (name: !(lib.hasPrefix "desktop-niri-" name) || selected ? niri) (
  builtins.attrNames services
);
{
  inherit scenario;
  activation = home.activationPackage.drvPath;
  units = builtins.attrNames services;
  # Force actual configuration generation for both compositors.
  configs =
    lib.optionalAttrs (selected ? hyprland) {
      hyprland = toString cfg.xdg.configFile."hypr/hyprland.lua".source;
    }
    // lib.optionalAttrs (selected ? niri) {
      niri = toString cfg.xdg.configFile."niri/config.kdl".source;
    };
}
