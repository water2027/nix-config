{
  pkgs,
  lib,
  username,
  ...
}:
{
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    substituters = [
      # Prebuilt coding agents from the llm-agents flake.
      "https://cache.numtide.com"
      "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
      "https://mirrors.ustc.edu.cn/nix-channels/store"
      "https://mic92.cachix.org"
      "https://cache.nixos.org/"
      "https://cachix.cachix.org"
    ];
    trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "mic92.cachix.org-1:989jAFSSgnOO13fBvEL8S2tCbcH8AfQNHkOIdSiv9Ww="
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "cachix.cachix.org-1:eWNHQldwUO7G2VkjpnjDbWwy4KQ/HNxht7H4SSoMckM="
    ];
    trusted-users = [
      username
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ "@wheel" ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [ "@admin" ];
  };

  nix.gc = {
    automatic = true;
    options = "--delete-older-than 7d";
  }
  // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
    dates = "weekly";
  }
  // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
    interval = {
      Weekday = 0;
      Hour = 3;
      Minute = 15;
    };
  };
}
