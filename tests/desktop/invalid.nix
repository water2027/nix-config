{
  root ? ../..,
  scenario ? "provider",
}:
let
  flake = builtins.getFlake (toString root);
  lib = flake.inputs.nixpkgs.lib;
  cases = {
    provider = {
      profile.providers.launcher = "missing";
      expected = "unknown component missing";
    };
    profile = {
      profile = { };
      selectedProfile = "missing";
      expected = "unknown profile missing";
    };
    settings = {
      profile = {
        panels = [ "waybar" ];
        componentSettings.waybar.autostart = "invalid";
      };
      expected = "settings";
    };
    action = {
      profile.providers.launcher = "fuzzel";
      binding = {
        key = "Q";
        action = "missing";
      };
      expected = "unknown action missing";
    };
  };
  case = cases.${scenario};
  host = flake.nixosConfigurations.amd-laptop.extendModules {
    modules = [
      ({ lib, ... }: {
        my.desktop.sessions.hyprland.enable = lib.mkForce false;
        my.desktop.sessions.niri = {
          enable = lib.mkForce true;
          profile = lib.mkForce (case.selectedProfile or "invalid");
          bindings = lib.optionalAttrs (case ? binding) { invalid = case.binding; };
        };
        my.desktop.profiles.invalid = case.profile;
        my.desktop.defaultSession = lib.mkForce "niri";
      })
    ];
  };
  messages = map (a: a.message) (
    lib.filter (a: !a.assertion) (
      host.config.assertions ++ host.config.home-manager.users.water.assertions
    )
  );
in
assert lib.any (m: lib.hasInfix case.expected m) messages;
{
  inherit scenario messages;
}
