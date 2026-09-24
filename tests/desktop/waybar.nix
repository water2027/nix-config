{ lib, flake }:
let
  pkgs = import flake.inputs.nixpkgs { system = "x86_64-linux"; };
  make =
    actions:
    builtins.fromJSON (
      builtins.unsafeDiscardStringContext (
        builtins.toJSON (
          import ../../modules/desktop/components/waybar/settings.nix {
            inherit lib pkgs actions;
            workspace = import ../../modules/desktop/components/waybar/niri.nix;
          }
        )
      )
    );
in
lib.runTests {
  testNoPowerMenu = {
    expr = builtins.hasAttr "custom/power" (make { }).mainBar;
    expected = false;
  };
  testPowerCommand = {
    expr =
      (make { "powerMenu.toggle" = [ "/bin/power-menu" ]; }).mainBar."custom/power"."on-click" or null;
    expected = "/bin/power-menu";
  };
}
