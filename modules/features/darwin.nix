let
  feature = import ./feature.nix;
in
{
  imports = [
    (feature {
      name = "darwin.preferences";
      description = "personal macOS keyboard, trackpad and desktop preferences";
      platforms = [ "darwin" ];
      darwin = { lib, ... }: {
        system = {
          defaults = {
            dock = {
              # Disable all Hot Corners.
              wvous-tl-corner = lib.mkDefault 1;
              wvous-tr-corner = lib.mkDefault 1;
              wvous-bl-corner = lib.mkDefault 1;
              wvous-br-corner = lib.mkDefault 1;
            };

            hitoolbox.AppleFnUsageType = lib.mkDefault "Do Nothing";

            NSGlobalDomain = {
              "com.apple.keyboard.fnState" = lib.mkDefault true;
              "com.apple.mouse.tapBehavior" = lib.mkDefault 1;
            };

            trackpad.Clicking = lib.mkDefault true;

            CustomUserPreferences = lib.mkDefault {
              "com.apple.screencapture" = {
                "show-thumbnail" = false;
              };
            };
          };

          keyboard = {
            enableKeyMapping = lib.mkDefault true;
            remapCapsLockToEscape = lib.mkDefault true;
          };

        };

        security.pam.services.sudo_local.touchIdAuth = lib.mkDefault true;

      };
    })
    (feature {
      name = "darwin.homebrew";
      description = "Homebrew integration and mirrors";
      platforms = [ "darwin" ];
      darwin = { lib, ... }: {
        homebrew = {
          enable = true;

          onActivation.cleanup = lib.mkDefault "none";

          # 自动更新 Homebrew 本身及包
          onActivation.autoUpdate = lib.mkDefault false;
          onActivation.upgrade = lib.mkDefault false;

        };

        environment.variables = {
          HOMEBREW_API_DOMAIN = lib.mkDefault "https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles/api";
          HOMEBREW_BOTTLE_DOMAIN = lib.mkDefault "https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles";
          HOMEBREW_BREW_GIT_REMOTE = lib.mkDefault "https://mirrors.tuna.tsinghua.edu.cn/git/homebrew/brew.git";
          HOMEBREW_CORE_GIT_REMOTE = lib.mkDefault "https://mirrors.tuna.tsinghua.edu.cn/git/homebrew/homebrew-core.git";
        };

        environment.systemPath = [
          "/opt/homebrew/bin"
          "/opt/homebrew/sbin"
        ];
      };
    })
    (feature {
      name = "darwin.utilities";
      description = "personal macOS utilities (mas, bun, OneClip and CC Switch)";
      platforms = [ "darwin" ];
      darwin = { lib, ... }: {
        my.darwin.homebrew.enable = lib.mkDefault true;
        homebrew.brews = [
          "mas"
          "bun"
        ];
        homebrew.casks = [
          "oneclip"
          "cc-switch"
        ];
      };
    })
  ];
}
