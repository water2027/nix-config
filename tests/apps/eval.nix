# Run from the repository root:
# nix eval --impure --json --expr 'import ./tests/apps/eval.nix { flake = builtins.getFlake (toString ./.); }'
{ flake }:
let
  lib = flake.inputs.nixpkgs.lib;
  pkgs = flake.nixosConfigurations.amd-laptop.pkgs;
  mkHome =
    extraSpecialArgs: modules:
    flake.inputs.home-manager.lib.homeManagerConfiguration {
      inherit pkgs extraSpecialArgs;
      modules = [
        ../../modules/home/apps
        {
          home.username = "app-test";
          home.homeDirectory = "/home/app-test";
          home.stateVersion = "25.11";
        }
      ]
      ++ modules;
    };
  disabled = (mkHome { } [ ]).config;
  enabled =
    (mkHome { inputs = flake.inputs; } [
      {
        my.apps =
          lib.genAttrs
            [
              "git"
              "kitty"
              "ssh"
              "proxychains"
              "obs"
              "googleChrome"
              "firefox"
              "media"
              "codex"
              "tomat"
              "yazi"
              "virtManager"
              "blueman"
            ]
            (_: {
              enable = true;
            });
      }
    ]).config;
  hasPackage = package: builtins.any (p: toString p == toString package) enabled.home.packages;
  linux = flake.nixosConfigurations.amd-laptop.config;
  mac = flake.darwinConfigurations.macbook.config;
  mkDarwin =
    obsEnabled:
    flake.inputs.home-manager.lib.homeManagerConfiguration {
      pkgs = flake.darwinConfigurations.macbook.pkgs;
      extraSpecialArgs = {
        inputs = flake.inputs;
      };
      modules = [
        ../../modules/home/apps
        {
          home.username = "app-test";
          home.homeDirectory = "/Users/app-test";
          home.stateVersion = "25.11";
          my.apps.obs.enable = obsEnabled;
        }
      ];
    };
in
{
  disabledAppsLeaveNoSettings =
    assert !disabled.programs.git.enable;
    assert !(disabled.programs.git.settings ? user);
    assert !(disabled.programs.ssh.settings ? "github.com");
    assert !(disabled.programs.kitty.settings ? background_opacity);
    assert !(disabled.xdg.configFile ? "proxychains/proxychains.conf");
    assert !disabled.programs.obs-studio.enable;
    true;

  standaloneApps =
    assert enabled.programs.git.enable;
    assert enabled.programs.git.settings.user.name == "water";
    assert enabled.programs.kitty.enable;
    assert enabled.programs.ssh.settings."github.com".data.Port == 443;
    assert enabled.xdg.configFile ? "proxychains/proxychains.conf";
    assert enabled.programs.obs-studio.enable;
    assert enabled.services.tomat.enable;
    assert enabled.programs.yazi.enable;
    assert hasPackage pkgs.git;
    assert hasPackage pkgs.proxychains-ng;
    assert hasPackage pkgs.google-chrome;
    assert hasPackage pkgs.mpv;
    assert hasPackage pkgs.ffmpeg;
    assert hasPackage pkgs.virt-manager;
    assert hasPackage pkgs.blueman;
    assert hasPackage flake.inputs.llm-agents.packages.x86_64-linux.codex;
    assert lib.all (a: a.assertion) enabled.assertions;
    true;

  systemSelectionsForwarded =
    assert linux.my.apps == linux.home-manager.users.water.my.apps;
    assert mac.my.apps == mac.home-manager.users.water.my.apps;
    assert builtins.elem "google-chrome" (map (cask: cask.name) mac.homebrew.casks);
    true;

  unsupportedPlatformRejected =
    assert (mkDarwin false).config.home.username == "app-test";
    assert !(builtins.tryEval (mkDarwin true).config.home.username).success;
    true;

  standaloneEntry = flake.homeConfigurations."generic-linux".activationPackage.drvPath;
}
