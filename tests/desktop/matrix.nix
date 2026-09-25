{
  root ? ../..,
  scenario ? "current",
}:
let
  flake = builtins.getFlake (toString root);
  lib = flake.inputs.nixpkgs.lib;
  cases = {
    current = {
      hyprland = "classic";
      niri = "noctalia";
    };
    hyprland = {
      hyprland = "classic";
    };
    niri = {
      niri = "noctalia";
    };
    screenshot-native = {
      niri = "test-native";
    };
    screenshot-disabled = {
      niri = "test-disabled";
    };
    off = { };
    hyprland-dms = {
      hyprland = "test-dms";
    };
    niri-dms = {
      niri = "test-dms";
    };
    hyprland-noctalia = {
      hyprland = "noctalia";
    };
    niri-standalone = {
      niri = "test-standalone";
    };
    minimal = {
      niri = "test-minimal";
    };
    launcher-override = {
      niri = "test-override";
    };
  };
  selected = cases.${scenario};
  host = flake.nixosConfigurations.amd-laptop.extendModules {
    modules = [
      ({ lib, ... }: {
        my.desktop.sessions = lib.genAttrs [ "hyprland" "niri" ] (wm: {
          enable = lib.mkForce (selected ? ${wm});
          profile = lib.mkForce (selected.${wm} or "unused");
        });
        my.desktop.profiles = {
          test-native = {
            preset = "noctalia";
            providers.screenshot = "niri";
          };
          test-disabled = {
            preset = "noctalia";
            providers.screenshot = null;
          };
          test-minimal.providers.launcher = "fuzzel";
          test-dms.preset = "dms";
          test-standalone.preset = "standalone";
          test-override = {
            preset = "noctalia";
            providers.launcher = "fuzzel";
          };
          never-used.providers.launcher = "does-not-exist";
        };
        my.desktop.defaultSession = lib.mkForce (
          if selected ? hyprland then
            "hyprland"
          else if selected ? niri then
            "niri"
          else
            null
        );
      })
    ];
  };
  hm = host.config.home-manager.users.water;
  failed = lib.filter (a: !a.assertion) (host.config.assertions ++ hm.assertions);
  services = lib.filterAttrs (n: _: lib.hasPrefix "desktop-" n) hm.systemd.user.services;
  sessions = hm.my.desktopRuntime.sessions;
  expectedFuzzel = builtins.elem scenario [
    "minimal"
    "launcher-override"
    "niri-standalone"
  ];
in
assert lib.assertMsg (failed == [ ]) (lib.concatMapStringsSep "\n" (a: a.message) failed);
assert
  !(selected ? niri && selected.niri == "noctalia")
  || (
    hm.wayland.windowManager.niri.settings.binds.Print.spawn or [ ] == [
      (lib.getExe hm.programs.noctalia.package)
      "msg"
      "screenshot-region"
    ]
    &&
      hm.wayland.windowManager.niri.settings.binds."Ctrl+Print".spawn or [ ] == [
        (lib.getExe hm.programs.noctalia.package)
        "msg"
        "screenshot-fullscreen"
      ]
    && !(hm.wayland.windowManager.niri.settings.binds ? "Alt+Print")
  );
assert
  !(selected ? hyprland && selected.hyprland == "noctalia")
  || (
    sessions.hyprland.actions."screenshot.region" or [ ] == [
      (lib.getExe hm.programs.noctalia.package)
      "msg"
      "screenshot-region"
    ]
    && lib.any (b: builtins.head b._args == "Print") sessions.hyprland.bindings
  );
assert
  scenario != "niri-standalone"
  || (
    hm.wayland.windowManager.niri.settings.binds.Print.spawn or [ ] == [
      "${host.pkgs.niri}/bin/niri"
      "msg"
      "action"
      "screenshot"
    ]
  );
assert
  scenario != "screenshot-native"
  || (
    hm.wayland.windowManager.niri.settings.binds.Print.spawn or [ ] == [
      "${host.pkgs.niri}/bin/niri"
      "msg"
      "action"
      "screenshot"
    ]
    &&
      hm.wayland.windowManager.niri.settings.binds."Alt+Print".spawn or [ ] == [
        "${host.pkgs.niri}/bin/niri"
        "msg"
        "action"
        "screenshot-window"
      ]
  );
assert
  scenario != "screenshot-disabled"
  || lib.all (key: !(builtins.hasAttr key hm.wayland.windowManager.niri.settings.binds)) [
    "Print"
    "Alt+Print"
    "Ctrl+Print"
  ];
assert builtins.attrNames sessions == builtins.attrNames selected;
assert scenario != "off" || (hm.my.desktopRuntime.usedComponents == [ ] && services == { });
assert
  !expectedFuzzel
  || hm.wayland.windowManager.niri.settings.binds."Mod+R".spawn == [ (lib.getExe host.pkgs.fuzzel) ];
assert !(builtins.hasAttr "desktop-hyprland-waybar-daemon" services);
assert
  !(selected ? hyprland && selected.hyprland == "classic")
  ||
    toString hm.xdg.configFile."waybar/config".source
    == builtins.elemAt sessions.hyprland.actions."panel.waybar" 2;
assert lib.all (name: !(lib.hasPrefix "desktop-hyprland-" name) || selected ? hyprland) (
  builtins.attrNames services
);
assert lib.all (name: !(lib.hasPrefix "desktop-niri-" name) || selected ? niri) (
  builtins.attrNames services
);
{
  inherit scenario;
  components = hm.my.desktopRuntime.usedComponents;
  units = builtins.attrNames services;
  # Force rendering rather than only checking lazily assembled attribute names.
  bindings = lib.mapAttrs (_: s: builtins.toJSON s.bindings) sessions;
}
