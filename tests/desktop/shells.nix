{
  lib,
  resolve,
  flake,
}:
let
  pkgs = import flake.inputs.nixpkgs { system = "x86_64-linux"; };
  hm = flake.inputs.home-manager.lib.homeManagerConfiguration {
    inherit pkgs;
    modules = [
      ../../modules/desktop/composition/runtime-options.nix
      ../../modules/desktop/components/noctalia/home.nix
      {
        home = {
          username = "test";
          homeDirectory = "/home/test";
          stateVersion = "25.11";
        };
        my.desktopRuntime.usedComponents = [ "noctalia" ];
      }
    ];
  };
  registry = import ../../modules/desktop/composition/registry.nix;
  presets = {
    dms = import ../../modules/desktop/presets/dms.nix;
    noctalia = import ../../modules/desktop/presets/noctalia.nix;
  };
  run =
    profile:
    resolve {
      inherit registry presets;
      profiles.main = {
        preset = "noctalia";
      }
      // profile;
      sessions.niri = {
        enable = true;
        profile = "main";
      };
    };
in
lib.runTests {
  testNativeScreenshotOverridesShell = {
    expr = (run { providers.screenshot = "niri"; }).errors;
    expected = [ ];
  };
  testDisabledScreenshotOverridesShell = {
    expr = (run { providers.screenshot = null; }).sessions.niri.providers.screenshot;
    expected = null;
  };
  testNativeScreenshotFallback = {
    expr = (run { preset = null; }).sessions.niri.providers.screenshot or null;
    expected = "niri";
  };
  testShellDefault = {
    expr = (run { }).errors;
    expected = [ ];
  };
  testLauncherOverride = {
    expr = (run { providers.launcher = "fuzzel"; }).sessions.niri.providers.launcher;
    expected = "fuzzel";
  };
  testClipboardConflict = {
    expr = (run { providers.clipboard = "copyq"; }).errors != [ ];
    expected = true;
  };
  testDisableIdleRejected = {
    expr = (run { providers.idle = null; }).errors != [ ];
    expected = true;
  };
  testShellExports = {
    expr = (hm.config.my.desktopRuntime.components.noctalia { }).actions."launcher.toggle";
    expected = [
      (lib.getExe pkgs.noctalia)
      "msg"
      "panel-toggle"
      "launcher"
    ];
  };
}
