{ lib, flake }:
let
  pkgs = import flake.inputs.nixpkgs {
    system = "x86_64-linux";
    config.allowUnfree = true;
  };
  hm = flake.inputs.home-manager.lib.homeManagerConfiguration {
    inherit pkgs;
    modules = [
      ../../modules/desktop/composition/runtime-options.nix
      ../../modules/desktop/components/applications.nix
      ../../modules/desktop/components/copyq.nix
      {
        home = {
          username = "test";
          homeDirectory = "/home/test";
          stateVersion = "25.11";
        };
        my.desktopRuntime.usedComponents = [
          "fuzzel"
          "copyq"
        ];
      }
    ];
  };
  exports = hm.config.my.desktopRuntime.components;
in
lib.runTests {
  testSelectedLauncher = {
    expr = (exports.fuzzel { }).actions."launcher.toggle";
    expected = [ "${pkgs.fuzzel}/bin/fuzzel" ];
  };
  testUnselectedTerminal = {
    expr = builtins.hasAttr "kitty" exports;
    expected = false;
  };
  testClipboardDaemon = {
    expr = (exports.copyq { }).services.daemon.serviceConfig.Restart;
    expected = "on-failure";
  };
}
