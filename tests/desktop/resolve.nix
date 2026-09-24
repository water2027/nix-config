{ lib, resolve }:
let
  component = capabilities: {
    inherit capabilities;
    supportedWms = [
      "hyprland"
      "niri"
    ];
    exclusiveResources = [ ];
  };
  registry = {
    fuzzel = component [ "launcher" ];
    copyq = component [ "clipboard" ];
    wayle = (component [ "panel" ]) // {
      supportedWms = [ "hyprland" ];
    };
  };
  base = {
    inherit registry;
    presets.base = {
      providers.launcher = "fuzzel";
      panels = [ ];
    };
    profiles.main = {
      preset = "base";
    };
    sessions.niri = {
      enable = true;
      profile = "main";
    };
  };
  run = overrides: resolve (lib.recursiveUpdate base overrides);
  errors = overrides: (run overrides).errors != [ ];
in
lib.runTests {
  testPreset = {
    expr = (run { }).usedComponents;
    expected = [ "fuzzel" ];
  };
  testNull = {
    expr = (run { profiles.main.providers.launcher = null; }).usedComponents;
    expected = [ ];
  };
  testDisabledUnknownProfile = {
    expr =
      (run {
        sessions.niri = {
          enable = false;
          profile = "absent";
        };
      }).usedComponents;
    expected = [ ];
  };
  testUnusedProfile = {
    expr = (run { profiles.unused.providers.clipboard = "copyq"; }).usedComponents;
    expected = [ "fuzzel" ];
  };
  testUnknownProfile = {
    expr = errors { sessions.niri.profile = "absent"; };
    expected = true;
  };
  testUnknownProvider = {
    expr = errors { profiles.main.providers.launcher = "absent"; };
    expected = true;
  };
  testWrongCapability = {
    expr = errors { profiles.main.providers.launcher = "copyq"; };
    expected = true;
  };
  testUnsupportedWm = {
    expr = errors { profiles.main.panels = [ "wayle" ]; };
    expected = true;
  };
  testEmptyPanels = {
    expr =
      (run {
        presets.base.panels = [ "wayle" ];
        profiles.main.panels = [ ];
      }).errors;
    expected = [ ];
  };
}
